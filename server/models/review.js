const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('review', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    order_id: { type: DataTypes.INTEGER, allowNull: false },
    user_id: { type: DataTypes.INTEGER, allowNull: false },
    dish_id: { type: DataTypes.INTEGER, allowNull: false },
    score: { type: DataTypes.TINYINT, allowNull: false },
    content: { type: DataTypes.TEXT, allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'review',
    timestamps: false
  });
};
