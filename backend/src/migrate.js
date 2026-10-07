// Creates the tables if they don't exist. Safe to run any number of times.
// Usage: npm run migrate
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const pool = require('./db');

async function ensureSchema() {
  const sql = fs.readFileSync(path.join(__dirname, '..', 'schema.sql'), 'utf8');
  await pool.query(sql);
}

module.exports = { ensureSchema };

if (require.main === module) {
  ensureSchema()
    .then(() => console.log('Schema is ready (faculty, schedules, leave_requests).'))
    .catch((e) => {
      console.error('Migration failed:', e.message);
      process.exitCode = 1;
    })
    .finally(() => pool.end());
}
