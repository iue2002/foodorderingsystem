const { sequelize, User } = require('../models');

(async () => {
  try {
    const users = await User.findAll({
      attributes: ['id', 'username', 'role', 'status'],
      order: [['id', 'ASC']],
    });

    console.log('\n=== 所有用户列表 ===');
    console.log('ID\t用户名\t\t角色\t\t状态');
    console.log('---'.repeat(50));
    users.forEach(user => {
      const username = user.username.padEnd(12, ' ');
      const role = user.role.padEnd(10, ' ');
      console.log(`${user.id}\t${username}\t${role}\t${user.status}`);
    });
    console.log(`\n总计: ${users.length} 个用户`);

    await sequelize.close();
  } catch (e) {
    console.error('Error:', e);
    await sequelize.close();
  }
})();
