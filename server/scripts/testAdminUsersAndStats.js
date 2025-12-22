(async ()=>{
  try{
    const fetch = global.fetch || (await import('node-fetch')).then(m=>m.default);
    const bcrypt = require('bcrypt');
    const { User, Dish } = require('../models');

    // ensure admin
    let admin = await User.findOne({ where:{ username:'admin' } });
    if(!admin){ const hash = await bcrypt.hash('adminpass',10); admin = await User.create({ username:'admin', password:hash, role:'admin' }); }

    // login
    let res = await fetch('http://localhost:3000/api/auth/login', { method:'POST', headers:{ 'Content-Type':'application/json' }, body: JSON.stringify({ username:'admin', password:'adminpass' }) });
    let j = await res.json(); if(!j.ok){ console.error('login failed', j); return; }
    const token = j.token;

    // ensure a dish exists
    let dish = await Dish.findOne();
    if(!dish) dish = await Dish.create({ name:'上下架菜', price:9.9 });

    // toggle dish status
    res = await fetch('http://localhost:3000/api/admin/dishes/'+dish.id+'/status', { method:'PUT', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ status: 0 }) });
    console.log('set dish status 0', res.status, await res.text());
    res = await fetch('http://localhost:3000/api/admin/dishes/'+dish.id+'/status', { method:'PUT', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ status: 1 }) });
    console.log('set dish status 1', res.status, await res.text());

    // list users
    res = await fetch('http://localhost:3000/api/admin/users', { headers:{ 'Authorization':'Bearer '+token } });
    console.log('users', await res.json());

    // change role of a test user
    let u = await User.findOne({ where:{ username:'testbuyer' } });
    if(!u){ const hash = await bcrypt.hash('testpass',10); u = await User.create({ username:'testbuyer', password:hash, role:'customer' }); }
    res = await fetch('http://localhost:3000/api/admin/users/'+u.id+'/role', { method:'PUT', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ role: 'admin' }) });
    console.log('change role', res.status, await res.text());

    // revenue stats
    res = await fetch('http://localhost:3000/api/admin/stats/revenue?from=2000-01-01&to=2099-12-31', { headers:{ 'Authorization':'Bearer '+token } });
    console.log('revenue', await res.json());

    console.log('testAdminUsersAndStats done');
  }catch(e){ console.error('testAdminUsersAndStats error', e); }
})();
