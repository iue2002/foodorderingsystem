# 前端任务清单（逐页、组件与估时）

说明：此文档将帮助你手动开发前端。每个页面列出需要的组件、对应后端接口、Provider（状态）与预估工时（人天/小时按中等速度估计）。估时为参考，可根据团队调整。

---

高优先级（Sprint 1）

1) 登录 / 注册 / 授权 (Auth)
- 页面：`lib/pages/auth/login_page.dart`, `lib/pages/auth/register_page.dart`
- 组件：输入组件（`lib/widgets/common_input.dart`）、按钮（`lib/widgets/common_button.dart`）、toast/error 显示
- Provider：`lib/providers/auth_provider.dart`
- API：`POST /api/auth/login`, `POST /api/auth/register`, `GET /api/health`
- 功能：表单校验、登录后保存 JWT、全局拦截未授权路由、自动填充 demo 账号支持
- 估时：1.5 - 2 天

2) 首页（分类 + 菜品列表）
- 页面：`lib/pages/home/meituan_home.dart`, `lib/pages/home/dish_list_page.dart`
- 组件：分类横向条 (`CategoryTab`), 菜品卡片 `lib/widgets/dish_card.dart`, 搜索输入
- Provider：`lib/providers/dish_provider.dart`, `lib/providers/category_provider.dart`
- API：`GET /api/categories`, `GET /api/dishes`（分页/搜索）
- 功能：分页/无限滚动、按分类筛选、关键字搜索、卡片点击打开菜品详情
- 估时：2.5 天

3) 菜品详情 & 加入购物车
- 页面/弹窗：`lib/pages/dish/dish_detail.dart` 或弹窗组件
- 组件：图片轮播、小数目选择器、加入购物车动画/回执
- Provider：`lib/providers/cart_provider.dart`（已存在，需对接）
- API：`GET /api/dishes/:id`（并获取 `/api/reviews/dish/:id`）
- 功能：数量选择、规格（如存在）、加入本地 cart 状态（并可持久化）
- 估时：1 - 1.5 天

4) 购物车 & 结算（Checkout）
- 页面：`lib/pages/cart/cart_page.dart`, `lib/pages/checkout/checkout_page.dart`
- 组件：购物车列表、结算按钮、选择地址弹窗/页面、优惠码输入、价格明细
- Provider：`CartProvider`, `AddressProvider`（或在 `UserProvider` 中管理地址）
- API：`POST /api/orders`, `POST /api/coupons/validate`, `GET/POST/PUT/DELETE /api/addresses`
- 功能：校验优惠券、展示运费/折扣/总价（金额请以字符串处理或 Decimal lib）、下单并跳转订单详情
- 估时：2.5 - 3 天

5) 订单详情 & 订单历史
- 页面：`lib/pages/order/order_detail.dart`, `lib/pages/profile/orders_list.dart`
- 组件：订单条目、商品行、状态标签、评价入口
- API：`GET /api/orders/:id`, `GET /api/orders/user/:userId`, `POST /api/reviews`
- 功能：查看订单明细、申请评价（订单完成后）、复制订单信息
- 估时：1.5 天


中优先级（后续 Sprint）

6) 地址管理 / 个人中心
- 页面：`lib/pages/profile/addresses.dart`, `lib/pages/profile/profile.dart`
- API：`GET/POST/PUT/DELETE /api/addresses`
- 功能：增删改设默认地址、编辑个人信息（若后端支持）
- 估时：1.5 天

7) 商家面板（Merchant）
- 页面：`lib/pages/merchant/dashboard.dart`, `lib/pages/merchant/dishes.dart`, `lib/pages/merchant/orders.dart`
- 组件：表格/列表视图、菜品编辑表单、订单状态切换控件
- Provider：`MerchantProvider`（管理店铺范围数据）
- API：使用 admin/dishes 和 admin/orders（若后端需扩展商家路由则需与后端协调）
- 功能：展示店铺订单、按状态筛选、更新订单状态（调用 `/api/admin/orders/:id/status`）、管理菜品（CRUD）
- 估时：4 - 6 天（假设后端可复用 admin 接口），若需后端改造另行估算

8) 管理员面板（Admin）
- 页面：`lib/pages/admin/users.dart`, `lib/pages/admin/orders.dart`, `lib/pages/admin/stats.dart`
- 组件：图表（销量/营收）、用户列表（角色编辑）、订单管理
- API：`GET /api/admin/users`, `PUT /api/admin/users/:id/role`, `PUT /api/admin/dishes/:id/status`, `PUT /api/admin/orders/:id/status`, `GET /api/admin/stats/sales`, `GET /api/admin/stats/revenue`
- 功能：用户角色管理、全局订单管理、导出/筛选统计数据
- 估时：5 - 8 天（含图表集成）


UI/共享组件 / 技术任务

A) 组件库（通用）
- 文件：`lib/widgets/` 下创建或完善 `common_input.dart`, `common_button.dart`, `dish_card.dart`, `skeleton.dart`, `meituan_bottom_nav.dart`, `app_scaffold.dart`
- 功能：统一按钮/输入样式、loading skeleton、错误/空状态组件
- 估时：2 - 3 天（并行可拆分）

B) 响应式布局规范
- 在 `lib/theme.dart` 与 `lib/widgets/app_scaffold.dart` 中完善断点、字体 clamp 函数、容器策略（mobile-first）
- 断点： <=600 手机，600-1024 平板，>1024 桌面
- 估时：1 - 1.5 天

C) 状态管理与 Providers
- 必要 Providers：`AuthProvider`, `CartProvider`, `DishProvider`, `OrderProvider`, `MerchantProvider`, `AdminProvider`
- 功能：统一错误处理、加载状态、缓存 token、持久化购物车
- 估时：2 - 3 天（按模块并行）

D) API 封装
- 文件：`lib/services/api.dart`（已生成）
- 功能：统一 Dio 实例、token 注入、safeCall 封装
- 估时：0.5 天（已完成）

E) 本地存储
- 使用 `flutter_secure_storage` 存 JWT（建议），`SharedPreferences` 存轻量设置/购物车缓存
- 估时：0.5 天


测试/联调/部署
- 添加 `flutter analyze` 到开发流程
- 使用 `lib/services/api.dart` 直接联调后端：先在本地通过 `flutter run -d chrome` 调试
- 编写几条手动测试用例（登录、下单、商家改单、管理员查看统计）
- 估时：2 - 3 天合计


开发流程建议（分支与发布）
- 若你要求在当前分支直接开发，请明确：会在 `master` 上直接推进。若希望多人并行开发，建议按页面/模块创建 feature 分支（如 `feature/auth`，`feature/home`）并 PR 合并。


交付与验收标准（MVP）
- 用户能用手机号/用户名注册、登录
- 无需后台改动即可完成从浏览到下单的完整流程（首页 -> 加入购物车 -> 结算 -> 下单 -> 订单详情）
- 商家能登录并管理自己的菜品与订单（或由管理员模拟商家）
- 管理员能查看用户/订单并获取基本统计


附：每个页面建议的文件/位置清单（快速参考）
- Auth
  - `lib/pages/auth/login_page.dart`
  - `lib/pages/auth/register_page.dart`
  - `lib/providers/auth_provider.dart`
- Home / Dishes
  - `lib/pages/home/meituan_home.dart`
  - `lib/pages/home/dish_list_page.dart`
  - `lib/pages/dish/dish_detail.dart`
  - `lib/providers/dish_provider.dart`
- Cart / Checkout
  - `lib/pages/cart/cart_page.dart`
  - `lib/pages/checkout/checkout_page.dart`
  - `lib/providers/cart_provider.dart`
- Profile / Orders
  - `lib/pages/profile/profile.dart`
  - `lib/pages/profile/orders_list.dart`
  - `lib/pages/order/order_detail.dart`
  - `lib/providers/order_provider.dart`
- Merchant / Admin
  - `lib/pages/merchant/*`, `lib/pages/admin/*`

---

