const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  user: process.env.DB_USER || 'postgres',
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'db_wishlist',
  password: process.env.DB_PASSWORD || 'root', // atau '' jika tanpa password
  port: process.env.DB_PORT || 5432,
});

pool.connect((err) => {
  if (err) {
    console.error('❌ Gagal terhubung ke PostgreSQL:', err.stack);
  } else {
    console.log('✅ Terhubung ke database PostgreSQL Laragon!');
  }
});

module.exports = pool;