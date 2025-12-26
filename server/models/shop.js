const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('shop', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    name: { type: DataTypes.STRING(128), allowNull: false },
    description: { type: DataTypes.TEXT, allowNull: true },
    // image may contain base64 data; use LONGTEXT to store safely
    image: { type: DataTypes.TEXT('long'), allowNull: true },
    merchant_id: { type: DataTypes.INTEGER, allowNull: false },
    status: { type: DataTypes.ENUM('pending','active','rejected','closed'), defaultValue: 'pending' },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'shop',
    timestamps: false,
  });
};
