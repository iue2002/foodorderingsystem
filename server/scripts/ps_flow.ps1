$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000'

# merchant login
$m = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body (ConvertTo-Json @{username='seller1'; password='pass123'})
$mtoken = $m.token
Write-Output "merchant token: $mtoken"

# create dish
$create = Invoke-RestMethod -Uri "$base/api/merchant/dishes" -Method Post -Headers @{ Authorization = "Bearer $mtoken" } -ContentType 'application/json' -Body (ConvertTo-Json @{name='宫保鸡丁'; price='38.00'; image=''; description='经典川菜'; stock=10; status=1})
Write-Output "create dish response: $($create | ConvertTo-Json)"

# list dishes
$ds = Invoke-RestMethod -Uri "$base/api/dishes" -Method Get
Write-Output "dishes: $($ds | ConvertTo-Json)"

# customer login
$c = Invoke-RestMethod -Uri "$base/api/auth/login" -Method Post -ContentType 'application/json' -Body (ConvertTo-Json @{username='customer1'; password='pass123'})
$ctoken = $c.token
Write-Output "customer token: $ctoken"

# pick a dish id (first)
$firstDish = $ds.data[0]
if(-not $firstDish){ Write-Output 'no dishes found'; exit 0 }
$dishId = $firstDish.id
Write-Output "selected dish id: $dishId"

# place order
$order = Invoke-RestMethod -Uri "$base/api/orders" -Method Post -Headers @{ Authorization = "Bearer $ctoken" } -ContentType 'application/json' -Body (ConvertTo-Json @{ items = @( @{ dishId = $dishId; quantity = 1 } ) })
Write-Output "order create: $($order | ConvertTo-Json)"

# merchant list orders
$mo = Invoke-RestMethod -Uri "$base/api/merchant/orders" -Method Get -Headers @{ Authorization = "Bearer $mtoken" }
Write-Output "merchant orders: $($mo | ConvertTo-Json)"

# get order id
$orderId = $order.id
Write-Output "order id: $orderId"

# merchant update status -> processing
$up1 = Invoke-RestMethod -Uri "$base/api/merchant/orders/$orderId/status" -Method Put -Headers @{ Authorization = "Bearer $mtoken" } -ContentType 'application/json' -Body (ConvertTo-Json @{ status = 'processing' })
Write-Output "merchant update processing: $($up1 | ConvertTo-Json)"

# merchant update status -> finished
$up2 = Invoke-RestMethod -Uri "$base/api/merchant/orders/$orderId/status" -Method Put -Headers @{ Authorization = "Bearer $mtoken" } -ContentType 'application/json' -Body (ConvertTo-Json @{ status = 'finished' })
Write-Output "merchant update finished: $($up2 | ConvertTo-Json)"
