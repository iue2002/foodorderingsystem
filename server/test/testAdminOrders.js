(async ()=>{
  try{
    const fetch = global.fetch || (await import('node-fetch')).then(m=>m.default);
    const bcrypt = require('bcrypt');
    const { User, Dish, Order, OrderDetail } = require('../models');

    // ensure admin exists
    let admin = await User.findOne({ where:{ username:'admin' } });
    if(!admin){
      const hash = await bcrypt.hash('adminpass', 10);
      admin = await User.create({ username:'admin', password:hash, role:'admin' });
      console.log('created admin id', admin.id);
    }

    // login
    let res = await fetch('http://localhost:3000/api/auth/login', { method:'POST', headers:{ 'Content-Type':'application/json' }, body: JSON.stringify({ username:'admin', password:'adminpass' }) });
    let j = await res.json();
    if(!j.ok){ console.error('login failed', j); return; }
    const token = j.token;
    console.log('got token');

    // create a paid order for stats
    // create buyer
    let buyer = await User.findOne({ where:{ username:'statbuyer' } });
    if(!buyer){
      const hash = await bcrypt.hash('buyerpwd', 10);
      buyer = await User.create({ username:'statbuyer', password:hash, role:'customer' });
    }
    // ensure dish
    let dish = await Dish.findOne();
    if(!dish) dish = await Dish.create({ name:'样例菜', price:12.50 });

    // create order and detail directly
    const order = await Order.create({ user_id: buyer.id, total_price: 25.00, status: 'paid' });
    await OrderDetail.create({ order_id: order.id, dish_id: dish.id, quantity: 2, price: dish.price });
    console.log('created paid order id', order.id);

    // admin set another order status
    // create pending order
    const order2 = await Order.create({ user_id: buyer.id, total_price: 10.00, status: 'pending' });
    await OrderDetail.create({ order_id: order2.id, dish_id: dish.id, quantity: 1, price: dish.price });
    console.log('created pending order id', order2.id);

    // change status via API
    res = await fetch('http://localhost:3000/api/admin/orders/'+order2.id+'/status', { method:'PUT', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+token }, body: JSON.stringify({ status:'paid' }) });
    console.log('change status', res.status, await res.text());

    // get stats
    res = await fetch('http://localhost:3000/api/admin/stats/sales?top=5', { headers:{ 'Authorization':'Bearer '+token } });
    console.log('stats', await res.json());

    console.log('testAdminOrders done');
  }catch(e){ console.error('testAdminOrders error', e); }
})();
