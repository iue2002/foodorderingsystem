const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('coupon', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    code: { type: DataTypes.STRING(64), allowNull: false, unique: true },
    discount: { type: DataTypes.DECIMAL(10,2), allowNull: false },
    min_amount: { type: DataTypes.DECIMAL(10,2), defaultValue: 0 },
    start_time: { type: DataTypes.DATE, allowNull: true },
    end_time: { type: DataTypes.DATE, allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'coupon',
    timestamps: false
  });
};
