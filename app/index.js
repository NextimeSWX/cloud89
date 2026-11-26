const express = require('express');
const { Pool } = require('pg');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 3000;
const INSTANCE_NAME = process.env.INSTANCE_NAME || os.hostname();

// Compteur de visites global en mémoire
let visitCount = 0;

app.use((req, res, next) => {
  visitCount++;
  next();
});

// Configuration PostgreSQL via variables d'environnement
const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  connectionTimeoutMillis: 2000
});

// 1. Healthcheck /health
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'OK', instance: INSTANCE_NAME });
});

// 2. Page d'accueil (Affiche le nom de l'instance qui répond)
app.get('/', (req, res) => {
  res.send(`<h1>Cloud89 App</h1><p>Instance qui répond : <strong>${INSTANCE_NAME}</strong></p>`);
});

// 3. Page /db (Écrit puis relit dans PostgreSQL)
app.get('/db', async (req, res) => {
  try {
    await pool.query('CREATE TABLE IF NOT EXISTS test_visits (id SERIAL PRIMARY KEY, ts TIMESTAMP DEFAULT NOW());');
    await pool.query('INSERT INTO test_visits DEFAULT VALUES;');
    const result = await pool.query('SELECT COUNT(*) FROM test_visits;');
    res.json({
      message: 'Écriture et lecture réussies dans Postgres !',
      total_db_entries: result.rows[0].count,
      instance: INSTANCE_NAME
    });
  } catch (err) {
    res.status(500).json({ error: err.message, instance: INSTANCE_NAME });
  }
});

// 4. Page /kill (Arrête brutalement le processus)
app.get('/kill', (req, res) => {
  res.send(`Arrêt de l'instance ${INSTANCE_NAME}...`);
  console.log(`[KILL] Arrêt brutal demandé sur ${INSTANCE_NAME}`);
  process.exit(1);
});

// 5. Page /stats (Affiche le nombre total de visites)
app.get('/stats', (req, res) => {
  res.json({ total_visits: visitCount, instance: INSTANCE_NAME });
});

app.listen(PORT, () => {
  console.log(`App Cloud89 démarrée sur le port ${PORT} (Instance: ${INSTANCE_NAME})`);
});