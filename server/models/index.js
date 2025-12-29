const Sequelize = require('sequelize');
const sequelize = require('../config/database');

const User = require('./user')(sequelize);
const Dish = require('./dish')(sequelize);
const Order = require('./order')(sequelize);
const OrderDetail = require('./orderDetail')(sequelize);
const Category = require('./category')(sequelize);
const Address = require('./address')(sequelize);
const Review = require('./review')(sequelize);
const Log = require('./log')(sequelize);
const OrderShop = require('./orderShop')(sequelize);
const Shop = require('./shop')(sequelize);

// associations
Order.belongsTo(User, { foreignKey: 'user_id', as: 'user' });
Order.hasMany(OrderDetail, { foreignKey: 'order_id', as: 'items' });
OrderDetail.belongsTo(Order, { foreignKey: 'order_id', as: 'order' });
OrderDetail.belongsTo(Dish, { foreignKey: 'dish_id' });
// additional associations
// link dish -> merchant (user)
Dish.belongsTo(User, { foreignKey: 'merchant_id' });
User.hasMany(Dish, { foreignKey: 'merchant_id' });

Dish.belongsTo(Category, { foreignKey: 'category_id' });
Category.hasMany(Dish, { foreignKey: 'category_id' });
Address.belongsTo(User, { foreignKey: 'user_id' });
User.hasMany(Address, { foreignKey: 'user_id' });
Order.belongsTo(Address, { foreignKey: 'address_id', as: 'address' });
Review.belongsTo(User, { foreignKey: 'user_id' });
Review.belongsTo(Dish, { foreignKey: 'dish_id' });
Review.belongsTo(Order, { foreignKey: 'order_id' });
Order.hasMany(Review, { foreignKey: 'order_id' });
Log.belongsTo(User, { foreignKey: 'user_id' });

// per-merchant order status
OrderShop.belongsTo(Order, { foreignKey: 'order_id' });
Order.hasMany(OrderShop, { foreignKey: 'order_id' });
OrderShop.belongsTo(User, { foreignKey: 'merchant_id', as: 'merchant' });
User.hasMany(OrderShop, { foreignKey: 'merchant_id' });

// shop associations
Shop.belongsTo(User, { foreignKey: 'merchant_id' });
User.hasOne(Shop, { foreignKey: 'merchant_id' });
Dish.belongsTo(Shop, { foreignKey: 'shop_id' });
Shop.hasMany(Dish, { foreignKey: 'shop_id' });
// order-shop associations
Order.belongsTo(Shop, { foreignKey: 'shop_id', as: 'shop' });
Shop.hasMany(Order, { foreignKey: 'shop_id' });

module.exports = {
  sequelize,
  User,
  Dish,
  Order,
  OrderDetail,
  Category,
  Address,
  Review,
  Log,
  OrderShop,
  Shop,
};
