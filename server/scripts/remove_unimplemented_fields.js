const mysql = require('mysql2/promise');

async function upgradeDatabase() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: '8520',
    database: 'food_ordering',
  });

  try {
    console.log('开始移除未实现的功能字段...\n');

    // 1. 移除 orders 表的未实现字段
    const orderColumns = await connection.query(
      "SHOW COLUMNS FROM orders WHERE Field IN ('coupon_id', 'discount_amount', 'cancel_reason')"
    );
    const orderColumnsToRemove = orderColumns[0].map(c => c.Field);

    // 先删除外键约束
    if (orderColumnsToRemove.includes('coupon_id')) {
      try {
        await connection.query('ALTER TABLE orders DROP FOREIGN KEY orders_ibfk_4');
        console.log('✓ orders 表: 移除 coupon_id 外键约束');
      } catch (e) {
        // 外键可能不存在或名称不同，忽略
      }
    }

    if (orderColumnsToRemove.includes('coupon_id')) {
      await connection.query('ALTER TABLE orders DROP COLUMN coupon_id');
      console.log('✓ orders 表: 移除 coupon_id');
    } else {
      console.log('  orders 表: coupon_id 不存在');
    }

    if (orderColumnsToRemove.includes('discount_amount')) {
      await connection.query('ALTER TABLE orders DROP COLUMN discount_amount');
      console.log('✓ orders 表: 移除 discount_amount');
    } else {
      console.log('  orders 表: discount_amount 不存在');
    }

    if (orderColumnsToRemove.includes('cancel_reason')) {
      await connection.query('ALTER TABLE orders DROP COLUMN cancel_reason');
      console.log('✓ orders 表: 移除 cancel_reason');
    } else {
      console.log('  orders 表: cancel_reason 不存在');
    }

    // 2. 移除 order_detail 表的未实现字段
    const detailColumns = await connection.query(
      "SHOW COLUMNS FROM order_detail WHERE Field IN ('taste', 'remark')"
    );
    const detailColumnsToRemove = detailColumns[0].map(c => c.Field);

    if (detailColumnsToRemove.includes('taste')) {
      await connection.query('ALTER TABLE order_detail DROP COLUMN taste');
      console.log('✓ order_detail 表: 移除 taste');
    } else {
      console.log('  order_detail 表: taste 不存在');
    }

    if (detailColumnsToRemove.includes('remark')) {
      await connection.query('ALTER TABLE order_detail DROP COLUMN remark');
      console.log('✓ order_detail 表: 移除 remark');
    } else {
      console.log('  order_detail 表: remark 不存在');
    }

    console.log('\n所有未实现的字段已移除！');
  } catch (err) {
    console.error('升级失败:', err.message);
    throw err;
  } finally {
    await connection.end();
  }
}

upgradeDatabase()
  .then(() => {
    console.log('\n数据库升级完成');
    process.exit(0);
  })
  .catch(err => {
    console.error('\n数据库升级失败:', err.message);
    process.exit(1);
  });
