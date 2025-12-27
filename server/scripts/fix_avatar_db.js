const { sequelize, User } = require('../models');

(async () => {
  try {
    const user = await User.findOne({ where: { role: 'merchant' } });
    if (user) {
      console.log('当前头像:', user.avatar ? user.avatar.substring(0, 50) + '...' : 'null');

      // 更新为文件路径
      user.avatar = '/uploads/avatars/1766816399270-570237527.png';
      await user.save();
      console.log('已更新头像为:', user.avatar);
    }
    await sequelize.close();
  } catch (e) {
    console.error('Error:', e);
    await sequelize.close();
  }
})();
