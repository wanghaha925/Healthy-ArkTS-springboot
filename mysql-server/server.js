require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

const app = express();
app.use(cors());
app.use(express.json());

const pool = mysql.createPool({
  host: process.env.MYSQL_HOST || '127.0.0.1',
  port: Number(process.env.MYSQL_PORT || 3306),
  user: process.env.MYSQL_USER || 'root',
  password: process.env.MYSQL_PASSWORD || '',
  database: process.env.MYSQL_DATABASE || 'healthy_app',
  waitForConnections: true,
  connectionLimit: 10
});

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ ok: true });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.get('/api/users', async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM user ORDER BY id DESC');
  res.json(rows);
});

app.get('/api/users/phone/:phone', async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM user WHERE phone = ? LIMIT 1', [req.params.phone]);
  res.json(rows[0] || null);
});

app.get('/api/users/username/:username', async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM user WHERE username = ? LIMIT 1', [req.params.username]);
  res.json(rows[0] || null);
});

app.get('/api/users/:id', async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM user WHERE id = ?', [req.params.id]);
  res.json(rows[0] || null);
});

app.post('/api/users', async (req, res) => {
  const { username, password, phone, create_time } = req.body || {};
  if (!username || !password || !phone) {
    return res.status(400).json({ message: 'username/password/phone is required' });
  }
  try {
    const [result] = await pool.query(
      'INSERT INTO user (username, password, phone, create_time) VALUES (?, ?, ?, ?)',
      [username, password, phone, create_time || new Date().toISOString()]
    );
    const [rows] = await pool.query('SELECT * FROM user WHERE id = ?', [result.insertId]);
    res.status(201).json(rows[0]);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

app.delete('/api/users/:id', async (req, res) => {
  await pool.query('DELETE FROM user WHERE id = ?', [req.params.id]);
  res.status(204).send();
});

app.get('/api/healthy', async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM healthy ORDER BY id DESC');
  res.json(rows);
});

app.get('/api/healthy/user/:userId', async (req, res) => {
  const [rows] = await pool.query(
    'SELECT * FROM healthy WHERE user_id = ? ORDER BY id DESC LIMIT 1',
    [req.params.userId]
  );
  res.json(rows[0] || null);
});

app.get('/api/healthy/:id', async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM healthy WHERE id = ?', [req.params.id]);
  res.json(rows[0] || null);
});

app.post('/api/healthy', async (req, res) => {
  const {
    user_id,
    heart_rate,
    max_rate,
    state_rate,
    lactic_acid_valve_heart_rate,
    sleep_time,
    blood_pressure,
    create_time
  } = req.body || {};

  const [result] = await pool.query(
    `INSERT INTO healthy
      (user_id, heart_rate, max_rate, state_rate, lactic_acid_valve_heart_rate, sleep_time, blood_pressure, create_time)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      user_id || null,
      heart_rate || '',
      max_rate || '',
      state_rate || '',
      lactic_acid_valve_heart_rate || '',
      sleep_time || '',
      blood_pressure || '',
      create_time || new Date().toISOString()
    ]
  );
  const [rows] = await pool.query('SELECT * FROM healthy WHERE id = ?', [result.insertId]);
  res.status(201).json(rows[0]);
});

app.delete('/api/healthy/:id', async (req, res) => {
  await pool.query('DELETE FROM healthy WHERE id = ?', [req.params.id]);
  res.status(204).send();
});

app.get('/api/sports', async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM sport ORDER BY id DESC');
  res.json(rows);
});

app.get('/api/sports/user/:userId', async (req, res) => {
  const [rows] = await pool.query(
    'SELECT * FROM sport WHERE user_id = ? ORDER BY id DESC LIMIT 1',
    [req.params.userId]
  );
  res.json(rows[0] || null);
});

app.get('/api/sports/:id', async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM sport WHERE id = ?', [req.params.id]);
  res.json(rows[0] || null);
});

app.post('/api/sports', async (req, res) => {
  const { user_id, calorie, average_heartbeat, create_time } = req.body || {};
  const [result] = await pool.query(
    'INSERT INTO sport (user_id, calorie, average_heartbeat, create_time) VALUES (?, ?, ?, ?)',
    [user_id || null, calorie || '', average_heartbeat || '', create_time || new Date().toISOString()]
  );
  const [rows] = await pool.query('SELECT * FROM sport WHERE id = ?', [result.insertId]);
  res.status(201).json(rows[0]);
});

app.delete('/api/sports/:id', async (req, res) => {
  await pool.query('DELETE FROM sport WHERE id = ?', [req.params.id]);
  res.status(204).send();
});

app.get('/api/healthy-news', async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM healthy_news ORDER BY id DESC');
  res.json(rows);
});

app.post('/api/healthy-news', async (req, res) => {
  const { title, content, image_source, reporter, create_time } = req.body || {};
  const [result] = await pool.query(
    'INSERT INTO healthy_news (title, content, image_source, reporter, create_time) VALUES (?, ?, ?, ?, ?)',
    [title || '', content || '', image_source || '', reporter || '', create_time || new Date().toISOString()]
  );
  const [rows] = await pool.query('SELECT * FROM healthy_news WHERE id = ?', [result.insertId]);
  res.status(201).json(rows[0]);
});

app.delete('/api/healthy-news/:id', async (req, res) => {
  await pool.query('DELETE FROM healthy_news WHERE id = ?', [req.params.id]);
  res.status(204).send();
});

app.use((err, _req, res, _next) => {
  res.status(500).json({ message: err.message || 'Internal server error' });
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => {
  console.log(`MySQL API running at http://127.0.0.1:${port}`);
});
