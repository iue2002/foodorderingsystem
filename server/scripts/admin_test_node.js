(async ()=>{
  try{
    const base = 'http://localhost:3000';
    // Node 18+ has global fetch; fallback to node-fetch if needed
    const fetchFn = global.fetch || (await import('node-fetch')).default;

    const loginRes = await fetchFn(base + '/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username: 'admin', password: '123456' }),
    });
    const loginJson = await loginRes.json();
    console.log('LOGIN_RESPONSE:', JSON.stringify(loginJson, null, 2));
    if (!loginJson || !loginJson.token) {
      console.error('No token returned, aborting');
      process.exit(1);
    }
    const token = loginJson.token;

    const revRes = await fetchFn(base + '/api/admin/stats/revenue?from=2000-01-01&to=2099-12-31', {
      headers: { Authorization: `Bearer ${token}` },
    });
    const revJson = await revRes.json();
    console.log('\nREVENUE_RESPONSE:', JSON.stringify(revJson, null, 2));

    const osRes = await fetchFn(base + '/api/admin/order_shops?order_id=16', {
      headers: { Authorization: `Bearer ${token}` },
    });
    const osJson = await osRes.json();
    console.log('\nORDER_SHOPS_RESPONSE:', JSON.stringify(osJson, null, 2));

  }catch(e){
    console.error('ERROR', e);
    process.exit(1);
  }
})();
