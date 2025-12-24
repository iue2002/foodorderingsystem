require('dotenv').config();
const { sequelize, Dish } = require('../models');

async function run(){
  try{
    await sequelize.authenticate();
    console.log('DB connected');
    const rows = await Dish.findAll({ where: { merchant_id: 16 } });
    console.log('rows count', rows.length);
    console.log(rows.map(r => r.toJSON()));
  }catch(e){
    console.error('ERROR querying dishes:');
    console.error('name=', e.name);
    console.error('message=', e.message);
    console.error('stack=', e.stack);
    try{ console.error('original=', e.original); }catch(_){}
    try{ console.error('sql=', e.sql); }catch(_){}
  }
}

run();
