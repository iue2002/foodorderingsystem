const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('promotion', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    name: { type: DataTypes.STRING(128), allowNull: false },
    type: { type: DataTypes.STRING(32), defaultValue: 'discount' },
    config: { type: DataTypes.TEXT, allowNull: true },
    start_time: { type: DataTypes.DATE, allowNull: true },
    end_time: { type: DataTypes.DATE, allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'promotion',
    timestamps: false
  });
};
