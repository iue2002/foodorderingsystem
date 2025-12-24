const { User, sequelize } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    const username = process.argv[2];
    const role = process.argv[3];
    if(!username || !role) {
      console.error('Usage: node set_user_role.js <username> <role>');
      process.exit(1);
    }
    const user = await User.findOne({ where: { username } });
    if(!user) { console.error('user not found'); process.exit(2); }
    user.role = role;
    await user.save();
    console.log('updated', user.username, '->', user.role);
    process.exit(0);
  } catch (e) {
    console.error(e);
    process.exit(1);
  }
}

run();
