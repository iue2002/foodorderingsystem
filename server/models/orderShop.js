const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('order_shop', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    order_id: { type: DataTypes.INTEGER, allowNull: false },
    merchant_id: { type: DataTypes.INTEGER, allowNull: false },
    status: { type: DataTypes.ENUM('pending','processing','finished','cancelled'), defaultValue: 'pending' },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'order_shop',
    timestamps: false,
  });
};
