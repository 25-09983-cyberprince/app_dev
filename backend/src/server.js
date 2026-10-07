require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('./db');
const { ensureSchema } = require('./migrate');

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET || JWT_SECRET === 'change-me') {
  throw new Error('Set a strong JWT_SECRET in .env');
}

const app = express();
app.use(cors()); // TODO (production): restrict to your app's origin
app.use(express.json());

// ---------- middleware ----------
function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Please sign in.' });
  try {
    req.user = jwt.verify(token, JWT_SECRET); // { sub, role, name }
    next();
  } catch {
    res.status(401).json({ error: 'Session expired. Please sign in again.' });
  }
}

function requireAdmin(req, res, next) {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Only administrators can do that.' });
  }
  next();
}

// ---------- routes ----------
app.get('/health', async (req, res) => {
  try {
    await pool.query('select 1');
    res.json({ ok: true, database: 'connected' });
  } catch (e) {
    res.status(503).json({ ok: false, database: 'unreachable', error: e.message });
  }
});

app.post('/auth/login', async (req, res) => {
  const { username, password } = req.body || {};
  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password are required.' });
  }
  const { rows } = await pool.query(
    'select id, full_name, role, password_hash from faculty where lower(username) = lower($1)',
    [String(username).trim()]
  );
  const user = rows[0];
  const ok = user && (await bcrypt.compare(String(password), user.password_hash));
  if (!ok) return res.status(401).json({ error: 'Invalid username or password.' });

  const token = jwt.sign({ sub: user.id, role: user.role, name: user.full_name }, JWT_SECRET, {
    expiresIn: '8h',
  });
  res.json({ token, user: { id: user.id, name: user.full_name, role: user.role } });
});

// Everyone sees the calendar; leave titles are hidden from non-admins
// because they can contain private reasons (e.g. medical).
app.get('/schedules', auth, async (req, res) => {
  const isAdmin = req.user.role === 'admin';
  const { rows } = await pool.query(
    `select s.id,
            case when s.type = 'leave' and not $1::boolean then 'On Leave' else s.title end as title,
            s.type, s.start_at, s.end_at, s.all_day, s.status,
            f.full_name as faculty_name
       from schedules s
       left join faculty f on f.id = s.faculty_id
      order by s.start_at`,
    [isAdmin]
  );
  res.json(rows);
});

// Admins see every leave request; faculty only see their own.
app.get('/leaves', auth, async (req, res) => {
  const isAdmin = req.user.role === 'admin';
  const { rows } = await pool.query(
    `select l.id, l.title,
            to_char(l.start_date, 'YYYY-MM-DD') as start_date,
            to_char(l.end_date,   'YYYY-MM-DD') as end_date,
            f.full_name   as faculty_name,
            sub.full_name as substitute_name
       from leave_requests l
       join faculty f on f.id = l.faculty_id
       left join faculty sub on sub.id = l.substitute_id
      where $1::boolean or l.faculty_id = $2::int
      order by l.start_date desc, l.id desc`,
    [isAdmin, req.user.sub]
  );
  res.json(rows);
});

app.get('/faculty', auth, async (req, res) => {
  const { rows } = await pool.query('select id, full_name as name from faculty order by full_name');
  res.json(rows);
});

app.post('/leaves/:id/substitute', auth, requireAdmin, async (req, res) => {
  const leaveId = Number.parseInt(req.params.id, 10);
  const subId = Number.parseInt(req.body?.substitute_id, 10);
  if (!Number.isInteger(leaveId) || !Number.isInteger(subId)) {
    return res.status(400).json({ error: 'Invalid leave or substitute id.' });
  }

  const leave = (await pool.query('select faculty_id from leave_requests where id = $1', [leaveId])).rows[0];
  if (!leave) return res.status(404).json({ error: 'Leave request not found.' });
  if (leave.faculty_id === subId) {
    return res.status(400).json({ error: 'A teacher cannot cover their own leave.' });
  }
  const exists = (await pool.query('select 1 from faculty where id = $1', [subId])).rows[0];
  if (!exists) return res.status(400).json({ error: 'Substitute not found.' });

  // The substitute must not be on leave during the same dates.
  const clash = (
    await pool.query(
      `select 1
         from leave_requests me, leave_requests o
        where me.id = $1 and o.faculty_id = $2 and o.id <> me.id
          and daterange(o.start_date,  o.end_date,  '[]')
           && daterange(me.start_date, me.end_date, '[]')
        limit 1`,
      [leaveId, subId]
    )
  ).rows[0];
  if (clash) {
    return res.status(409).json({ error: 'That teacher is on leave during the same dates.' });
  }

  await pool.query('update leave_requests set substitute_id = $1 where id = $2', [subId, leaveId]);
  res.json({ ok: true });
});

// ---------- errors ----------
app.use((req, res) => res.status(404).json({ error: 'Not found.' }));
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Server error. Please try again.' });
});

const port = process.env.PORT || 3000;

async function start() {
  try {
    await ensureSchema(); // creates the tables on first run (idempotent)
    console.log('Connected to Neon. Database schema is ready.');
  } catch (e) {
    console.error('Could not prepare the database. Check DATABASE_URL in backend/.env');
    console.error(e.message);
    process.exit(1);
  }
  app.listen(port, () => console.log(`API listening on http://localhost:${port}`));
}

start();
