require('dotenv').config();
const { sequelize } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    console.log('DB connected');
    const sql = `CREATE TABLE IF NOT EXISTS \`shop\` (
      \`id\` int NOT NULL AUTO_INCREMENT,
      \`name\` varchar(128) NOT NULL,
      \`description\` text,
      \`image\` varchar(255),
      \`merchant_id\` int NOT NULL,
      \`status\` enum('pending','active','rejected') DEFAULT 'pending',
      \`create_time\` datetime DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (\`id\`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;`;
    await sequelize.query(sql);
    console.log('shop table ensured');
    process.exit(0);
  } catch (err) {
    console.error(err && err.stack ? err.stack : err);
    process.exit(2);
  }
}

run();
