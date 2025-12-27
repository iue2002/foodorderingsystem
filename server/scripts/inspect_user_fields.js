const { sequelize } = require('../models');

(async () => {
  try {
    const [results] = await sequelize.query('DESCRIBE user');
    console.log('User table fields:');
    results.forEach(r => {
      console.log(`${r.Field}: ${r.Type}`);
    });
    await sequelize.close();
  } catch (e) {
    console.error(e);
  }
})();
