const { sequelize, User } = require('../models');

(async () => {
  try {
    const user = await User.findOne({ where: { role: 'merchant' } });
    if (user) {
      console.log('用户 ID:', user.id);
      console.log('用户名:', user.username);
      if (user.avatar) {
        console.log('头像已保存');
        console.log('头像数据长度:', user.avatar.length);
        console.log('头像数据类型:', typeof user.avatar);
        console.log('头像前50字符:', user.avatar.substring(0, 50) + '...');
      } else {
        console.log('头像为空');
      }
    }
    await sequelize.close();
  } catch (e) {
    console.error('Error:', e);
    await sequelize.close();
  }
})();
