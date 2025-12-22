(async ()=>{
  try{
    const bcrypt = require('bcrypt');
    const fetch = global.fetch || (await import('node-fetch')).then(m=>m.default);
    const { User } = require('../models');

    // ensure admin exists
    let admin = await User.findOne({ where:{ username:'admin' } });
    if(!admin){
      const hash = await bcrypt.hash('adminpass', 10);
      admin = await User.create({ username:'admin', password:hash, role:'admin' });
      console.log('created admin id', admin.id);
    }else{
      console.log('admin exists id', admin.id);
    }

    // login to get token
    let res = await fetch('http://localhost:3000/api/auth/login', {
      method: 'POST', headers: { 'Content-Type':'application/json' }, body: JSON.stringify({ username:'admin', password:'adminpass' })
    });
    let j = await res.json();
    if(!j.ok){ console.error('login failed', j); return; }
    const token = j.token;
    console.log('got token');

    // create dishes
    const dishes = [
      { name:'红烧肉', price:28.00, description:'经典红烧', image:null },
      { name:'宫保鸡丁', price:22.50, description:'微辣', image:null }
    ];
    for(const d of dishes){
      res = await fetch('http://localhost:3000/api/dishes', { method:'POST', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify(d) });
      const text = await res.text();
      console.log('create status', res.status, text);
    }

    // list dishes
    res = await fetch('http://localhost:3000/api/dishes');
    j = await res.json();
    console.log('list total', j.total);
    if(j.total>0){
      const id = j.data[0].id;
      // update
      res = await fetch('http://localhost:3000/api/dishes/'+id, { method:'PUT', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ price: 30.00 }) });
      console.log('update status', res.status, await res.text());
      // delete
      res = await fetch('http://localhost:3000/api/dishes/'+id, { method:'DELETE', headers:{ 'Authorization':'Bearer '+token } });
      console.log('delete status', res.status, await res.text());
    }

    console.log('adminTest done');
  }catch(e){
    console.error('adminTest error', e);
  }
})();
