const BASE = 'http://localhost:3000';

async function post(path, body, token) {
  const res = await fetch(`${BASE}/api${path}`, { method: 'POST', headers: Object.assign({ 'content-type': 'application/json' }, token ? { authorization: `Bearer ${token}` } : {}), body: JSON.stringify(body) });
  return res.json();
}

async function get(path, token) {
  const res = await fetch(`${BASE}/api${path}`, { headers: token ? { authorization: `Bearer ${token}` } : {} });
  return res.json();
}

async function adminApprove(adminToken, merchantId){
  const res = await fetch(`${BASE}/api/admin/merchants/${merchantId}/approve`, { method: 'POST', headers: { 'content-type':'application/json', authorization: `Bearer ${adminToken}` } });
  return res.json();
}

(async ()=>{
  try{
    const ts = Date.now();
    const kw = `KW_MATCH_${ts}`;

    // admin login
    const adm = await post('/auth/login', { username: 'admin', password: '123456' });
    if(!adm.ok) throw new Error('admin login failed');
    const adminToken = adm.token;

    // create merchant A
    const uA = `mA_${ts}`;
    console.log('create merchant A', uA);
    const rA = await post('/auth/register', { username: uA, password: 'Pass1234', role: 'merchant', shopName: uA + '店' });
    if(!rA.ok) throw new Error('register A failed');
    await adminApprove(adminToken, rA.id);
    const la = await post('/auth/login', { username: uA, password: 'Pass1234' });
    const tokenA = la.token;
    console.log('A token length', tokenA ? tokenA.length : null);

    // create dish for A
    const da = await post('/merchant/dishes', { name: kw, price: '10.00', image: '', description: 'match '+kw, stock: 5, status: 1 }, tokenA);
    console.log('A created dish', da);

    // create merchant B
    const uB = `mB_${ts}`;
    console.log('create merchant B', uB);
    const rB = await post('/auth/register', { username: uB, password: 'Pass1234', role: 'merchant', shopName: uB + '店' });
    if(!rB.ok) throw new Error('register B failed');
    await adminApprove(adminToken, rB.id);
    const lb = await post('/auth/login', { username: uB, password: 'Pass1234' });
    const tokenB = lb.token;
    console.log('B token length', tokenB ? tokenB.length : null);

    // create dish for B with same keyword
    const db = await post('/merchant/dishes', { name: kw, price: '12.00', image: '', description: 'other '+kw, stock: 3, status: 1 }, tokenB);
    console.log('B created dish', db);

    // search as merchant A
    console.log('searching as A for', kw);
    const res = await fetch(`${BASE}/api/merchant/dishes?kw=${encodeURIComponent(kw)}`, { headers: { authorization: `Bearer ${tokenA}` } });
    const body = await res.json();
    console.log('search status', res.status);
    console.log(JSON.stringify(body, null, 2));

    process.exit(0);
  }catch(e){
    console.error('error', e && e.stack ? e.stack : e);
    process.exit(1);
  }
})();
