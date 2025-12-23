const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('log', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    user_id: { type: DataTypes.INTEGER, allowNull: true },
    action: { type: DataTypes.STRING(64), allowNull: false },
    target_type: { type: DataTypes.STRING(64), allowNull: true },
    target_id: { type: DataTypes.INTEGER, allowNull: true },
    detail: { type: DataTypes.TEXT, allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'log',
    timestamps: false
  });
};
