(async ()=>{
  try{
    const resp = await fetch('http://localhost:3000/api/merchant/dishes', { method: 'GET' });
    const text = await resp.text();
    console.log('status', resp.status);
    console.log(text);
  }catch(e){
    console.error('fetch error', e);
  }
})();