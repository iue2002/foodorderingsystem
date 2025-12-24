const bcrypt = require('bcrypt');
const { User, sequelize } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    console.log('DB connected');
    const user = await User.findOne({ where: { username: 'admin' } });
    if (!user) {
      console.log('admin user not found, creating new one');
      const hash = await bcrypt.hash('123456', 10);
      const newUser = await User.create({ username: 'admin', password: hash, role: 'admin', phone: '13800000000' });
      console.log('created user', newUser.id);
      process.exit(0);
    }
    const hash = await bcrypt.hash('123456', 10);
    user.password = hash;
    user.role = 'admin';
    await user.save();
    console.log('updated admin password');
    process.exit(0);
  } catch (err) {
    console.error(err);
    process.exit(1);
  }
}

run();
