const express = require('express');
const { Pool } = require('pg');

const app = express();
const port = 3000;

// DB connection from env
const pool = new Pool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "appuser",
  password: process.env.DB_PASSWORD || "appsecret",
  database: process.env.DB_NAME || "appdb",
  port: 5432
});

// health check
app.get('/healthz', (req, res) => res.send('OK'));

// main endpoint
app.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT NOW() as time');
    res.send(`
      <h1>HA Sample App ${process.env.APP_VERSION || 'v1'}</h1>
      <p>Hostname: ${process.env.HOSTNAME}</p>
      <p>DB Time: ${result.rows[0].time}</p>
    `);
  } catch (err) {
    console.error(err);
    res.status(500).send('DB connection failed');
  }
});

app.listen(port, () => {
  console.log(`App running on port ${port}`);
});

