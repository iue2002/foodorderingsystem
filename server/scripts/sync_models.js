const { sequelize } = require('../models');

(async ()=>{
  try {
    console.log('Connecting and syncing models...');
    await sequelize.authenticate();
    await sequelize.sync({ alter: true });
    console.log('Sync completed');
    process.exit(0);
  } catch (err) {
    console.error('Sync error', err);
    process.exit(1);
  }
})();
