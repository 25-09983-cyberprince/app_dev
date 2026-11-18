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

// Lazy database schema check for serverless environments (e.g., Vercel)
let schemaInitialized = false;
app.use(async (req, res, next) => {
  if (!schemaInitialized) {
    try {
      await ensureSchema();
      schemaInitialized = true;
    } catch (err) {
      console.error('Lazy schema init error:', err.message);
    }
  }
  next();
});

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

// ---------- SSE real-time broadcast ----------
const sseClients = new Set();

function broadcastChange(type = 'data_changed') {
  const payload = `data: ${JSON.stringify({ type, timestamp: Date.now() })}\n\n`;
  for (const res of sseClients) {
    try {
      res.write(payload);
    } catch (_) {
      sseClients.delete(res);
    }
  }
}

app.get('/events', (req, res) => {
  res.setHeader('Content-Type', 'text/event-stream');
  res.setHeader('Cache-Control', 'no-cache');
  res.setHeader('Connection', 'keep-alive');
  res.flushHeaders?.();

  sseClients.add(res);

  const heartbeat = setInterval(() => {
    try {
      res.write(': heartbeat\n\n');
    } catch (_) {
      clearInterval(heartbeat);
      sseClients.delete(res);
    }
  }, 20000);

  req.on('close', () => {
    clearInterval(heartbeat);
    sseClients.delete(res);
  });
});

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
      where $1::boolean or s.faculty_id = $2::int or s.faculty_id is null
      order by s.start_at`,
    [isAdmin, req.user.sub]
  );
  res.json(rows);
});

// Admin creates a schedule and assigns teacher(s)
app.post('/schedules', auth, requireAdmin, async (req, res) => {
  const { faculty_id, faculty_ids, title, type, start_at, end_at, all_day, status } = req.body || {};
  if (!title || !type || !start_at || !end_at) {
    return res.status(400).json({ error: 'Title, type, start_at, and end_at are required.' });
  }

  let targets = [];
  if (Array.isArray(faculty_ids) && faculty_ids.length > 0) {
    targets = faculty_ids.map(id => Number.parseInt(id, 10)).filter(Number.isInteger);
  } else if (faculty_id !== undefined && faculty_id !== null && faculty_id !== '') {
    targets = [Number.parseInt(faculty_id, 10)].filter(Number.isInteger);
  }

  if (targets.length === 0) {
    const { rows: [sch] } = await pool.query(
      `insert into schedules (faculty_id, title, type, start_at, end_at, all_day, status)
       values (null, $1, $2, $3::timestamptz, $4::timestamptz, $5, $6) returning id`,
      [String(title).trim(), type, start_at, end_at, Boolean(all_day), status || 'Active']
    );
    broadcastChange('schedule_created');
    res.json({ ok: true, id: sch.id });
  } else {
    const ids = [];
    for (const fid of targets) {
      const { rows: [sch] } = await pool.query(
        `insert into schedules (faculty_id, title, type, start_at, end_at, all_day, status)
         values ($1, $2, $3, $4::timestamptz, $5::timestamptz, $6, $7) returning id`,
        [fid, String(title).trim(), type, start_at, end_at, Boolean(all_day), status || 'Active']
      );
      ids.push(sch.id);

      await pool.query(
        `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
        [fid, 'New Schedule Assigned', `You have been assigned to: "${title}" (${start_at}).`]
      );
    }
    broadcastChange('schedule_created');
    res.json({ ok: true, ids });
  }
});

// Admins see every leave request; faculty only see their own.
app.get('/leaves', auth, async (req, res) => {
  const isAdmin = req.user.role === 'admin';
  const { rows } = await pool.query(
    `select l.id, l.title, l.status,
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

// Faculty apply for leave
app.post('/leaves', auth, async (req, res) => {
  const { title, start_date, end_date } = req.body || {};
  if (!title || !start_date || !end_date) {
    return res.status(400).json({ error: 'Title, start_date, and end_date are required.' });
  }
  const { rows: [leave] } = await pool.query(
    `insert into leave_requests (faculty_id, title, start_date, end_date, status)
     values ($1, $2, $3, $4, 'Pending') returning id`,
    [req.user.sub, String(title).trim(), start_date, end_date]
  );

  // Notify admins
  const admins = (await pool.query("select id from faculty where role = 'admin'")).rows;
  const facultyName = req.user.name;
  for (const admin of admins) {
    await pool.query(
      `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
      [admin.id, 'New Leave Application', `${facultyName} applied for leave: "${title}" (${start_date} to ${end_date}).`]
    );
  }

  broadcastChange('leave_created');
  res.json({ ok: true, id: leave.id });
});

// Admin approves leave
app.post('/leaves/:id/approve', auth, requireAdmin, async (req, res) => {
  const leaveId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(leaveId)) {
    return res.status(400).json({ error: 'Invalid leave id.' });
  }
  const leave = (await pool.query('select * from leave_requests where id = $1', [leaveId])).rows[0];
  if (!leave) return res.status(404).json({ error: 'Leave request not found.' });

  await pool.query('update leave_requests set status = $1 where id = $2', ['Approved', leaveId]);

  // Add to schedules as leave
  await pool.query(
    `insert into schedules (faculty_id, title, type, start_at, end_at, all_day, status)
     values ($1, $2, 'leave', $3::timestamptz, $4::timestamptz, true, 'Approved')`,
    [leave.faculty_id, `Leave: ${leave.title}`, `${leave.start_date}T00:00:00+08:00`, `${leave.end_date}T23:59:59+08:00`]
  );

  // Notify faculty
  await pool.query(
    `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
    [leave.faculty_id, 'Leave Approved', `Your leave request "${leave.title}" (${leave.start_date} to ${leave.end_date}) has been approved.`]
  );

  broadcastChange('leave_approved');
  res.json({ ok: true });
});

// Admin rejects leave
app.post('/leaves/:id/reject', auth, requireAdmin, async (req, res) => {
  const leaveId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(leaveId)) {
    return res.status(400).json({ error: 'Invalid leave id.' });
  }
  const leave = (await pool.query('select * from leave_requests where id = $1', [leaveId])).rows[0];
  if (!leave) return res.status(404).json({ error: 'Leave request not found.' });

  await pool.query('update leave_requests set status = $1 where id = $2', ['Rejected', leaveId]);

  // Notify faculty
  await pool.query(
    `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
    [leave.faculty_id, 'Leave Rejected', `Your leave request "${leave.title}" (${leave.start_date} to ${leave.end_date}) has been rejected.`]
  );

  broadcastChange('leave_rejected');
  res.json({ ok: true });
});

// ---------- Activity Requests (Teacher creates activity, admin approves) ----------
app.get('/activity-requests', auth, async (req, res) => {
  const isAdmin = req.user.role === 'admin';
  const { rows } = await pool.query(
    `select a.id, a.title, a.status,
            to_char(a.start_at, 'YYYY-MM-DD HH24:MI') as start_at,
            to_char(a.end_at,   'YYYY-MM-DD HH24:MI') as end_at,
            f.full_name as faculty_name
       from activity_requests a
       join faculty f on f.id = a.faculty_id
      where $1::boolean or a.faculty_id = $2::int
      order by a.start_at desc, a.id desc`,
    [isAdmin, req.user.sub]
  );
  res.json(rows);
});

app.post('/activity-requests', auth, async (req, res) => {
  const { title, start_at, end_at } = req.body || {};
  if (!title || !start_at || !end_at) {
    return res.status(400).json({ error: 'Title, start_at, and end_at are required.' });
  }
  const { rows: [act] } = await pool.query(
    `insert into activity_requests (faculty_id, title, start_at, end_at, status)
     values ($1, $2, $3::timestamptz, $4::timestamptz, 'Pending') returning id`,
    [req.user.sub, String(title).trim(), start_at, end_at]
  );

  const admins = (await pool.query("select id from faculty where role = 'admin'")).rows;
  const facultyName = req.user.name;
  for (const admin of admins) {
    await pool.query(
      `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
      [admin.id, 'New Activity Request', `${facultyName} requested activity: "${title}" (${start_at}).`]
    );
  }

  broadcastChange('activity_created');
  res.json({ ok: true, id: act.id });
});

app.post('/activity-requests/:id/approve', auth, requireAdmin, async (req, res) => {
  const actId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(actId)) {
    return res.status(400).json({ error: 'Invalid activity request id.' });
  }
  const act = (await pool.query('select * from activity_requests where id = $1', [actId])).rows[0];
  if (!act) return res.status(404).json({ error: 'Activity request not found.' });

  await pool.query('update activity_requests set status = $1 where id = $2', ['Approved', actId]);

  await pool.query(
    `insert into schedules (faculty_id, title, type, start_at, end_at, all_day, status)
     values ($1, $2, 'activity', $3::timestamptz, $4::timestamptz, false, 'Approved')`,
    [act.faculty_id, act.title, act.start_at, act.end_at]
  );

  await pool.query(
    `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
    [act.faculty_id, 'Activity Approved', `Your activity request "${act.title}" has been approved and added to the schedule.`]
  );

  broadcastChange('activity_approved');
  res.json({ ok: true });
});

app.post('/activity-requests/:id/reject', auth, requireAdmin, async (req, res) => {
  const actId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(actId)) {
    return res.status(400).json({ error: 'Invalid activity request id.' });
  }
  const act = (await pool.query('select * from activity_requests where id = $1', [actId])).rows[0];
  if (!act) return res.status(404).json({ error: 'Activity request not found.' });

  await pool.query('update activity_requests set status = $1 where id = $2', ['Rejected', actId]);

  await pool.query(
    `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
    [act.faculty_id, 'Activity Rejected', `Your activity request "${act.title}" has been rejected.`]
  );

  broadcastChange('activity_rejected');
  res.json({ ok: true });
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

  const leave = (await pool.query('select * from leave_requests where id = $1', [leaveId])).rows[0];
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

  // Notify substitute
  await pool.query(
    `insert into notifications (faculty_id, title, message) values ($1, $2, $3)`,
    [subId, 'Substitute Assignment', `You have been assigned as substitute teacher for leave request: "${leave.title}" (${leave.start_date} to ${leave.end_date}).`]
  );

  broadcastChange('substitute_assigned');
  res.json({ ok: true });
});

// Notifications routes
app.get('/notifications', auth, async (req, res) => {
  const { rows } = await pool.query(
    `select id, title, message, read, to_char(created_at, 'YYYY-MM-DD HH24:MI') as created_at
       from notifications
      where faculty_id = $1
      order by created_at desc`,
    [req.user.sub]
  );
  res.json(rows);
});

app.post('/notifications/:id/read', auth, async (req, res) => {
  const notifId = Number.parseInt(req.params.id, 10);
  await pool.query('update notifications set read = true where id = $1 and faculty_id = $2', [notifId, req.user.sub]);
  res.json({ ok: true });
});

// ---------- Admin Edit / Delete ----------
app.put('/schedules/:id', auth, requireAdmin, async (req, res) => {
  const schId = Number.parseInt(req.params.id, 10);
  const { faculty_id, title, type, start_at, end_at, all_day, status } = req.body || {};
  if (!Number.isInteger(schId)) return res.status(400).json({ error: 'Invalid schedule id.' });

  const facultyIdInt = faculty_id !== undefined && faculty_id !== null && faculty_id !== '' ? Number.parseInt(faculty_id, 10) : null;

  await pool.query(
    `update schedules
        set faculty_id = $1, title = $2, type = $3, start_at = $4::timestamptz, end_at = $5::timestamptz, all_day = $6, status = $7
      where id = $8`,
    [facultyIdInt, title, type, start_at, end_at, Boolean(all_day), status || 'Active', schId]
  );
  broadcastChange('schedule_updated');
  res.json({ ok: true });
});

app.delete('/schedules/:id', auth, requireAdmin, async (req, res) => {
  const schId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(schId)) return res.status(400).json({ error: 'Invalid schedule id.' });
  await pool.query('delete from schedules where id = $1', [schId]);
  broadcastChange('schedule_deleted');
  res.json({ ok: true });
});

app.delete('/leaves/:id', auth, requireAdmin, async (req, res) => {
  const leaveId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(leaveId)) return res.status(400).json({ error: 'Invalid leave id.' });
  await pool.query('delete from leave_requests where id = $1', [leaveId]);
  broadcastChange('leave_deleted');
  res.json({ ok: true });
});

app.delete('/activity-requests/:id', auth, requireAdmin, async (req, res) => {
  const actId = Number.parseInt(req.params.id, 10);
  if (!Number.isInteger(actId)) return res.status(400).json({ error: 'Invalid activity id.' });
  await pool.query('delete from activity_requests where id = $1', [actId]);
  broadcastChange('activity_deleted');
  res.json({ ok: true });
});

// ---------- errors ----------
app.use((req, res) => res.status(404).json({ error: 'Not found.' }));
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Server error. Please try again.' });
});

// Export express app for serverless platforms (e.g., Vercel)
module.exports = app;

// If run directly via Node (e.g. `npm start`), start HTTP server locally
if (require.main === module) {
  const port = process.env.PORT || 3000;
  async function start() {
    try {
      await ensureSchema();
      console.log('Connected to Neon. Database schema is ready.');
    } catch (e) {
      console.error('Could not prepare the database. Check DATABASE_URL in backend/.env');
      console.error(e.message);
      process.exit(1);
    }
    app.listen(port, () => console.log(`API listening on http://localhost:${port}`));
  }
  start();
}
