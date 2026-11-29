require('dotenv').config();
const express = require('express');
const { Pool } = require('pg');
const crypto = require('crypto');
const path = require('path');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: Number(process.env.DB_PORT) || 5432,
  database: process.env.DB_NAME || 'disaster_management',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD
});

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// --- Admin login (simple token kept in memory; restarting the server logs admins out) ---
const tokens = new Set();
const isAdmin = req => tokens.has((req.headers.authorization || '').replace('Bearer ', ''));
const needAdmin = (req, res, next) => isAdmin(req) ? next() : res.status(401).json({ error: 'Admin login required' });
const wrap = fn => (req, res) => fn(req, res).catch(e => res.status(400).json({ error: e.message }));
const log = msg => pool.query('insert into activity_log(message) values($1)', [msg]).catch(() => {});

app.post('/api/login', (req, res) => {
  if (req.body.password !== (process.env.ADMIN_PASSWORD || 'admin123'))
    return res.status(401).json({ error: 'Wrong password' });
  const t = crypto.randomBytes(24).toString('hex');
  tokens.add(t);
  res.json({ token: t });
});

// --- Tables: which columns may be written, who may read, how to sort ---
const TABLES = {
  incidents: { cols: ['title','type','severity','status','location','latitude','longitude','reporter_name','reporter_phone','description'], read: 'public', order: 'created_at desc', label: 'title' },
  shelters:  { cols: ['name','location','capacity','occupied','contact'], read: 'public', order: 'name' },
  volunteers:{ cols: ['name','phone','skill','status','incident_id'], read: 'admin', order: 'name' },
  resources: { cols: ['name','category','quantity','unit','location','min_level'], read: 'admin', order: 'name' }
};

for (const [t, c] of Object.entries(TABLES)) {
  const base = '/api/' + t;
  const label = c.label || 'name';
  const one = t.slice(0, -1);

  app.get(base, c.read === 'public' ? (q, s, n) => n() : needAdmin,
    wrap(async (q, s) => s.json((await pool.query(`select * from ${t} order by ${c.order}`)).rows)));

  // Anyone may report an incident; everything else needs admin
  app.post(base, wrap(async (q, s) => {
    const admin = isAdmin(q);
    if (!admin && t !== 'incidents') return s.status(401).json({ error: 'Admin login required' });
    const b = { ...q.body };
    if (!admin) delete b.status; // public reports always start as "Reported"
    const k = c.cols.filter(x => b[x] !== undefined && b[x] !== '');
    if (!k.length) throw new Error('No data sent');
    const r = await pool.query(
      `insert into ${t}(${k.join(',')}) values(${k.map((_, i) => '$' + (i + 1)).join(',')}) returning *`,
      k.map(x => b[x]));
    log(`${admin ? 'Admin added' : 'Public reported'} ${one}: ${r.rows[0][label]}`);
    s.status(201).json(r.rows[0]);
  }));

  app.put(base + '/:id', needAdmin, wrap(async (q, s) => {
    const k = c.cols.filter(x => x in q.body);
    if (!k.length) throw new Error('No data sent');
    const r = await pool.query(
      `update ${t} set ${k.map((x, i) => `${x}=$${i + 1}`).join(',')}, updated_at=now() where id=$${k.length + 1} returning *`,
      [...k.map(x => q.body[x] === '' ? null : q.body[x]), q.params.id]);
    if (!r.rowCount) return s.status(404).json({ error: 'Not found' });
    log(`Admin updated ${one}: ${r.rows[0][label]}`);
    s.json(r.rows[0]);
  }));

  app.delete(base + '/:id', needAdmin, wrap(async (q, s) => {
    const r = await pool.query(`delete from ${t} where id=$1 returning *`, [q.params.id]);
    if (!r.rowCount) return s.status(404).json({ error: 'Not found' });
    log(`Admin deleted ${one}: ${r.rows[0][label]}`);
    s.json({ ok: true });
  }));
}

app.get('/api/activity', needAdmin, wrap(async (q, s) =>
  s.json((await pool.query('select * from activity_log order by id desc limit 12')).rows)));

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`Open http://localhost:${port}`));
pool.query('select 1')
  .then(() => console.log('Connected to PostgreSQL'))
  .catch(e => console.error('Cannot connect to PostgreSQL. Check your .env file:', e.message));
