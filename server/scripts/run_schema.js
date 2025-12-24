const fs = require('fs');
const path = require('path');
const seq = require('../config/database');

async function run() {
  try {
    const p = path.resolve(__dirname, '..', '..', 'db', 'schema.sql');
    console.log('Reading', p);
    const sql = fs.readFileSync(p, 'utf8');

    // naive split by semicolon - works for simple schema.sql
    const statements = sql
      .split(/;\s*\n/)
      .map(s => s.trim())
      .filter(s => s.length > 0 && !s.startsWith('--'));

    for (const st of statements) {
      console.log('Executing statement...');
      try {
        await seq.query(st);
      } catch (e) {
        console.error('Statement failed:', e.message || e);
      }
    }

    console.log('Done running schema.sql');
    process.exit(0);
  } catch (e) {
    console.error('Error running schema:', e && e.stack ? e.stack : e);
    process.exit(1);
  }
}

run();
