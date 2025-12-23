const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('orders', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    user_id: { type: DataTypes.INTEGER, allowNull: false },
    total_price: { type: DataTypes.DECIMAL(10,2), allowNull: false },
    coupon_id: { type: DataTypes.INTEGER, allowNull: true },
    discount_amount: { type: DataTypes.DECIMAL(10,2), allowNull: true, defaultValue: 0 },
    status: { type: DataTypes.ENUM('pending','paid','finished','cancelled'), defaultValue: 'pending' },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'orders',
    timestamps: false,
  });
};
