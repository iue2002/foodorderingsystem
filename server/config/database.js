const path = require('path');
const { Sequelize } = require('sequelize');
// load .env from server directory to ensure DB credentials are available
require('dotenv').config({ path: path.resolve(__dirname, '..', '.env') });

const sequelize = new Sequelize(process.env.DB_NAME || 'food_ordering', process.env.DB_USER || 'root', process.env.DB_PASS || '', {
  host: process.env.DB_HOST || '127.0.0.1',
  dialect: 'mysql',
  logging: false,
});

module.exports = sequelize;
