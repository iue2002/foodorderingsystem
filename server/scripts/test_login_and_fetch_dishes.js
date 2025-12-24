(async ()=>{
  try{
    const login = await fetch('http://localhost:3000/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username: 'test_shop_owner', password: 'Test1234' })
    });
    const loginJson = await login.json();
    console.log('login status', login.status, loginJson);
    if (loginJson.token) {
      const resp = await fetch('http://localhost:3000/api/merchant/dishes', { method: 'GET', headers: { 'Authorization': 'Bearer ' + loginJson.token } });
      const text = await resp.text();
      console.log('dishes status', resp.status);
      console.log(text);
    }
  }catch(e){
    console.error('error', e);
  }
})();