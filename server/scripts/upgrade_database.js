const mysql = require('mysql2/promise');

const dbConfig = {
  host: '127.0.0.1',
  user: 'root',
  password: '8520',
  database: 'food_ordering'
};

async function upgradeDatabase() {
  const conn = await mysql.createConnection(dbConfig);

  try {
    console.log('=== 开始数据库结构升级 ===\n');

    // 1. 检查orders表是否已有shop_id字段
    console.log('1. 检查 orders 表结构...');
    const [columns] = await conn.query('SHOW COLUMNS FROM orders');
    const hasShopId = columns.some(col => col.Field === 'shop_id');
    const hasMerchantId = columns.some(col => col.Field === 'merchant_id');

    if (!hasShopId) {
      console.log('   添加 shop_id 字段到 orders 表...');
      await conn.query('ALTER TABLE orders ADD COLUMN shop_id INT DEFAULT NULL AFTER user_id');
      console.log('   ✓ shop_id 字段已添加');
    } else {
      console.log('   ✓ shop_id 字段已存在');
    }

    if (!hasMerchantId) {
      console.log('   添加 merchant_id 字段到 orders 表...');
      await conn.query('ALTER TABLE orders ADD COLUMN merchant_id INT DEFAULT NULL AFTER shop_id');
      console.log('   ✓ merchant_id 字段已添加');
    } else {
      console.log('   ✓ merchant_id 字段已存在');
    }

    // 添加外键约束
    console.log('\n2. 添加外键约束...');
    try {
      await conn.query('ALTER TABLE orders ADD FOREIGN KEY (shop_id) REFERENCES shop(id) ON DELETE SET NULL');
      console.log('   ✓ shop_id 外键已添加');
    } catch (e) {
      if (e.code === 'ER_FOREIGN_KEY_EXISTS' || e.code === 'ER_DUP_CONSTRAINT') {
        console.log('   ✓ shop_id 外键已存在');
      } else {
        console.log('   ! shop_id 外键添加失败:', e.message);
      }
    }

    try {
      await conn.query('ALTER TABLE orders ADD FOREIGN KEY (merchant_id) REFERENCES user(id) ON DELETE SET NULL');
      console.log('   ✓ merchant_id 外键已添加');
    } catch (e) {
      if (e.code === 'ER_FOREIGN_KEY_EXISTS' || e.code === 'ER_DUP_CONSTRAINT') {
        console.log('   ✓ merchant_id 外键已存在');
      } else {
        console.log('   ! merchant_id 外键添加失败:', e.message);
      }
    }

    // 3. 添加索引以提高查询性能
    console.log('\n3. 添加索引...');
    try {
      await conn.query('CREATE INDEX idx_orders_shop_id ON orders(shop_id)');
      console.log('   ✓ shop_id 索引已添加');
    } catch (e) {
      if (e.code === 'ER_DUP_KEYNAME') {
        console.log('   ✓ shop_id 索引已存在');
      } else {
        console.log('   ! shop_id 索引添加失败:', e.message);
      }
    }

    try {
      await conn.query('CREATE INDEX idx_orders_merchant_id ON orders(merchant_id)');
      console.log('   ✓ merchant_id 索引已添加');
    } catch (e) {
      if (e.code === 'ER_DUP_KEYNAME') {
        console.log('   ✓ merchant_id 索引已存在');
      } else {
        console.log('   ! merchant_id 索引添加失败:', e.message);
      }
    }

    try {
      await conn.query('CREATE INDEX idx_orders_status ON orders(status)');
      console.log('   ✓ status 索引已添加');
    } catch (e) {
      if (e.code === 'ER_DUP_KEYNAME') {
        console.log('   ✓ status 索引已存在');
      } else {
        console.log('   ! status 索引添加失败:', e.message);
      }
    }

    // 4. 确认最终结构
    console.log('\n4. 确认 orders 表结构...');
    const [finalColumns] = await conn.query('SHOW COLUMNS FROM orders');
    console.log('   orders 表字段：');
    finalColumns.forEach(col => {
      console.log(`     ${col.Field} - ${col.Type}`);
    });

    console.log('\n=== 数据库结构升级完成！ ===');
    console.log('\n说明：');
    console.log('- orders表现在包含 shop_id 和 merchant_id 字段');
    console.log('- 商家可以直接查询自己的订单（WHERE merchant_id = ?）');
    console.log('- 管理员可以查询所有订单');
    console.log('- 用户可以查询自己的订单（WHERE user_id = ?）');
    console.log('- 已添加索引提高查询性能');

  } catch (error) {
    console.error('升级失败:', error);
  } finally {
    await conn.end();
  }
}

upgradeDatabase().catch(console.error);
