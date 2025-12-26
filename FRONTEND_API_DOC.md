# 前端 API 文档（详细）

> 说明：本文件用于前端开发参考，列出后端现有所有接口的路径、方法、鉴权需求、请求示例、响应示例、常见错误及前端使用建议与页面映射。

## 演示账号

所有账号密码统一为：**123**

- 消费者：xf1, xf2, xf3
- 商家：sj1, sj2, sj3
- 管理员：ad1, ad2

---

目录
- 公共接口
  - 健康检查
  - 分类
  - 菜品
  - 优惠券
- 认证
  - 注册
  - 登录
- 用户相关
  - 地址
  - 订单
  - 评价（Reviews）
- 管理/商家（Admin）
  - 订单状态更新
  - 菜品上下架
  - 用户管理
  - 统计接口
- 通用约定与前端集成示例
  - 鉴权（JWT）
  - 分页与搜索
  - 错误处理
  - Dio 请求示例（Flutter）

---

## 公共接口

### 健康检查
- 描述：用于检测后端是否启动
- 路径：GET `/api/health`
- 鉴权：无
- 请求示例：
  - curl: `curl http://<host>/api/health`
- 响应示例：
```json
{ "ok": true, "time": "2025-12-23T..." }
```
- 前端使用：应用启动时调用用于快速联通校验与展示服务状态。


### 分类（Categories）
- 描述：获取商品分类列表，用于首页/侧栏筛选
- 路径：GET `/api/categories`
- 鉴权：无
- 请求参数：无
- 响应示例：
```json
{
  "ok": true,
  "data": [
    { "id": 1, "name": "热销", "sort_order": 0 },
    { "id": 2, "name": "套餐", "sort_order": 1 }
  ]
}
```
- 前端使用：加载首页分类栏、筛选菜品列表。


### 菜品（Dishes）
- 描述：菜品列表与详情，支持分页与关键字搜索；管理员可以增删改

#### GET /api/dishes
- 功能：分页获取菜品
- 鉴权：无
- 查询参数：
  - `page`（可选，默认 1）
  - `limit`（可选，默认 20，最大 100）
  - `kw`（可选，关键字搜索，匹配 `name`）
- 请求示例：
  - `/api/dishes?page=1&limit=20&kw=鱼`
- 响应示例：
```json
{
  "ok": true,
  "total": 123,
  "data": [
    { "id": 10, "name": "香辣鱼", "price": "39.90", "image": "/uploads/f1.jpg", "description": "...", "status":1, "category_id":3, "stock":50, "sales":123 }
  ]
}
```
- 注意：后端 `price` 字段类型为 DECIMAL(10,2)，前端取出后请转换为 number（parseFloat）或使用字符串展示金额。
- 前端使用：列表页、搜索结果；实现分页控件/无限滚动

#### GET /api/dishes/:id
- 功能：获取单个菜品详情
- 鉴权：无
- 请求示例：`GET /api/dishes/10`
- 响应示例：
```json
{ "ok": true, "data": { "id":10, "name":"香辣鱼", "price":"39.90", "image":"/uploads/f1.jpg", "description":"...", "status":1 } }
```
- 前端使用：菜品详情页/弹窗

#### POST /api/dishes  (admin only)
- 功能：新增菜品
- 鉴权：Bearer token，且需 admin 权限
- 请求体（JSON）示例：
```json
{
  "name": "新菜",
  "price": 29.5,
  "image": "/uploads/new.jpg",
  "description": "好吃",
  "status": 1,
  "category_id": 2,
  "stock": 100
}
```
- 响应示例：
```json
{ "ok": true, "id": 123 }
```
- 前端使用：商家/管理员的菜品管理页面

#### PUT /api/dishes/:id  (admin only)
- 功能：更新菜品
- 鉴权：admin
- 请求体：接收同 POST 中的字段（只需传需要更新的字段）
- 响应示例：`{ "ok": true }`

#### DELETE /api/dishes/:id  (admin only)
- 功能：删除菜品
- 鉴权：admin
- 响应示例：`{ "ok": true }`


### 优惠券（Coupons）
- 描述：列出优惠券、验证优惠券、管理员可创建/删除

#### GET /api/coupons
- 鉴权：无（公开列表）
- 响应示例：
```json
{ "ok": true, "data": [ { "id":1, "code":"NEWUSER10", "discount":"10.00", "min_amount":"20.00", "start_time":null, "end_time":null } ] }
```

#### POST /api/coupons/validate
- 鉴权：auth required（需登录以记录使用）
- 请求体：`{ "code": "NEWUSER10", "amount": 45.5 }`
- 响应示例：
```json
{ "ok": true, "coupon": { "id":1, "code":"NEWUSER10", "discount":"10.00", "min_amount":"20.00" } }
```
- 错误示例：
  - 404 coupon not found
  - 400 minimum amount not met / expired / not started
- 前端使用：结算页输入并验证优惠券

#### POST /api/coupons  (admin)
- 创建优惠券（admin）
- DELETE /api/coupons/:id  (admin)


## 认证（Auth）

### POST /api/auth/register
- 功能：注册新用户
- 请求体示例：
```json
{ "username": "alice", "password": "pass123", "phone": "13800000000" }
```
- 成功响应示例：
```json
{ "ok": true, "id": 12, "username": "alice" }
```
- 400: username and password required / username exists
- 前端实现建议：表单验证（密码长度 >=6、用户名字符数等），注册后自动登录或跳转登录页


### POST /api/auth/login
- 功能：登录，返回 JWT
- 请求体示例：
```json
{ "username": "alice", "password": "pass123" }
```
- 成功响应示例：
```json
{ "ok": true, "token": "<JWT_TOKEN>" }
```
- 400: invalid credentials
- 前端处理：接收 token，存入安全存储（`flutter_secure_storage` 或 `SharedPreferences`），并在后续请求中设置头 `Authorization: Bearer <token>`。
- JWT 内容示例：payload 包含 `{ id, role, username }`（见后端签发逻辑）


## 用户相关接口

### 地址（Addresses）
- 模型字段参考（`address`）：`id, user_id, consignee, phone, detail, is_default`

#### POST /api/addresses  (auth)
- 功能：为当前登录用户新增地址
- 请求体示例：
```json
{ "consignee": "张三", "phone": "13800000000", "detail": "某某小区 1 楼 101", "is_default": 1 }
```
- 返回：`{ "ok": true, "id": 42 }`

#### GET /api/addresses/user/:userId  (auth, owner or admin)
- 功能：获取用户地址列表
- 请求示例：`GET /api/addresses/user/12`
- 返回：`{ "ok": true, "data": [ { "id":.., "consignee":.. } ] }`

#### PUT /api/addresses/:id  (auth, owner or admin)
- 功能：更新地址
- 请求体示例：`{ "consignee": "李四" }` 返回 `{ "ok": true }`

#### DELETE /api/addresses/:id  (auth, owner or admin)


### 订单（Orders）
- 模型字段参考（`orders`）：`id, user_id, total_price, coupon_id, discount_amount, status, create_time`

#### POST /api/orders  (auth)
- 功能：创建订单（事务包含 order + order_detail + coupon_usage）
- 请求体示例：
```json
{
  "items": [ { "dishId": 10, "quantity": 2 }, { "dishId": 11, "quantity": 1 } ],
  "couponCode": "NEWUSER10"  // 可选
}
```
- 响应示例：
```json
{ "ok": true, "id": 101, "discount": 10.0 }
```
- 常见错误：
  - 400 items required
  - 400 some dish not found
  - 400 invalid quantity
  - 400 coupon invalid / coupon min amount not met
- 前端使用：checkout 页面构造 items，由 cart 数据生成；下单后跳转订单详情页 `/order/:id`

#### GET /api/orders/:id  (auth) 
- 功能：获取订单详情（仅限 owner 或 admin）
- 响应示例：
```json
{ "ok": true, "order": { "id":101, "user_id":12, "total_price":"59.00", "status":"pending", "OrderDetails": [ { "id":1, "order_id":101, "dish_id":10, "quantity":2, "price":"19.50", "dish": { "id":10, "name":"香辣鱼" } } ] } }
```

#### GET /api/orders/user/:userId  (auth)
- 功能：获取某用户所有订单（owner 或 admin）
- 响应示例：`{ "ok": true, "orders": [ ... ] }`


### 评价（Reviews）
- 模型（`review`）大致字段：`id, order_id, user_id, dish_id, score, content, create_time`

#### POST /api/reviews  (auth)
- 功能：提交对订单中菜品的评价
- 请求体：`{ "order_id": 101, "dish_id": 10, "score": 5, "content": "很好吃" }`
- 返回：`{ "ok": true, "id": 201 }`
- 权限：只能对自己已购买的订单评价，或 admin

#### GET /api/reviews/dish/:dishId
- 功能：查询菜品的评论列表
- 返回：`{ "ok": true, "data": [ ... ] }`

#### GET /api/reviews/order/:orderId  (auth owner/admin)
- 功能：获取某订单的评价（用于订单详情页展示）

#### GET /api/reviews  (admin)
- 功能：管理员查看全部评论

#### DELETE /api/reviews/:id  (admin)


## 管理/商家（Admin）接口
> 说明：当前后端把管理相关接口都放在 `admin` 路由中，鉴权中间件 `adminOnly` 控制访问。若要区分 "商家" 身份（merchant），需要后端扩展或把 merchant 角色纳入 admin 权限策略。

### PUT /api/admin/orders/:id/status  (admin)
- 功能：更新订单状态
- 请求体示例：`{ "status": "paid" }` 可选值：`pending`, `paid`, `finished`, `cancelled`
- 返回：`{ "ok": true }`
- 前端使用：商家/管理员订单列表页操作或订单详情页

### PUT /api/admin/dishes/:id/status  (admin)
- 功能：菜品上下架
- 请求体示例：`{ "status": 0 }` （0 或 1）

### GET /api/admin/users  (admin)
- 功能：列出用户
- 返回示例：`{ "ok": true, "users": [ { "id":1, "username":"alice", "phone":"...", "role":"customer" } ] }`

### PUT /api/admin/users/:id/role  (admin)
- 功能：修改用户角色（`admin` 或 `customer`）
- 请求体示例：`{ "role": "admin" }`

### GET /api/admin/stats/sales  (admin)
- 功能：统计销售排行（按菜品售出数量）
- 查询参数：`from=YYYY-MM-DD&to=YYYY-MM-DD&top=10`
- 返回：`{ "ok": true, "data": [ { "dishId":10, "dishName":"香辣鱼", "totalQuantity":123, "totalAmount":"4567.00" } ] }`

### GET /api/admin/stats/revenue  (admin)
- 功能：按天统计收入
- 查询参数：`from`, `to`
- 返回：`{ "ok": true, "data": [ { "day": "2025-12-20", "revenue": "1234.00", "ordersCount": 56 } ] }`


## 通用约定、错误与前端集成

### 鉴权（JWT）
- 登录返回 `token`（JWT），payload 包含 `{ id, role, username }`。
- 前端应在登录后把 token 存入安全位置（`flutter_secure_storage` 推荐），并在每次请求中注入头：
  - `Authorization: Bearer <token>`
- 后端中间件 `auth` 使用该 token 验证用户，`adminOnly` 判断 `role === 'admin'`。


### 分页与数值类型注意事项
- 后端 `price` 类型为字符串（DECIMAL），前端应用 `parseFloat(price)` 转为 number 做金额计算，或以字符串方式传递给货币显示组件以避免浮点精度问题。
- 列表分页：`GET /api/dishes` 返回 `total` 与 `data`，前端根据 `page` 与 `limit` 控制分页或无限滚动。


### 常见错误码与处理建议
- 400：参数校验错误（提示用户检查输入）
- 401：未认证（跳转登录）
- 403：无权限（显示无权限提示）
- 404：资源未找到（展示 404 或数据缺失弹窗）
- 500：服务器错误（显示通用错误提示并上报）


### Flutter 前端调用示例（使用 Dio）
- 建议在 `lib/services/api.dart` 中创建一个 Dio 实例并封装请求：

```dart
// 简化示例
import 'package:dio/dio.dart';

class Api {
  static final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api'));

  static void attachToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  static Future<Response> login(String username, String password) {
    return dio.post('/auth/login', data: { 'username': username, 'password': password });
  }

  static Future<Response> fetchDishes({int page = 1, int limit = 20, String kw = ''}) {
    return dio.get('/dishes', queryParameters: { 'page': page, 'limit': limit, 'kw': kw });
  }
}
```

调用后示例处理：
```dart
try {
  final r = await Api.fetchDishes(page: 1);
  if (r.data['ok'] == true) {
    final list = r.data['data'];
  } else {
    // 处理后端返回的错误结构
  }
} on DioError catch (e) {
  // 网络或服务器错误
}
```


## 页面映射（简要）
- 登录/注册：`/login`, `/register` —— 关联 `/api/auth/*`
- 首页：`/` —— 使用 `/api/categories`, `/api/dishes`
- 菜品详情：`/dish/:id` —— `/api/dishes/:id`, `/api/reviews/dish/:id`
- 购物车/结算：`/cart`, `/checkout` —— `/api/coupons/validate`, `/api/orders`, `/api/addresses/*`
- 订单详情：`/order/:id` —— `/api/orders/:id`, `/api/reviews/order/:id`
- 商家面板：`/merchant/*` —— 使用菜品管理 `/api/dishes` 与订单管理 `/api/admin/orders/:id/status`（或后端扩展）
- 管理员面板：`/admin/*` —— `/api/admin/*`


---

## 附录：后端模型字段快速参考（便于构造请求/显示字段）
- user: `id, username, phone, email, avatar, status, last_login_time, role, create_time`
- dish: `id, name, price, image, description, status, category_id, stock, sales, available_from, available_to, create_time`
- order: `id, user_id, total_price, coupon_id, discount_amount, status, create_time`
- address: `id, user_id, consignee, phone, detail, is_default`
- coupon: `id, code, discount, min_amount, start_time, end_time`
- review: `id, order_id, user_id, dish_id, score, content, create_time`


---

如果你愿意，我接下来会：
- 把每个接口配套的 `Dio` 请求封装函数自动生成到 `lib/services/api.dart`（包含类型注释与返回类型），或
- 继续把上述页面的文件级任务清单（每个页面需要的组件、provider 和预计工时）生成出来，便于你手动开发或分配任务。

选择一个我继续执行：`生成 API 函数` / `生成页面级任务清单` / `先停`。