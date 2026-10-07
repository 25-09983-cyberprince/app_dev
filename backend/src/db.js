require('dotenv').config();
const { Pool } = require('pg');

const raw = process.env.DATABASE_URL;
if (!raw) {
  throw new Error('DATABASE_URL is not set. Copy .env.example to .env and paste your Neon connection string.');
}

// Neon's copy-paste string may include channel_binding=require, which
// node-postgres does not support. Strip it; TLS (sslmode=require) stays.
const url = new URL(raw);
url.searchParams.delete('channel_binding');

const pool = new Pool({
  connectionString: url.toString(),
  max: 5,
  connectionTimeoutMillis: 15000, // allows for Neon waking from scale-to-zero
  idleTimeoutMillis: 30000,
});

// Neon closes idle connections; without this handler that would crash the server.
pool.on('error', (err) => console.error('Idle database connection error:', err.message));

module.exports = pool;
