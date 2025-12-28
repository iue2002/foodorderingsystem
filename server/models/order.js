const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('orders', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    user_id: { type: DataTypes.INTEGER, allowNull: false },
    shop_id: { type: DataTypes.INTEGER, allowNull: true },
    merchant_id: { type: DataTypes.INTEGER, allowNull: true },
    total_price: { type: DataTypes.DECIMAL(10,2), allowNull: false },
    status: { type: DataTypes.ENUM('pending','delivering','delivered','completed','cancelled'), defaultValue: 'pending' },
    address_id: { type: DataTypes.INTEGER, allowNull: true },
    pay_type: { type: DataTypes.ENUM('wechat','alipay','cash'), defaultValue: 'wechat' },
    pay_time: { type: DataTypes.DATE, allowNull: true },
    cancel_reason: { type: DataTypes.STRING(255), allowNull: true },
    cancel_by: { type: DataTypes.STRING(32), allowNull: true },  // 取消方：customer/merchant
    remark: { type: DataTypes.STRING(255), allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'orders',
    timestamps: false,
  });
};
