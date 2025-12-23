(async ()=>{
  try{
    const fetch = global.fetch || (await import('node-fetch')).then(m=>m.default);
    const base = 'http://localhost:3000/api';

    async function login(username,password){
      const res = await fetch(base+'/auth/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({username,password})});
      const j = await res.json().catch(()=>null);
      return j && j.ok ? j.token : null;
    }

    const adminToken = await login('admin','adminpass');
    console.log('admin token', !!adminToken);
    const buyerToken = await login('testbuyer','testpass') || await login('testbuyer','pass123');
    console.log('buyer token', !!buyerToken);

    // Categories (admin)
    console.log('\n-- Categories --');
    let res = await fetch(base+'/categories',{method:'POST',headers:{'Content-Type':'application/json','Authorization':'Bearer '+adminToken},body:JSON.stringify({name:'主食', sort_order:1})});
    console.log('create category', res.status, await res.text());
    res = await fetch(base+'/categories');
    const cats = await res.json();
    console.log('list categories', res.status, JSON.stringify(cats));
    let catId = cats && cats.data && cats.data[0] && cats.data[0].id;
    if(catId){
      res = await fetch(base+`/categories/${catId}`,{method:'PUT',headers:{'Content-Type':'application/json','Authorization':'Bearer '+adminToken},body:JSON.stringify({name:'主食(更新)'})});
      console.log('update category', res.status, await res.text());
      res = await fetch(base+`/categories/${catId}`,{method:'DELETE',headers:{'Authorization':'Bearer '+adminToken}});
      console.log('delete category', res.status, await res.text());
    }

    // Addresses (buyer)
    console.log('\n-- Addresses --');
    res = await fetch(base+'/addresses',{method:'POST',headers:{'Content-Type':'application/json','Authorization':'Bearer '+buyerToken},body:JSON.stringify({consignee:'张三',phone:'13800000000',detail:'某街道1号',is_default:1})});
    console.log('create address', res.status, await res.text());
    // list addresses for current user
    res = await fetch(base+`/addresses/user/3`,{headers:{'Authorization':'Bearer '+buyerToken}});
    const addrs = await res.json();
    console.log('list addresses', res.status, JSON.stringify(addrs));
    const addrId = addrs && addrs.data && addrs.data[0] && addrs.data[0].id;
    if(addrId){
      res = await fetch(base+`/addresses/${addrId}`,{method:'PUT',headers:{'Content-Type':'application/json','Authorization':'Bearer '+buyerToken},body:JSON.stringify({detail:'更新地址'})});
      console.log('update address', res.status, await res.text());
      res = await fetch(base+`/addresses/${addrId}`,{method:'DELETE',headers:{'Authorization':'Bearer '+buyerToken}});
      console.log('delete address', res.status, await res.text());
    }

    // Reviews (buyer) — ensure a dish exists, place an order as buyer, then post a review
    console.log('\n-- Reviews --');
    // ensure dish exists (create via admin)
    let dishId = null;
    res = await fetch(base+'/dishes');
    const dishesList = await res.json().catch(()=>null);
    if(dishesList && dishesList.data && dishesList.data.length>0){
      dishId = dishesList.data[0].id;
    } else if(adminToken){
      // create a test dish
      res = await fetch(base+'/dishes', { method:'POST', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+adminToken }, body: JSON.stringify({ name: '测试菜-评论用', price: 8.5, description: '评论测试菜' }) });
      if(res.status===200||res.status===201){
        // re-fetch
        res = await fetch(base+'/dishes');
        const js = await res.json().catch(()=>null);
        if(js && js.data && js.data.length>0) dishId = js.data[0].id;
      }
    }

    if(!dishId){
      console.log('no dish available to create order/review');
    } else {
      // place an order as buyer
      res = await fetch(base+'/orders', { method:'POST', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+buyerToken }, body: JSON.stringify({ items: [{ dishId: dishId, quantity: 1 }] }) });
      const orderCreate = await res.json().catch(()=>null);
      if(!orderCreate || !orderCreate.ok){
        console.log('order creation failed', res.status, await res.text());
      } else {
        const orderId = orderCreate.id;
        console.log('created order for review test', orderId);
        // post review
        res = await fetch(base+'/reviews',{method:'POST',headers:{'Content-Type':'application/json','Authorization':'Bearer '+buyerToken},body:JSON.stringify({order_id:orderId,dish_id:dishId,score:5,content:'很好吃'})});
        console.log('create review', res.status, await res.text());
        res = await fetch(base+`/reviews/dish/${dishId}`);
        console.log('list reviews by dish', res.status, await res.text());
      }
    }

    // Coupons
    console.log('\n-- Coupons --');
    // There is no public POST /api/coupons route in some setups; ensure a coupon exists via model then test /validate
    try{
      const { Coupon } = require('../models');
      await Coupon.findOrCreate({ where: { code: 'TEST10' }, defaults: { discount: 10, min_amount: 20 } });
      console.log('ensured coupon TEST10 exists in DB');
    }catch(e){
      console.warn('create coupon via model failed', e.message || e);
    }
    // validate
    res = await fetch(base+'/coupons/validate',{method:'POST',headers:{'Content-Type':'application/json','Authorization':'Bearer '+buyerToken},body:JSON.stringify({code:'TEST10',amount:30})});
    console.log('validate coupon', res.status, await res.text());

    // Place an order using couponCode to verify discount and coupon_usage
    console.log('\n-- Order with coupon --');
    if(!dishId){
      console.log('skip coupon order test: no dish available');
    } else {
      res = await fetch(base+'/orders', { method:'POST', headers:{ 'Content-Type':'application/json', 'Authorization':'Bearer '+buyerToken }, body: JSON.stringify({ items: [{ dishId: dishId, quantity: 1 }], couponCode: 'TEST10' }) });
      const ord = await res.json().catch(()=>null);
      console.log('create order with coupon', res.status, JSON.stringify(ord));
      if(ord && ord.ok){
        // fetch order details
        const oid = ord.id;
        res = await fetch(base+`/orders/${oid}`, { headers: { 'Authorization': 'Bearer '+buyerToken } });
        console.log('get order', res.status, await res.text());
        // check coupon usage via model
        try{
          const { CouponUsage } = require('../models');
          const usage = await CouponUsage.findOne({ where: { order_id: oid } });
          console.log('coupon_usage record', !!usage, usage ? JSON.stringify(usage.toJSON()) : null);
        }catch(e){
          console.log('check coupon_usage failed', e.message || e);
        }
      }
    }

    console.log('\nExtra API tests done');
  }catch(e){
    console.error('extra tests error', e);
  }
})();
