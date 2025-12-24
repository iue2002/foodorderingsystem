require('dotenv').config();
const { sequelize } = require('../models');

async function run(){
  try{
    await sequelize.authenticate();
    console.log('DB connected');
    const sql = "ALTER TABLE `dish` ADD COLUMN `shop_id` INT NULL AFTER `merchant_id`;";
    await sequelize.query(sql);
    console.log('altered dish table: added shop_id');
  }catch(e){
    console.error('error altering dish table:', e && e.stack ? e.stack : e);
  }
}

run();
