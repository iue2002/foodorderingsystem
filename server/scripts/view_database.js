const mysql = require('mysql2/promise');

const dbConfig = {
  host: '127.0.0.1',
  user: 'root',
  password: '8520',
  database: 'food_ordering'
};

async function viewDatabase() {
  const conn = await mysql.createConnection(dbConfig);

  try {
    // 查询所有用户
    const [users] = await conn.query('SELECT id, username, phone, role, status FROM user ORDER BY id');
    console.log('=== 用户列表 (共', users.length, '条) ===');
    users.forEach(u => {
      console.log(`  ID:${u.id} 用户名:${u.username} 手机:${u.phone || '无'} 角色:${u.role} 状态:${u.status}`);
    });

    // 按角色统计
    console.log('\n=== 按角色统计 ===');
    const roleCounts = users.reduce((acc, u) => {
      acc[u.role] = (acc[u.role] || 0) + 1;
      return acc;
    }, {});
    for (const [role, count] of Object.entries(roleCounts)) {
      console.log(`  ${role}: ${count}`);
    }

    // 查询店铺
    const [shops] = await conn.query('SELECT id, name, merchant_id, status FROM shop ORDER BY id');
    console.log('\n=== 店铺列表 (共', shops.length, '条) ===');
    shops.forEach(s => {
      console.log(`  ID:${s.id} 名称:${s.name} 商家ID:${s.merchant_id} 状态:${s.status}`);
    });

    // 查询菜品（按店铺分组）
    const [dishes] = await conn.query('SELECT id, name, price, status FROM dish ORDER BY id');
    console.log('\n=== 菜品列表 (共', dishes.length, '条) ===');
    dishes.forEach(d => {
      console.log(`  ID:${d.id} 名称:${d.name} 价格:${d.price} 状态:${d.status}`);
    });

    // 查询分类
    const [categories] = await conn.query('SELECT id, name, sort_order FROM category ORDER BY sort_order');
    console.log('\n=== 分类列表 (共', categories.length, '条) ===');
    categories.forEach(c => {
      console.log(`  ID:${c.id} 名称:${c.name} 排序:${c.sort_order}`);
    });

  } finally {
    await conn.end();
  }
}

viewDatabase().catch(console.error);
