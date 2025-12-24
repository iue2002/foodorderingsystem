$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000'
$a = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"admin","password":"123456"}'
$token = $a.token
Write-Output "admin token: $token"
try{
	$response = Invoke-WebRequest -Uri "$base/api/admin/order_shops?order_id=16" -Method Get -Headers @{ Authorization = "Bearer $token" } -UseBasicParsing -ErrorAction Stop
	Write-Output "Status: $($response.StatusCode)"
	Write-Output "Body:`n$($response.Content)"
}catch{
	$r = $_.Exception.Response
	if($r -ne $null){ $stream = $r.GetResponseStream(); $sr = New-Object System.IO.StreamReader($stream); $body = $sr.ReadToEnd(); Write-Output "Error Status: $($r.StatusCode)"; Write-Output "Error Body:`n$body" }
	else{ Write-Output "Request failed: $_" }
}
