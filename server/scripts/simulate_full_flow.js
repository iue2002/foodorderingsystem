// Use global fetch available in Node 18+ (no import)
const BASE = 'http://localhost:3000';

async function registerMerchant(username, password){
  const res = await fetch(`${BASE}/api/auth/register`, {method:'POST', headers:{'content-type':'application/json'}, body: JSON.stringify({ username, password, role: 'merchant', shopName: username + "的店铺", shopDescription: '自动化测试用店铺', shopImage: '' })});
  return res.json();
}

async function login(username, password){
  const res = await fetch(`${BASE}/api/auth/login`, {method:'POST', headers:{'content-type':'application/json'}, body: JSON.stringify({ username, password })});
  return res.json();
}

async function adminApprove(adminToken, merchantId){
  const res = await fetch(`${BASE}/api/admin/merchants/${merchantId}/approve`, {method:'POST', headers:{'content-type':'application/json','authorization':`Bearer ${adminToken}`}});
  return res.json();
}

async function createDish(token){
  const body = { name: '自动化测试菜', price: '19.00', image: '', description: '由自动化脚本创建', stock: 10, status: 1 };
  const res = await fetch(`${BASE}/api/merchant/dishes`, {method:'POST', headers:{'content-type':'application/json','authorization':`Bearer ${token}`}, body: JSON.stringify(body)});
  return res.json();
}

async function listMerchantDishes(token){
  const res = await fetch(`${BASE}/api/merchant/dishes`, {method:'GET', headers:{'authorization':`Bearer ${token}`}});
  return res.json();
}

(async ()=>{
  try{
    const ts = Date.now();
    const username = `sim_seller_${ts}`;
    const password = 'Pass1234';

    console.log('1) Register merchant', username);
    const r = await registerMerchant(username, password);
    console.log('register result', r);
    if(!r.ok){
      console.error('register failed, abort');
      process.exit(1);
    }
    const merchantId = r.id;

    console.log('2) Admin login');
    const adm = await login('admin','123456');
    console.log('admin login', adm);
    if(!adm.ok){
      console.error('admin login failed, abort');
      process.exit(1);
    }
    const adminToken = adm.token;

    console.log('3) Admin approve merchant id', merchantId);
    const ap = await adminApprove(adminToken, merchantId);
    console.log('approve result', ap);
    if(!ap.ok){
      console.error('approve failed, abort');
      process.exit(1);
    }

    console.log('4) Merchant login');
    const ml = await login(username, password);
    console.log('merchant login', ml);
    if(!ml.ok){
      console.error('merchant login failed, abort');
      process.exit(1);
    }
    const mtoken = ml.token;

    console.log('5) Merchant create dish');
    const cd = await createDish(mtoken);
    console.log('create dish result', cd);

    console.log('6) List merchant dishes');
    const list = await listMerchantDishes(mtoken);
    console.log('merchant dishes', list);

    console.log('\nSIMULATION COMPLETE');
  }catch(e){
    console.error('simulate error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
