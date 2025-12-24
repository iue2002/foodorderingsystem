$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000'
# admin login
$a = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"admin","password":"123456"}'
$token = $a.token
Write-Output "admin token: $token"
# query order_shops for order 16
try{
	$res = Invoke-RestMethod -Uri "$base/api/admin/order_shops?order_id=16" -Method Get -Headers @{ Authorization = "Bearer $token" }
	Write-Output "order_shops: $($res | ConvertTo-Json -Depth 6)"
}catch{
	$err = $_.Exception.Response.GetResponseStream(); $sr = New-Object System.IO.StreamReader($err); $body = $sr.ReadToEnd(); Write-Output "request failed response body: $body";
}
