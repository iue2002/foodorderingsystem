require('dotenv').config();
const { sequelize } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    console.log('DB connected');
    const sql = "ALTER TABLE `user` MODIFY COLUMN `status` ENUM('pending','active','locked') DEFAULT 'active';";
    await sequelize.query(sql);
    console.log('Altered user.status enum to include pending');
    process.exit(0);
  } catch (err) {
    console.error(err && err.stack ? err.stack : err);
    process.exit(2);
  }
}

run();
