const { sequelize, User } = require('../models');
(async ()=>{
  try{
    await sequelize.authenticate();
    console.log('DB connected');
    const users = await User.findAll({ attributes: ['id','username','role','phone','create_time'], order: [['id','ASC']] });
    console.log('users:');
    users.forEach(u => console.log(JSON.stringify(u.get(), null, 2)));
    process.exit(0);
  }catch(e){
    console.error('list_users error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
