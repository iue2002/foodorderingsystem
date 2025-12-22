(async ()=>{
  try{
    const { sequelize, User } = require('../models');
    await sequelize.authenticate();
    console.log('sequelize authenticate ok');
    const u = await User.findOne({ where: { username: 'testuser2' } });
    console.log('findOne result', u);
  }catch(e){
    console.error('err', e);
  }
})();
