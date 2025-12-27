const { sequelize, User } = require('../models');

(async () => {
  try {
    // 查找merchant用户
    const user = await User.findOne({ where: { role: 'merchant' } });
    if (!user) {
      console.log('No merchant user found');
      await sequelize.close();
      return;
    }
    console.log('Merchant user found:');
    console.log('ID:', user.id);
    console.log('Username:', user.username);
    console.log('Phone:', user.phone);
    console.log('Email:', user.email);
    console.log('Avatar:', user.avatar);

    // 测试更新
    console.log('\nTesting update...');
    user.email = 'test@example.com';
    user.avatar = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    await user.save();
    console.log('Update successful');

    // 验证更新
    const updated = await User.findByPk(user.id);
    console.log('Updated email:', updated.email);
    console.log('Updated avatar length:', updated.avatar?.length);

    await sequelize.close();
  } catch (e) {
    console.error('Error:', e.message);
    await sequelize.close();
  }
})();
