(async ()=>{
  try{
    const fetch = global.fetch || (await import('node-fetch')).then(m=>m.default);
    const bcrypt = require('bcrypt');
    const { User, Dish, Order, OrderDetail } = require('../models');

    // ensure there is a buyer
    let user = await User.findOne({ where:{ username:'testbuyer' } });
    if(!user){
      const hash = await bcrypt.hash('testpass', 10);
      user = await User.create({ username:'testbuyer', password:hash, role:'customer' });
      console.log('created buyer id', user.id);
    }else{
      console.log('buyer exists id', user.id);
    }

    // ensure at least one dish exists
    let dishes = await Dish.findAll();
    if(dishes.length === 0){
      await Dish.create({ name:'测试菜1', price:10.00, description:'测试', image:null });
      await Dish.create({ name:'测试菜2', price:15.50, description:'测试2', image:null });
      dishes = await Dish.findAll();
      console.log('created sample dishes');
    }

    // login
    let res = await fetch('http://localhost:3000/api/auth/login', { method:'POST', headers:{ 'Content-Type':'application/json' }, body: JSON.stringify({ username:'testbuyer', password:'testpass' }) });
    const j = await res.json();
    if(!j.ok){ console.error('login failed', j); return; }
    const token = j.token;
    console.log('got token');

    // create order
    const items = [ { dishId: dishes[0].id, quantity: 2 } ];
    res = await fetch('http://localhost:3000/api/orders', { method:'POST', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ items }) });
    console.log('create order status', res.status, await res.text());

    // list user orders
    res = await fetch('http://localhost:3000/api/orders/user/'+user.id, { headers:{ 'Authorization':'Bearer '+token } });
    console.log('user orders', await res.json());

    console.log('testOrders done');
  }catch(e){
    console.error('testOrders error', e);
  }
})();
