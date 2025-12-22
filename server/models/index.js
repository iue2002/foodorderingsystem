const Sequelize = require('sequelize');
const sequelize = require('../config/database');

const User = require('./user')(sequelize);
const Dish = require('./dish')(sequelize);

module.exports = {
  sequelize,
  User,
  Dish,
};
