// Create a merchant, approve, create a dish, create a customer and place an order
const BASE = 'http://localhost:3000';

async function post(path, body, token){
  const res = await fetch(`${BASE}/api${path}`, { method: 'POST', headers: Object.assign({'content-type':'application/json'}, token ? { authorization: `Bearer ${token}` } : {}), body: JSON.stringify(body) });
  return res.json();
}

async function get(path, token){
  const res = await fetch(`${BASE}/api${path}`, { headers: token ? { authorization: `Bearer ${token}` } : {} });
  return res.json();
}

async function put(path, body, token){
  const res = await fetch(`${BASE}/api${path}`, { method: 'PUT', headers: Object.assign({'content-type':'application/json'}, token ? { authorization: `Bearer ${token}` } : {}), body: JSON.stringify(body) });
  return res.json();
}

async function register(username, password, role='customer'){
  return post('/auth/register', { username, password, role, phone: '13800000000', shopName: role==='merchant' ? `${username}的店铺` : undefined, shopDescription: role==='merchant' ? '测试店铺' : undefined });
}

async function login(username,password){
  const r = await post('/auth/login', { username, password });
  return r;
}

async function adminApprove(adminToken, merchantId){
  const res = await fetch(`${BASE}/api/admin/merchants/${merchantId}/approve`, { method: 'POST', headers: { 'content-type':'application/json','authorization':`Bearer ${adminToken}` } });
  return res.json();
}

(async ()=>{
  try{
    const ts = Date.now();
    const mUser = `sim_m_${ts}`;
    const cUser = `sim_c_${ts}`;
    const pwd = 'Pass1234';

    console.log('Register merchant', mUser);
    const r1 = await register(mUser, pwd, 'merchant');
    console.log('reg merchant', r1);
    if(!r1.ok) throw new Error('merchant register failed');

    console.log('Admin login');
    const adm = await login('admin','123456');
    console.log('admin', adm);
    if(!adm.ok) throw new Error('admin login failed');

    console.log('Approve merchant');
    const ap = await adminApprove(adm.token, r1.id);
    console.log('approve', ap);

    console.log('Merchant login');
    const mlogin = await login(mUser, pwd);
    console.log('m login', mlogin);
    if(!mlogin.ok) throw new Error('merchant login failed');

    console.log('Create dish');
    const cd = await post('/merchant/dishes', { name: '测试菜', price: '12.50', image: '', description: '测试', stock: 5, status: 1 }, mlogin.token);
    console.log('create dish', cd);

    console.log('Register customer');
    const rc = await register(cUser, pwd, 'customer');
    console.log('reg customer', rc);

    console.log('Customer login');
    const clog = await login(cUser, pwd);
    console.log('customer login', clog);
    if(!clog.ok) throw new Error('customer login failed');

    console.log('Place order');
    const order = await post('/orders', { items: [{ dishId: cd.id, quantity: 1 }] }, clog.token);
    console.log('order result', order);

    console.log('Merchant list orders');
    const mo = await get('/merchant/orders', mlogin.token);
    console.log('merchant orders', mo);

    console.log('Done');
  }catch(e){
    console.error('error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
