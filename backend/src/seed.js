// Adds sample faculty, schedules and one leave request.
// Only runs on an EMPTY database (never overwrites real data).
require('dotenv').config();
const bcrypt = require('bcryptjs');
const pool = require('./db');
const { ensureSchema } = require('./migrate');

const password = process.env.SEED_PASSWORD || 'ChangeMe123!';
const today = new Date().toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' }); // YYYY-MM-DD
const at = (hhmm) => new Date(`${today}T${hhmm}:00+08:00`);

async function main() {
  await ensureSchema();
  const { rows: [{ count }] } = await pool.query('select count(*)::int as count from faculty');
  if (count > 0) {
    console.log('Faculty table is not empty - skipping seed.');
    return;
  }

  const hash = await bcrypt.hash(password, 10);
  const people = [
    ['admin', 'Sr. Lina L. Amante, FdCC', 'admin'],
    ['msantos', 'Mrs. M. Santos', 'faculty'],
    ['jdelacruz', 'Mr. J. Dela Cruz', 'faculty'],
    ['adimaculangan', 'Miss A. Dimaculangan', 'faculty'],
  ];
  const id = {};
  for (const [username, name, role] of people) {
    const { rows: [r] } = await pool.query(
      'insert into faculty (username, full_name, role, password_hash) values ($1,$2,$3,$4) returning id',
      [username, name, role, hash]
    );
    id[username] = r.id;
  }

  const schedules = [
    [id.msantos, 'Grade 12 Math Class', 'classSession', '07:30', '08:30', false, 'Active'],
    [id.admin, 'Institutional Academic Council Meeting', 'meeting', '09:00', '10:30', false, 'Active'],
    [id.admin, 'Faculty Evaluation Review', 'meeting', '10:00', '11:00', false, 'Active'],
    [id.jdelacruz, 'Emergency Medical Leave Request', 'leave', '00:00', '23:59', true, 'Pending Substitute'],
    [id.adimaculangan, 'PEAC Regional Seminar Workshop', 'seminar', '13:00', '16:00', false, 'Active'],
    [null, 'Living-giving Education Assembly', 'activity', '16:15', '17:15', false, 'Active'],
  ];
  for (const [fid, title, type, start, end, allDay, status] of schedules) {
    await pool.query(
      `insert into schedules (faculty_id, title, type, start_at, end_at, all_day, status)
       values ($1,$2,$3,$4,$5,$6,$7)`,
      [fid, title, type, at(start), at(end), allDay, status]
    );
  }

  await pool.query(
    `insert into leave_requests (faculty_id, title, start_date, end_date)
     values ($1, 'Emergency Medical Leave Request', $2::date, $2::date)`,
    [id.jdelacruz, today]
  );

  console.log(`Seeded. Sign in as admin / msantos / jdelacruz / adimaculangan with password: ${password}`);
}

main()
  .catch((e) => { console.error(e); process.exitCode = 1; })
  .finally(() => pool.end());
