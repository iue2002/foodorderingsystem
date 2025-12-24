const seq = require('../config/database');
const { QueryTypes } = require('sequelize');
(async ()=>{
  try{
    const rows = await seq.query('SELECT id, name, merchant_id, status, CHAR_LENGTH(image) as image_len, create_time FROM shop ORDER BY id DESC', { type: QueryTypes.SELECT });
    console.log('shops:');
    rows.forEach(r => console.log(r));
    process.exit(0);
  }catch(e){
    console.error('error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
