const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('dish', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    name: { type: DataTypes.STRING(100), allowNull: false },
    price: { type: DataTypes.DECIMAL(10,2), allowNull: false },
    image: { type: DataTypes.STRING(255), allowNull: true },
    description: { type: DataTypes.TEXT, allowNull: true },
    status: { type: DataTypes.TINYINT, defaultValue: 1 },
    category_id: { type: DataTypes.INTEGER, allowNull: true },
    // merchant_id: references user.id for the merchant who owns this dish (nullable for platform/global items)
    merchant_id: { type: DataTypes.INTEGER, allowNull: true },
    // shop_id: optional reference to the shop/store this dish belongs to
    shop_id: { type: DataTypes.INTEGER, allowNull: true },
    stock: { type: DataTypes.INTEGER, defaultValue: 0 },
    sales: { type: DataTypes.INTEGER, defaultValue: 0 },
    available_from: { type: DataTypes.DATE, allowNull: true },
    available_to: { type: DataTypes.DATE, allowNull: true },
    create_time: { type: DataTypes.DATE, defaultValue: DataTypes.NOW }
  }, {
    tableName: 'dish',
    timestamps: false,
  });
};
