import fetch from 'node-fetch';

const BASE = 'http://localhost:3000';

async function login(username, password){
  const res = await fetch(`${BASE}/api/auth/login`, {method:'POST', headers:{'content-type':'application/json'}, body: JSON.stringify({username,password})});
  return res.json();
}

async function createDish(token){
  const res = await fetch(`${BASE}/api/merchant/dishes`, {method:'POST', headers:{'content-type':'application/json','authorization':`Bearer ${token}`}, body: JSON.stringify({name:'宫保鸡丁', price:'38.00', image:'', description:'经典川菜', stock:10, status:1})});
  return res.json();
}

async function listDishes(){
  const res = await fetch(`${BASE}/api/dishes`);
  return res.json();
}

async function placeOrder(token, items){
  const res = await fetch(`${BASE}/api/orders`, {method:'POST', headers:{'content-type':'application/json','authorization':`Bearer ${token}`}, body: JSON.stringify({items})});
  return res.json();
}

async function merchantOrders(token){
  const res = await fetch(`${BASE}/api/merchant/orders`, {headers:{'authorization':`Bearer ${token}`}});
  return res.json();
}

async function merchantUpdateStatus(token, orderId, status){
  const res = await fetch(`${BASE}/api/merchant/orders/${orderId}/status`, {method:'PUT', headers:{'content-type':'application/json','authorization':`Bearer ${token}`}, body: JSON.stringify({status})});
  return res.json();
}

(async ()=>{
  try{
    console.log('login merchant');
    const m = await login('seller1','pass123');
    console.log('merchant login', m);
    const mtoken = m.token;

    console.log('create dish');
    const cd = await createDish(mtoken);
    console.log('create dish', cd);

    console.log('list dishes');
    const ds = await listDishes();
    console.log('dishes count', ds.total || (ds.data && ds.data.length));
    const dish = (ds.data && ds.data[0]) || null;

    console.log('login customer');
    const c = await login('customer1','pass123');
    console.log('customer login', c);
    const ctoken = c.token;

    if(dish){
      console.log('place order for dish id', dish.id || dish[0]?.id);
      const dishId = dish.id || (dish[0] && dish[0].id) || dishId;
      const order = await placeOrder(ctoken, [{dishId: dish.id, quantity:1}]);
      console.log('order result', order);
      const orderId = order.id;

      console.log('merchant list orders');
      const mo = await merchantOrders(mtoken);
      console.log('merchant orders', mo);

      console.log('merchant update status to processing');
      const up = await merchantUpdateStatus(mtoken, orderId, 'processing');
      console.log('update result', up);

      console.log('merchant update status to finished');
      const up2 = await merchantUpdateStatus(mtoken, orderId, 'finished');
      console.log('update result', up2);
    }
  }catch(e){
    console.error(e);
  }
})();
