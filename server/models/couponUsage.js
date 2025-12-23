const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('coupon_usage', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    coupon_id: { type: DataTypes.INTEGER, allowNull: false },
    user_id: { type: DataTypes.INTEGER, allowNull: false },
    order_id: { type: DataTypes.INTEGER, allowNull: true },
    amount_saved: { type: DataTypes.DECIMAL(10,2), allowNull: false, defaultValue: 0 },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'coupon_usage',
    timestamps: false
  });
};
