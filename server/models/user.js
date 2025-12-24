const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('user', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    username: { type: DataTypes.STRING(32), allowNull: false, unique: true },
    password: { type: DataTypes.STRING(128), allowNull: false },
    phone: { type: DataTypes.STRING(20), allowNull: true },
    email: { type: DataTypes.STRING(128), allowNull: true },
    avatar: { type: DataTypes.STRING(255), allowNull: true },
    // status: 'pending' 用于商家申请等待审核；'active' 正常，'locked' 禁用
    status: { type: DataTypes.ENUM('pending','active','locked'), defaultValue: 'active' },
    last_login_time: { type: DataTypes.DATE, allowNull: true },
    role: { type: DataTypes.ENUM('customer','admin','merchant','courier'), defaultValue: 'customer' },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'user',
    timestamps: false,
  });
};
