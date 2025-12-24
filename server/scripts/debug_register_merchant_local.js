require('dotenv').config();
const bcrypt = require('bcrypt');
const { sequelize, User, Shop } = require('../models');

async function run() {
  try {
    await sequelize.authenticate();
    console.log('DB connected');

    const username = 'dbg_merchant_' + Date.now();
    const password = 'Test1234';

    const hash = await bcrypt.hash(password, 10);
    const userData = { username, password: hash, phone: '13900000003', role: 'merchant', status: 'pending' };

    const user = await User.create(userData);
    console.log('user created', user.toJSON());

    // try to create shop
    const shop = await Shop.create({ name: 'Debug Shop', description: 'created by debug script', image: null, merchant_id: user.id, status: 'pending' });
    console.log('shop created', shop.toJSON());

    process.exit(0);
  } catch (err) {
    console.error('ERROR during debug register:');
    console.error('err.name =', err && err.name);
    console.error('err.message =', err && err.message);
    console.error('err.stack =', err && err.stack);
    try {
      console.error('err.original =', err.original);
      console.error('err.sql =', err.sql);
    } catch (e) {}
    console.error('full err props:', JSON.stringify(Object.getOwnPropertyNames(err).reduce((acc, k) => { acc[k]=err[k]; return acc; }, {}), null, 2));
    process.exit(2);
  }
}

run();
