const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('address', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    user_id: { type: DataTypes.INTEGER, allowNull: false },
    consignee: { type: DataTypes.STRING(64), allowNull: true },
    phone: { type: DataTypes.STRING(32), allowNull: true },
    detail: { type: DataTypes.STRING(255), allowNull: true },
    is_default: { type: DataTypes.TINYINT, defaultValue: 0 }
  }, {
    tableName: 'address',
    timestamps: false
  });
};
