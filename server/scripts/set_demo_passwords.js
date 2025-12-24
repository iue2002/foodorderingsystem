const bcrypt = require('bcrypt');
const { sequelize, User } = require('../models');

async function run(){
  try{
    await sequelize.authenticate();
    const pwd = process.argv[2] || '123456';
    const usernames = process.argv.slice(3);
    const hash = await bcrypt.hash(pwd, 10);
    if(usernames.length === 0){
      console.log('No usernames provided, will set for ALL users');
      const users = await User.findAll();
      for(const u of users){
        u.password = hash;
        await u.save();
        console.log('updated', u.username);
      }
    }else{
      for(const name of usernames){
        const u = await User.findOne({ where: { username: name } });
        if(!u){
          console.log('user not found:', name);
          continue;
        }
        u.password = hash;
        await u.save();
        console.log('updated', u.username);
      }
    }
    process.exit(0);
  }catch(e){
    console.error('set_demo_passwords error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
}

run();
