# Food Ordering System API 快速参考

本 README 提供关键后端 API 的简短示例请求与响应，便于本地联调与端到端测试。

Base URL: http://localhost:3000/api

## 演示账号

所有账号密码统一为：**123**

- 消费者：xf1, xf2, xf3
- 商家：sj1, sj2, sj3
- 管理员：ad1, ad2

## 鉴权
- 登录
  - 请求：POST `/auth/login`
    ```json
    {
      "username": "xf1",
      "password": "123"
    }
    ```
  - 成功响应：200
    ```json
    {
      "ok": true,
      "token": "<JWT token>",
      "user": { "id": 1, "username": "xf1", "role": "customer" }
    }
    ```

- 注册
  - 请求：POST `/auth/register`
    ```json
    {
      "username":"testbuyer",
      "password":"pass123"
    }
    ```
  - 响应示例：
    ```json
    { "ok": true, "id": 10 }
    ```

菜品（Dishes）
- 列表
  - GET `/dishes`  
  - 成功响应示例：
    ```json
    { "ok": true, "total": 2, "data": [{ "id":1, "name":"红烧肉", "price":28.0 }] }
    ```

- 创建（需管理员）
  - POST `/dishes` 头部：`Authorization: Bearer <token>`
    ```json
    { "name":"宫保鸡丁", "price":22.5, "description":"微辣" }
    ```
  - 成功响应：201 或 200

- 单项更新/删除
  - PUT `/dishes/:id`，DELETE `/dishes/:id` （需 admin）

订单（Orders）
- 下单
  - POST `/orders`  （需登录）
    ```json
    {
      "userId": 10,
      "addressId": 3,
      "items": [{ "dishId": 1, "quantity": 2 }],
      "totalAmount": 56.0,
      "payType":"COD"
    }
    ```
  - 成功响应示例：
    ```json
    { "ok": true, "orderId": 123 }
    ```

- 查询用户订单
  - GET `/orders/user/:userId`

管理员（Admin）
- 订单状态修改
  - PUT `/admin/orders/:orderId/status` （需 admin）
    ```json
    { "status": "paid" }
    ```
- 销量/营收统计
  - GET `/admin/stats/sales`  返回每日/总计销售统计

分类 / 地址 / 评价 / 优惠券（示例）
- 分类：GET/POST/PUT/DELETE `/categories`
- 地址：GET/POST/PUT/DELETE `/addresses`（需登录）
- 评价：POST `/reviews`（需登录），GET `/reviews/dish/:dishId`
- 优惠券校验：POST `/coupons/validate`  
  - 请求：`{ "code":"NEWYEAR2025", "userId":10 }`  
  - 响应：`{ "ok": true, "discount": 10.0 }`

优惠券（Admin CRUD & 前端示例）
- 列表：GET `/coupons`  （需管理员 token）
  - 示例（fetch）：
    ```js
    fetch('http://localhost:3000/api/coupons', {
      headers: { 'Authorization': 'Bearer ' + adminToken }
    }).then(r=>r.json()).then(console.log)
    ```

- 创建（需管理员）：POST `/coupons` 头部：`Authorization: Bearer <adminToken>`
  - 请求体示例：
    ```json
    {
      "code": "NEWYEAR2025",
      "type": "amount",    // amount | percent
      "value": 10.0,
      "minAmount": 50.0,
      "maxUse": 100,
      "expiresAt": "2026-01-31T23:59:59Z"
    }
    ```
  - 前端 fetch 示例：
    ```js
    fetch('http://localhost:3000/api/coupons', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + adminToken },
      body: JSON.stringify({ code:'NEWYEAR2025', type:'amount', value:10, minAmount:50 })
    }).then(r=>r.json()).then(console.log)
    ```

- 删除（需管理员）：DELETE `/coupons/:id`
  - 示例（fetch）：
    ```js
    fetch('http://localhost:3000/api/coupons/123', { method: 'DELETE', headers: { 'Authorization': 'Bearer ' + adminToken } }).then(r=>r.json()).then(console.log)
    ```

优惠券在下单时的校验（客户端调用）
- 客户端在下单前可调用 `POST /coupons/validate` 验证券码并获取可用折扣：
  ```js
  fetch('http://localhost:3000/api/coupons/validate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code: 'NEWYEAR2025', userId: currentUserId, amount: cartTotal })
  }).then(r=>r.json()).then(console.log)
  ```

评价（发布与查询） — 前端示例
- 发布评价（需登录，需订单且订单包含该菜品）：POST `/reviews`
  - 请求体示例：
    ```json
    { "order_id": 123, "dish_id": 1, "score": 5, "content": "很好吃" }
    ```
  - fetch 示例：
    ```js
    fetch('http://localhost:3000/api/reviews', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
      body: JSON.stringify({ order_id: orderId, dish_id: dishId, score:5, content:'很好吃' })
    }).then(r=>r.json()).then(console.log)
    ```

- 查询某菜品评价：GET `/reviews/dish/:dishId`
  - 示例：
    ```js
    fetch('http://localhost:3000/api/reviews/dish/1').then(r=>r.json()).then(console.log)
    ```

  命令行（curl / httpie）示例
  - 创建优惠券（admin）
    - curl:
      ```bash
      curl -X POST http://localhost:3000/api/coupons \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d '{"code":"NEWYEAR2025","type":"amount","value":10,"minAmount":50}'
      ```
    - httpie:
      ```bash
      http POST :3000/api/coupons Authorization:"Bearer $ADMIN_TOKEN" code=NEWYEAR2025 type=amount value:=10 minAmount:=50
      ```

  - 校验优惠券（客户端）
    - curl:
      ```bash
      curl -X POST http://localhost:3000/api/coupons/validate -H "Content-Type: application/json" -d '{"code":"NEWYEAR2025","userId":10,"amount":120}'
      ```

  - 删除优惠券（admin）
    - curl:
      ```bash
      curl -X DELETE http://localhost:3000/api/coupons/123 -H "Authorization: Bearer $ADMIN_TOKEN"
      ```

  Flutter / Dart (`dio`) 示例
    - 校验优惠券：
      ```dart
      import 'package:dio/dio.dart';

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api'));

      Future<Map<String,dynamic>> validateCoupon(String code, int userId, double amount) async {
        final r = await dio.post('/coupons/validate', data: { 'code': code, 'userId': userId, 'amount': amount });
        return r.data;
      }

      // 使用示例
      final res = await validateCoupon('NEWYEAR2025', 10, 120.0);
      print(res);
      ```

    - 创建优惠券（admin）示例：
      ```dart
      final r = await dio.post('/coupons', data: {
        'code':'NEWYEAR2025', 'type':'amount', 'value':10, 'minAmount':50
      }, options: Options(headers: { 'Authorization': 'Bearer $adminToken' }));
      print(r.data);
      ```

调试与运行（本地）
- 启动后端（在项目根）
```powershell
cd server
node index.js
```
- 运行已有测试脚本（示例）
```powershell
node server/scripts/adminTest.js
node server/scripts/testOrders.js
```

注意
- 若要在真机 Android 上访问本地 API，请使用 `adb reverse tcp:3000 tcp:3000`（或将 `baseUrl` 改为机器局域网 IP）。
- 本文件仅为快速参考；若需更详细 API 说明或 Postman 集合，我可以继续补充。