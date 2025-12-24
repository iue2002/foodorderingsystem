const seq = require('../config/database');
const { QueryTypes } = require('sequelize');

(async ()=>{
  try{
    const tbl = 'dish';
    const idxName = 'ft_name_description';
    const exists = await seq.query(
      `SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=:tbl AND INDEX_NAME=:idx`,
      { replacements: { tbl, idx: idxName }, type: QueryTypes.SELECT }
    );
    if (exists && exists.length > 0) {
      console.log('Fulltext index already exists:', idxName);
      process.exit(0);
    }
    console.log('Creating fulltext index', idxName);
    await seq.query(`ALTER TABLE \`${tbl}\` ADD FULLTEXT \`${idxName}\` (\`name\`,\`description\`)`);
    console.log('Created fulltext index');
    process.exit(0);
  }catch(e){
    console.error('Failed to ensure fulltext:', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
