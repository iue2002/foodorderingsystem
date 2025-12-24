const BASE = 'http://localhost:3000';

async function run(){
  try{
    const kw = process.argv[2] || '测试';
    const res = await fetch(`${BASE}/api/dishes?kw=${encodeURIComponent(kw)}`);
    const body = await res.json();
    console.log('status', res.status);
    console.log(JSON.stringify(body, null, 2));
  }catch(e){
    console.error('error', e && e.stack ? e.stack : e);
  }
}

run();
