const { sequelize, OrderShop, Order, User } = require('../models');
(async ()=>{
  try{
    await sequelize.authenticate();
    console.log('DB connected');
    const rows = await OrderShop.findAll({ include:[{model: Order},{model: User, as:'merchant'}], limit:5 });
    console.log('rows', JSON.stringify(rows, null, 2));
    process.exit(0);
  }catch(e){
    console.error('db_check error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
