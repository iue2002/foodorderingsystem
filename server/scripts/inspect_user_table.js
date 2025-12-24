require('dotenv').config();
const { sequelize } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    const [rows] = await sequelize.query("SHOW CREATE TABLE `user`;");
    console.log(rows[0]);
    process.exit(0);
  } catch (err) {
    console.error(err && err.stack ? err.stack : err);
    process.exit(2);
  }
}

run();
