const mysql = require('mysql2/promise');

const dbConfig = {
  host: '127.0.0.1',
  user: 'root',
  password: '8520',
  database: 'food_ordering'
};

// bcrypt加密函数
const bcrypt = require('bcrypt');

async function hashPassword(password) {
  const salt = await bcrypt.genSalt(10);
  return await bcrypt.hash(password, salt);
}

async function resetDatabase() {
  const conn = await mysql.createConnection(dbConfig);

  try {
    console.log('=== 开始重置数据库 ===\n');

    // 1. 清空所有相关表（按依赖顺序）
    console.log('1. 清空现有数据...');
    // 先禁用外键检查
    await conn.query('SET FOREIGN_KEY_CHECKS = 0');
    await conn.query('DELETE FROM order_detail');
    await conn.query('DELETE FROM review');
    await conn.query('DELETE FROM orders');
    await conn.query('DELETE FROM address');
    await conn.query('DELETE FROM dish');
    await conn.query('DELETE FROM shop');
    await conn.query('DELETE FROM category');
    await conn.query('DELETE FROM user');
    // 重新启用外键检查
    await conn.query('SET FOREIGN_KEY_CHECKS = 1');
    console.log('   ✓ 所有数据已清空\n');

    // 2. 创建用户（密码统一为123）
    console.log('2. 创建用户...');
    const password123 = await hashPassword('123');

    // 消费者3个：xf1, xf2, xf3
    await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['xf1', password123, '13800001001', 'customer', 'active']
    );
    await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['xf2', password123, '13800001002', 'customer', 'active']
    );
    await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['xf3', password123, '13800001003', 'customer', 'active']
    );
    console.log('   ✓ 消费者: xf1, xf2, xf3 (密码:123)');

    // 商家3个：sj1, sj2, sj3
    const [merchant1] = await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['sj1', password123, '13800002001', 'merchant', 'active']
    );
    const [merchant2] = await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['sj2', password123, '13800002002', 'merchant', 'active']
    );
    const [merchant3] = await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['sj3', password123, '13800002003', 'merchant', 'active']
    );
    console.log('   ✓ 商家: sj1, sj2, sj3 (密码:123)');

    // 管理员2个：ad1, ad2
    await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['ad1', password123, '13800003001', 'admin', 'active']
    );
    await conn.query(
      'INSERT INTO user (username, password, phone, role, status) VALUES (?, ?, ?, ?, ?)',
      ['ad2', password123, '13800003002', 'admin', 'active']
    );
    console.log('   ✓ 管理员: ad1, ad2 (密码:123)\n');

    // 3. 创建分类
    console.log('3. 创建分类...');
    const categories = [
      { name: '热销', sort_order: 1 },
      { name: '主食', sort_order: 2 },
      { name: '小食', sort_order: 3 },
      { name: '饮品', sort_order: 4 },
      { name: '甜品', sort_order: 5 }
    ];
    for (const cat of categories) {
      await conn.query(
        'INSERT INTO category (name, sort_order) VALUES (?, ?)',
        [cat.name, cat.sort_order]
      );
    }
    console.log('   ✓ 分类已创建: 热销, 主食, 小食, 饮品, 甜品\n');

    // 获取分类ID
    const [categoryList] = await conn.query('SELECT id, name FROM category ORDER BY sort_order');
    const categoryMap = {};
    categoryList.forEach(c => {
      categoryMap[c.name] = c.id;
    });

    // 4. 创建店铺和菜品
    console.log('4. 创建店铺和菜品...');

    // 商家sj1的店铺 - 汉堡店
    await conn.query(
      'INSERT INTO shop (name, description, merchant_id, status) VALUES (?, ?, ?, ?)',
      ['美味汉堡店', '专业汉堡制作，口味独特', merchant1.insertId, 'active']
    );
    const [shop1] = await conn.query('SELECT id FROM shop WHERE merchant_id = ?', [merchant1.insertId]);
    const shop1Id = shop1[0].id;
    const dishes1 = [
      { name: '经典牛肉汉堡', price: 25.00, category: '主食', status: 1, stock: 50 },
      { name: '香辣鸡腿堡', price: 22.00, category: '主食', status: 1, stock: 45 },
      { name: '巨无霸汉堡', price: 35.00, category: '主食', status: 1, stock: 30 },
      { name: '奥尔良烤翅', price: 15.00, category: '小食', status: 1, stock: 60 },
      { name: '薯条', price: 10.00, category: '小食', status: 1, stock: 80 },
      { name: '可乐', price: 6.00, category: '饮品', status: 1, stock: 100 },
      { name: '雪碧', price: 6.00, category: '饮品', status: 1, stock: 100 }
    ];
    for (const dish of dishes1) {
      const categoryId = categoryMap[dish.category];
      await conn.query(
        'INSERT INTO dish (name, price, category_id, status, stock, merchant_id, shop_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [dish.name, dish.price, categoryId, dish.status, dish.stock, merchant1.insertId, shop1Id]
      );
    }
    console.log('   ✓ 商家sj1 - 美味汉堡店 (7个菜品)');

    // 商家sj2的店铺 - 面馆
    await conn.query(
      'INSERT INTO shop (name, description, merchant_id, status) VALUES (?, ?, ?, ?)',
      ['正宗面馆', '传统手工面条，劲道美味', merchant2.insertId, 'active']
    );
    const [shop2] = await conn.query('SELECT id FROM shop WHERE merchant_id = ?', [merchant2.insertId]);
    const shop2Id = shop2[0].id;
    const dishes2 = [
      { name: '牛肉面', price: 20.00, category: '主食', status: 1, stock: 50 },
      { name: '羊肉面', price: 22.00, category: '主食', status: 1, stock: 40 },
      { name: '炸酱面', price: 15.00, category: '主食', status: 1, stock: 60 },
      { name: '酸辣粉', price: 12.00, category: '主食', status: 1, stock: 70 },
      { name: '豆浆', price: 3.00, category: '饮品', status: 1, stock: 100 },
      { name: '油条', price: 2.00, category: '小食', status: 1, stock: 100 },
      { name: '茶叶蛋', price: 2.00, category: '小食', status: 1, stock: 100 },
      { name: '包子', price: 3.00, category: '小食', status: 1, stock: 80 }
    ];
    for (const dish of dishes2) {
      const categoryId = categoryMap[dish.category];
      await conn.query(
        'INSERT INTO dish (name, price, category_id, status, stock, merchant_id, shop_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [dish.name, dish.price, categoryId, dish.status, dish.stock, merchant2.insertId, shop2Id]
      );
    }
    console.log('   ✓ 商家sj2 - 正宗面馆 (8个菜品)');

    // 商家sj3的店铺 - 烧烤店
    await conn.query(
      'INSERT INTO shop (name, description, merchant_id, status) VALUES (?, ?, ?, ?)',
      ['特色烧烤店', '新鲜食材，现烤现吃', merchant3.insertId, 'active']
    );
    const [shop3] = await conn.query('SELECT id FROM shop WHERE merchant_id = ?', [merchant3.insertId]);
    const shop3Id = shop3[0].id;
    const dishes3 = [
      { name: '羊肉串', price: 5.00, category: '热销', status: 1, stock: 200 },
      { name: '牛肉串', price: 5.00, category: '热销', status: 1, stock: 200 },
      { name: '鸡翅', price: 8.00, category: '热销', status: 1, stock: 80 },
      { name: '烤茄子', price: 6.00, category: '热销', status: 1, stock: 60 },
      { name: '烤韭菜', price: 5.00, category: '热销', status: 1, stock: 70 },
      { name: '烤馒头', price: 2.00, category: '小食', status: 1, stock: 100 },
      { name: '烤玉米', price: 5.00, category: '热销', status: 1, stock: 50 },
      { name: '啤酒', price: 10.00, category: '饮品', status: 1, stock: 120 },
      { name: '毛豆', price: 8.00, category: '小食', status: 1, stock: 60 },
      { name: '花生米', price: 8.00, category: '小食', status: 1, stock: 60 }
    ];
    for (const dish of dishes3) {
      const categoryId = categoryMap[dish.category];
      await conn.query(
        'INSERT INTO dish (name, price, category_id, status, stock, merchant_id, shop_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [dish.name, dish.price, categoryId, dish.status, dish.stock, merchant3.insertId, shop3Id]
      );
    }
    console.log('   ✓ 商家sj3 - 特色烧烤店 (10个菜品)\n');

    // 5. 查看最终结果
    console.log('=== 重置完成！数据概览 ===');
    const [finalUsers] = await conn.query('SELECT role, COUNT(*) as count FROM user GROUP BY role');
    console.log('\n用户统计:');
    finalUsers.forEach(u => console.log(`  ${u.role}: ${u.count}个`));

    const [finalShops] = await conn.query('SELECT COUNT(*) as count FROM shop');
    console.log(`\n店铺数量: ${finalShops[0].count}个`);

    const [finalDishes] = await conn.query('SELECT COUNT(*) as count FROM dish');
    console.log(`菜品数量: ${finalDishes[0].count}个`);

    const [finalCategories] = await conn.query('SELECT COUNT(*) as count FROM category');
    console.log(`分类数量: ${finalCategories[0].count}个`);

    console.log('\n=== 登录账号信息 ===');
    console.log('消费者: xf1, xf2, xf3 (密码:123)');
    console.log('商家: sj1, sj2, sj3 (密码:123)');
    console.log('管理员: ad1, ad2 (密码:123)');

  } finally {
    await conn.end();
  }
}

resetDatabase().catch(console.error);
