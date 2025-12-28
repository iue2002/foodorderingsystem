const mysql = require('mysql2/promise');

async function upgradeDatabase() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: '8520',
    database: 'food_ordering',
  });

  try {
    console.log('开始更新订单状态字段...\n');

    // 先获取现有订单
    const [orders] = await connection.query('SELECT id, status FROM orders');
    console.log(`找到 ${orders.length} 条订单`);

    // 1. 将现有状态映射到新状态（使用临时列）
    // 先添加临时列
    try {
      await connection.query("ALTER TABLE orders ADD COLUMN new_status ENUM('pending','delivering','delivered','completed','cancelled') DEFAULT 'pending'");
    } catch (e) {
      console.log('  new_status 列已存在');
    }

    // 将现有状态映射到新状态
    const statusMap = {
      'pending': 'pending',
      'paid': 'delivering',  // 已支付 -> 待配送
      'finished': 'completed',  // 已完成 -> 配送完成
      'cancelled': 'cancelled'
    };

    for (const order of orders) {
      const oldStatus = order.status;
      const newStatus = statusMap[oldStatus] || oldStatus;
      await connection.query(
        'UPDATE orders SET new_status = ? WHERE id = ?',
        [newStatus, order.id]
      );
    }

    console.log('✓ 订单状态已映射到新列');

    // 2. 删除旧状态列，重命名新列
    await connection.query("ALTER TABLE orders DROP COLUMN status");
    await connection.query("ALTER TABLE orders CHANGE COLUMN new_status status ENUM('pending','delivering','delivered','completed','cancelled') DEFAULT 'pending'");

    console.log('✓ 状态列已更新');
    console.log('\n订单状态映射：');
    console.log('  pending (待支付) -> pending (待支付)');
    console.log('  paid (已支付) -> delivering (待配送)');
    console.log('  finished (已完成) -> completed (配送完成)');
    console.log('  cancelled (已取消) -> cancelled (已取消)');
    console.log('\n订单状态字段升级完成！');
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
