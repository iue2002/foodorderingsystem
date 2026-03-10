# 基于Flutter的食物点餐系统 🍔

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-18+-339933?logo=node.js&logoColor=white)](https://nodejs.org)
[![License](https://img.shields.io/badge/License-ISC-blue.svg)](LICENSE)

一套完整的跨平台食物点餐系统，采用前后端分离架构，支持Android、iOS、Web多端运行。系统包含用户端、商家端、管理员端三个角色，实现了菜品浏览、在线点餐、订单管理、菜品上架、数据分析等核心功能。

## ✨ 项目特性

- 🌐 **跨平台支持**：基于Flutter框架，一次编写即可在Android、iOS、Web、Windows、macOS多平台运行
- 🎨 **Material Design设计**：遵循Google Material Design设计规范，界面美观、交互流畅
- 🔐 **多角色权限**：用户、商家、管理员三端独立应用，权限分级管理
- 📱 **移动端优先**：针对移动设备优化，支持触摸操作、手势导航
- 🚀 **高性能架构**：Node.js非阻塞I/O + MySQL数据库，支持高并发访问
- 🖼️ **图片处理**：支持图片裁剪、压缩、base64上传，兼容Web和移动端
- 🔧 **配置灵活**：集中式IP配置管理，支持动态切换网络环境

## 🛠 技术栈

### 前端
- **框架**：Flutter 3.0+
- **语言**：Dart
- **状态管理**：Provider
- **路由**：go_router
- **网络请求**：Dio
- **图片缓存**：cached_network_image
- **图片选择**：image_picker
- **图片裁剪**：image_cropper

### 后端
- **运行时**：Node.js 18+
- **Web框架**：Express
- **数据库**：MySQL 8.0
- **ORM**：Sequelize
- **认证**：JWT (jsonwebtoken)
- **文件上传**：Multer
- **跨域处理**：CORS

### 开发工具
- **版本控制**：Git
- **包管理**：npm (后端), pub (前端)

## 📱 功能模块

### 用户端
- 👤 **用户认证**：注册、登录、退出登录
- 🍴 **菜品浏览**：按分类查看菜品，支持搜索、排序、筛选
- 🛒 **购物车管理**：添加菜品、修改数量、计算总价
- 📦 **订单提交**：选择收货地址、在线支付、生成订单
- 📋 **订单管理**：查看订单状态、订单详情、取消订单
- 👍 **用户评价**：对订单进行星级评价和文字评价
- 📍 **地址管理**：添加、编辑、删除收货地址
- 🎨 **个人中心**：修改头像、编辑个人信息、修改手机号、邮箱

### 商家端
- 🍽️ **菜品管理**：新增菜品、编辑菜品、下架菜品、库存管理
- 📸 **图片上传**：支持裁剪、压缩、上传菜品图片
- 📊 **订单处理**：查看新订单、确认接单、完成订单、订单统计
- 💰 **数据统计**：销量统计、收入分析、菜品排行、订单趋势
- 🏪 **店铺管理**：编辑店铺名称、描述、上传店铺图片

### 管理员端
- 👥 **用户管理**：查看用户列表、封禁违规用户
- 🏢 **商家审核**：审核商家注册申请、审核店铺信息
- 📈 **数据统计**：平台总用户数、订单总量、交易额统计
- 📂 **分类管理**：添加、编辑、删除菜品分类
- ⚙️ **系统配置**：配置系统参数、管理全局设置

## 🚀 快速开始

### 环境要求

- Flutter SDK 3.0+
- Dart 3.0+
- Node.js 18+
- MySQL 8.0+
- npm 或 yarn

### 安装步骤

#### 1. 克隆项目

```bash
git clone https://github.com/yourusername/food-ordering-system.git
cd food-ordering-system
```

#### 2. 后端安装与启动

```bash
# 进入后端目录
cd server

# 安装依赖
npm install

# 创建.env文件，配置数据库信息
echo "DB_HOST=localhost" > .env
echo "DB_USER=root" >> .env
echo "DB_PASSWORD=your_password" >> .env
echo "DB_NAME=food_ordering" >> .env
echo "JWT_SECRET=your_jwt_secret" >> .env
echo "PORT=3000" >> .env

# 创建数据库（需要在MySQL中执行）
mysql -u root -p < database/schema.sql

# 启动后端服务
node index.js
```

后端服务将在 `http://localhost:3000` 启动

#### 3. 前端安装与启动

```bash
# 返回项目根目录
cd ..

# 安装Flutter依赖
flutter pub get

# 运行Web应用
flutter run -d edge

# 运行Android应用
flutter run -d chrome

# 运行iOS应用（需要Mac电脑）
flutter run -d ios
```

### IP配置

如果需要在移动端连接后端，请修改 `lib/config/app_config.dart`：

```dart
class AppConfig {
  // 修改为你的电脑局域网IP地址
  static String localIp = '192.168.1.11';
  
  static const int backendPort = 3000;
}
```

查看局域网IP的方法：
- **Windows**：打开命令行，输入 `ipconfig`，查看IPv4地址
- **macOS/Linux**：打开终端，输入 `ifconfig` 或 `ip addr`

## 📁 项目结构

```
food-ordering-system/
├── lib/                    # Flutter前端代码
│   ├── config/              # 配置文件
│   ├── models/              # 数据模型
│   ├── pages/              # 页面
│   │   ├── auth/          # 认证页面（登录、注册）
│   │   ├── user/          # 用户端页面
│   │   ├── merchant/       # 商家端页面
│   │   └── admin/         # 管理员端页面
│   ├── providers/           # 状态管理
│   ├── services/           # 网络服务
│   ├── theme.dart          # 主题配置
│   └── main.dart           # 应用入口
├── server/                 # Node.js后端代码
│   ├── routes/             # 路由模块
│   ├── middleware/         # 中间件
│   ├── models/             # 数据模型（Sequelize）
│   ├── uploads/            # 文件上传目录
│   ├── index.js           # 服务器入口
│   └── package.json       # 依赖配置
└── README.md              # 项目说明文档
```

## 🔑 核心功能说明

### 图片上传处理

系统采用base64编码方式上传图片，有效解决Web和移动端的兼容性问题。

**流程**：
1. 用户选择图片（移动端可裁剪）
2. 前端将图片转换为base64字符串
3. 后端接收base64数据，直接存储到数据库
4. 前端使用AdaptiveImage组件自动识别并显示

**优势**：
- 避免文件上传接口的跨平台兼容问题
- 减少服务器文件存储管理
- 数据迁移方便

### 动态IP配置

通过AppConfig类集中管理网络配置，支持动态切换网络环境：

```dart
// Web环境自动使用localhost
AppConfig.getBackendUrl(true);  // http://localhost:3000

// 移动端使用局域网IP
AppConfig.getBackendUrl(false); // http://192.168.1.11:3000
```

### 路由管理

使用go_router进行页面导航，支持深层链接和状态管理：

```dart
// 定义路由
GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomePage()),
    GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(path: '/user/home', builder: (context, state) => UserHomePage()),
  ],
)
```

## 🤝 贡献指南

欢迎提交Issue和Pull Request来帮助改进项目。

1. Fork本仓库
2. 创建你的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交你的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启一个Pull Request

## 📄 许可证

本项目采用 ISC 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 👨‍💻 作者

**作者**：[你的名字]
**学校**：河北大学
**专业**：计算机科学与技术

## 🙏 致谢

感谢Flutter、Node.js、MySQL开源社区提供的优秀工具和文档。

## 📞 联系方式

- 邮箱：your.email@example.com
- GitHub：[你的GitHub主页](https://github.com/yourusername)
- 个人博客：[你的博客链接](https://yourblog.com)

---

如果这个项目对你有帮助，请给一个⭐️ Star支持一下！

# foodorderingsystem
