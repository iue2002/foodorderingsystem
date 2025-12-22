# Server

Node.js + Express 后端骨架

快速启动：

1. 进入 server 目录

```bash
cd server
```

2. 安装依赖

```bash
npm install
```

3. 复制 .env.example 为 .env 并填入数据库连接信息

```bash
cp .env.example .env
# 编辑 .env
```

4. 启动（开发）

```bash
npx nodemon index.js
```

健康检查接口： GET /api/health
