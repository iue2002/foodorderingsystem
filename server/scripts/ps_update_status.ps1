param(
  [Parameter(Mandatory=$true)][int]$OrderId
)
$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000'

# merchant login
$m = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"seller1","password":"pass123"}'
$mtoken = $m.token
Write-Output "merchant token: $mtoken"

# update to processing
$uri = "$base/api/merchant/orders/$OrderId/status"
$h = @{ Authorization = "Bearer $mtoken" }
$body1 = '{"status":"processing"}'
try{
  $r1 = Invoke-RestMethod -Uri $uri -Method Put -Headers $h -ContentType 'application/json' -Body $body1
  Write-Output "update processing ok: $($r1 | ConvertTo-Json)"
}catch{
  Write-Output "update processing failed: $_"
}

# update to finished
$body2 = '{"status":"finished"}'
try{
  $r2 = Invoke-RestMethod -Uri $uri -Method Put -Headers $h -ContentType 'application/json' -Body $body2
  Write-Output "update finished ok: $($r2 | ConvertTo-Json)"
}catch{
  Write-Output "update finished failed: $_"
}

# fetch merchant orders to inspect statuses
try{
  $orders = Invoke-RestMethod -Uri "$base/api/merchant/orders" -Method Get -Headers $h
  Write-Output "merchant orders after updates: $($orders | ConvertTo-Json -Depth 5)"
}catch{
  Write-Output "fetch merchant orders failed: $_"
}
