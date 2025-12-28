const { sequelize } = require('../models');

async function updateOrderStatusEnum() {
  try {
    console.log('Updating orders.status enum...');

    // MySQL 中修改 ENUM 的方式比较复杂，需要重新定义
    await sequelize.query(`
      ALTER TABLE orders
      MODIFY COLUMN status ENUM('pending','delivering','delivered','completed','cancelled')
      DEFAULT 'pending'
    `);
    
    console.log('✅ Orders status enum updated successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(0);
  }
}

updateOrderStatusEnum();
