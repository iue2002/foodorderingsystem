const { sequelize } = require('../models');

async function addCancelByField() {
  try {
    console.log('Adding cancel_reason and cancel_by fields to orders table...');
    
    // 先添加 cancel_reason
    await sequelize.query(`
      ALTER TABLE orders
      ADD COLUMN cancel_reason VARCHAR(255) DEFAULT NULL AFTER pay_time
    `);
    console.log('✅ cancel_reason field added!');
  } catch (error) {
    if (error.message.includes('Duplicate column name')) {
      console.log('cancel_reason field already exists, skipping...');
    } else {
      console.error('Error adding cancel_reason:', error.message);
    }
  }

  try {
    // 添加 cancel_by
    await sequelize.query(`
      ALTER TABLE orders
      ADD COLUMN cancel_by VARCHAR(32) DEFAULT NULL AFTER cancel_reason
    `);
    console.log('✅ cancel_by field added!');
  } catch (error) {
    if (error.message.includes('Duplicate column name')) {
      console.log('cancel_by field already exists, skipping...');
    } else {
      console.error('Error adding cancel_by:', error.message);
    }
  }

  console.log('Done!');
  process.exit(0);
}

addCancelByField();
