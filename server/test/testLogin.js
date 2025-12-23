(async ()=>{
  const data = { username:'testuser2', password:'testpass2' };
  const res = await fetch('http://localhost:3000/api/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data)
  });
  const text = await res.text();
  console.log('status', res.status);
  console.log(text);
})();
