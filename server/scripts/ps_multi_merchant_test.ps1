$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000'

function registerUser($username,$password){
  try{ 
    $body = @{ username = $username; password = $password } | ConvertTo-Json
    Invoke-RestMethod -Uri "$base/api/auth/register" -Method Post -ContentType 'application/json' -Body $body
  }catch{ Write-Output "register $username failed: $_" }
}

# ensure seller2 exists and is merchant
registerUser 'seller2' 'pass123'
# admin login
$admin = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"admin","password":"123456"}'
$admintoken = $admin.token
# find seller2 id
$users = Invoke-RestMethod -Uri "$base/api/admin/users" -Method Get -Headers @{ Authorization = "Bearer $admintoken" }
$seller2 = $users.users | Where-Object { $_.username -eq 'seller2' }
if(-not $seller2){ Write-Output 'seller2 not found'; exit 1 }
$seller2id = $seller2.id
Write-Output "seller2 id: $seller2id"
# set role to merchant
Invoke-RestMethod -Uri "$base/api/admin/users/$seller2id/role" -Method Put -Headers @{ Authorization = "Bearer $admintoken" } -ContentType 'application/json' -Body '{"role":"merchant"}'
Write-Output "seller2 promoted to merchant"

# seller1 and seller2 login to create dishes
$s1 = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"seller1","password":"pass123"}'
$s2 = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"seller2","password":"pass123"}'
$s1t = $s1.token; $s2t = $s2.token
# create dish for seller2
$d2 = Invoke-RestMethod -Uri "$base/api/merchant/dishes" -Method Post -Headers @{ Authorization = "Bearer $s2t" } -ContentType 'application/json' -Body '{"name":"双商家测试菜2","price":"12.00","image":"","description":"from seller2","stock":5,"status":1}'
Write-Output "seller2 dish id: $($d2.id)"
# list dishes to get seller1 dish id and seller2
$all = Invoke-RestMethod -Uri "$base/api/dishes" -Method Get
# pick one dish from seller1 and one from seller2 (by merchant_id)
$dish1 = $all.data | Where-Object { $_.merchant_id -eq 11 } | Select-Object -First 1
$dish2 = $all.data | Where-Object { $_.merchant_id -eq $seller2id } | Select-Object -First 1
if(-not $dish1 -or -not $dish2){ Write-Output 'could not find dishes for both merchants'; exit 1 }
Write-Output "selected dish1 id: $($dish1.id) merchant:$($dish1.merchant_id)" 
Write-Output "selected dish2 id: $($dish2.id) merchant:$($dish2.merchant_id)"

# customer login
$c = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body '{"username":"customer1","password":"pass123"}'
$ctoken = $c.token
# place order with items from both merchants
$items = @(
  @{ dishId = $dish1.id; quantity = 1 }
  @{ dishId = $dish2.id; quantity = 2 }
)
$bodyObj = @{ items = $items }
$bodyJson = $bodyObj | ConvertTo-Json -Depth 5
$order = Invoke-RestMethod -Uri "$base/api/orders" -Method Post -Headers @{ Authorization = "Bearer $ctoken" } -ContentType 'application/json' -Body $bodyJson
Write-Output "order created: $($order | ConvertTo-Json)"
$orderId = $order.id
# query admin order_shops for this order
$res = Invoke-RestMethod -Uri "$base/api/admin/order_shops?order_id=$orderId" -Method Get -Headers @{ Authorization = "Bearer $admintoken" }
$json = $res | ConvertTo-Json -Depth 6
Write-Output "order_shops for order ${orderId}:"
Write-Output $json
