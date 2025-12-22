const Sequelize = require('sequelize');
const sequelize = require('../config/database');

const User = require('./user')(sequelize);
const Dish = require('./dish')(sequelize);
const Order = require('./order')(sequelize);
const OrderDetail = require('./orderDetail')(sequelize);

// associations
Order.belongsTo(User, { foreignKey: 'user_id' });
Order.hasMany(OrderDetail, { foreignKey: 'order_id' });
OrderDetail.belongsTo(Order, { foreignKey: 'order_id' });
OrderDetail.belongsTo(Dish, { foreignKey: 'dish_id' });

module.exports = {
  sequelize,
  User,
  Dish,
  Order,
  OrderDetail,
};
