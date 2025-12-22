(async ()=>{
  try{
    const bcrypt = require('bcrypt');
    const { User } = require('../models');
    const hash = await bcrypt.hash('testpass2',10);
    const user = await User.create({ username:'testuser2', password:hash, phone:'123' });
    console.log('created', user.id);
  }catch(e){
    console.error('create err', e);
  }
})();
