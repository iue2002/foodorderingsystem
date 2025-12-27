const { sequelize, User } = require('../models');

(async () => {
  try {
    const user = await User.findOne({ where: { role: 'merchant' } });
    if (user) {
      console.log('用户 ID:', user.id);
      console.log('用户名:', user.username);
      console.log('头像值:', user.avatar);
      console.log('头像类型:', typeof user.avatar);
      console.log('头像长度:', user.avatar?.length);
      console.log('是否以 /uploads/ 开头:', user.avatar?.startsWith('/uploads/'));
    }
    await sequelize.close();
  } catch (e) {
    console.error('Error:', e);
    await sequelize.close();
  }
})();
