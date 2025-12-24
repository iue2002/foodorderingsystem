async function run(){
  try{
    const resp = await fetch('http://localhost:3000/api/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        username: 'test_shop_owner',
        password: 'Test1234',
        phone: '13800000000',
        role: 'merchant',
        shopName: '测试店铺',
        shopDescription: '这是测试店铺',
        shopImage: 'http://example.com/shop.jpg'
      })
    });
    const data = await resp.json();
    console.log('register resp', data);
  }catch(e){
    console.error('error', e);
  }
}

run();
