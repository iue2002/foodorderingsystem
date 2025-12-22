const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('order_detail', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    order_id: { type: DataTypes.INTEGER, allowNull: false },
    dish_id: { type: DataTypes.INTEGER, allowNull: false },
    quantity: { type: DataTypes.INTEGER, allowNull: false },
    price: { type: DataTypes.DECIMAL(10,2), allowNull: false }
  }, {
    tableName: 'order_detail',
    timestamps: false,
  });
};
