const express = require('express');
const router = express.Router();
const { sequelize, Dish, Order, OrderDetail, OrderShop, User } = require('../models');
const auth = require('../middleware/auth');
const merchantOnly = require('../middleware/merchant');
const { deleteImage } = require('../utils/fileUtils');
const bcrypt = require('bcrypt');
const fs = require('fs');
const path = require('path');

// GET /api/merchant/dishes  -- list dishes belonging to current merchant
router.get('/dishes', auth, merchantOnly, async (req, res) => {
  try{
    const merchantId = req.user.id;
    const kw = (req.query.kw || '').trim();
    const categoryId = req.query.categoryId ? Number(req.query.categoryId) : null;
    const sortBy = req.query.sortBy || 'create_time';
    const sortOrder = (req.query.sortOrder || 'desc').toUpperCase();

    // 构建查询条件
    const where = { merchant_id: merchantId };
    const { Op } = require('sequelize');

    // 关键词搜索
    if (kw && kw.length > 0) {
      where[Op.or] = [
        { name: { [Op.like]: `%${kw}%` } },
        { description: { [Op.like]: `%${kw}%` } }
      ];
    }

    // 分类筛选
    if (categoryId !== null && !isNaN(categoryId)) {
      where.category_id = categoryId;
    }

    // 验证排序字段
    const validSortFields = ['create_time', 'sales', 'stock', 'price'];
    const sortField = validSortFields.includes(sortBy) ? sortBy : 'create_time';

    // 验证排序方向
    const validSortOrders = ['ASC', 'DESC'];
    const sortDirection = validSortOrders.includes(sortOrder) ? sortOrder : 'DESC';

    // 构建排序规则 - 数据库处理排序
    const order = [[sortField, sortDirection]];

    const rows = await Dish.findAll({
      where,
      order
    });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('merchant list dishes error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/merchant/dishes  create dish under merchant
router.post('/dishes', auth, merchantOnly, async (req, res) => {
  try{
    const merchantId = req.user.id;
    const { name, price, image, description, status, category_id, stock } = req.body;
    if(!name || price === undefined) return res.status(400).json({ error: 'name and price required' });

    let imagePath = image;

    // 处理 base64 图片（转文件）
    if (image && image.startsWith('data:image/')) {
      const matches = image.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
      if (matches && matches.length === 3) {
        const mimeType = matches[1];
        const base64Data = matches[2];
        const buffer = Buffer.from(base64Data, 'base64');

        // 确定文件扩展名
        const extMap = {
          'image/jpeg': '.jpg',
          'image/jpg': '.jpg',
          'image/png': '.png',
          'image/gif': '.gif',
          'image/webp': '.webp'
        };
        const ext = extMap[mimeType] || '.jpg';

        // 创建上传目录
        const uploadDir = path.join(__dirname, '../uploads/dishes');
        if (!fs.existsSync(uploadDir)) {
          fs.mkdirSync(uploadDir, { recursive: true });
        }

        // 生成唯一文件名
        const filename = Date.now() + '-' + Math.round(Math.random() * 1E9) + ext;
        const filePath = path.join(uploadDir, filename);

        // 保存文件
        fs.writeFileSync(filePath, buffer);
        imagePath = `/uploads/dishes/${filename}`;
        console.log('New dish image saved to file:', imagePath);
      }
    }

    // 尝试找到商家对应的店铺，将 dish 关联到 shop
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: merchantId } });
    const shopId = shop ? shop.id : null;
    const d = await Dish.create({ name, price, image: imagePath, description, status, category_id, stock, merchant_id: merchantId, shop_id: shopId });
    return res.json({ ok: true, id: d.id });
  }catch(e){
    console.error('merchant create dish error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/dishes/:id  update dish if belongs to merchant
router.put('/dishes/:id', auth, merchantOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const d = await Dish.findByPk(id);
    if(!d) return res.status(404).json({ error: 'not found' });
    const merchantId = req.user.id;
    if(d.merchant_id !== merchantId && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });

    // 处理图片更新（base64 转 文件）
    if (req.body.image && req.body.image.startsWith('data:image/')) {
      // 删除旧图片
      if (d.image && !d.image.startsWith('data:')) {
        deleteImage(d.image);
      }

      // 解析 base64 数据
      const matches = req.body.image.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
      if (matches && matches.length === 3) {
        const mimeType = matches[1];
        const base64Data = matches[2];
        const buffer = Buffer.from(base64Data, 'base64');

        // 确定文件扩展名
        const extMap = {
          'image/jpeg': '.jpg',
          'image/jpg': '.jpg',
          'image/png': '.png',
          'image/gif': '.gif',
          'image/webp': '.webp'
        };
        const ext = extMap[mimeType] || '.jpg';

        // 创建上传目录
        const uploadDir = path.join(__dirname, '../uploads/dishes');
        if (!fs.existsSync(uploadDir)) {
          fs.mkdirSync(uploadDir, { recursive: true });
        }

        // 生成唯一文件名
        const filename = Date.now() + '-' + Math.round(Math.random() * 1E9) + ext;
        const filePath = path.join(uploadDir, filename);

        // 保存文件
        fs.writeFileSync(filePath, buffer);

        // 更新图片路径
        req.body.image = `/uploads/dishes/${filename}`;
        console.log('Dish image saved to file:', req.body.image);
      }
    }

    // 防止商家通过请求修改 merchant_id/shop_id
    const toUpdate = { ...req.body };
    delete toUpdate.merchant_id;
    delete toUpdate.shop_id;
    await d.update(toUpdate);
    return res.json({ ok: true });
  }catch(e){
    console.error('merchant update dish error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/merchant/dishes/:id
router.delete('/dishes/:id', auth, merchantOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const d = await Dish.findByPk(id);
    if(!d) return res.status(404).json({ error: 'not found' });
    const merchantId = req.user.id;
    if(d.merchant_id !== merchantId && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    
    // 删除菜品前，先删除关联的图片
    if (d.image) {
      deleteImage(d.image);
    }
    
    await d.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('merchant delete dish error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/merchant/orders  -- list per-merchant order_shop entries (with order data)
router.get('/orders', auth, merchantOnly, async (req, res) => {
  try {
    const merchantId = req.user.id;
    const { status } = req.query; // 支持按状态筛选

    // 查询该商家的订单（包含店铺信息）
    const { Order, OrderDetail, Dish, Shop, User, Address } = require('../models');

    const whereCondition = { merchant_id: merchantId };
    if (status) {
      whereCondition.status = status;
    }

    const orders = await Order.findAll({
      where: whereCondition,
      order: [['create_time', 'DESC']],
      include: [
        {
          model: OrderDetail,
          as: 'items',
          include: [
            {
              model: Dish,
              include: [
                { model: Shop }
              ]
            }
          ]
        },
        {
          model: User,
          as: 'user',
          attributes: ['id', 'username', 'phone', 'email']
        },
        {
          model: Address,
          as: 'address'
        }
      ]
    });

    return res.json({ ok: true, data: orders });
  } catch (err) {
    console.error('get merchant orders error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/orders/:id/status -- update per-merchant order_shop status
router.put('/orders/:id/status', auth, merchantOnly, async (req, res) => {
  try{
    const orderId = Number(req.params.id);
    const { status } = req.body;
    const allowed = ['pending','processing','finished','cancelled'];
    if(!allowed.includes(status)) return res.status(400).json({ error: 'invalid status' });

    const merchantId = req.user.id;
    const shop = await OrderShop.findOne({ where: { order_id: orderId, merchant_id: merchantId } });
    if(!shop) return res.status(403).json({ error: 'forbidden' });

    shop.status = status;
    await shop.save();

    // if all merchants finished, mark overall order finished
    if(status === 'finished'){
      const others = await OrderShop.findAll({ where: { order_id: orderId } });
      const allFinished = others.length > 0 && others.every(s => s.status === 'finished');
      if(allFinished){
        const OrderModel = require('../models').Order;
        const order = await OrderModel.findByPk(orderId);
        if(order){
          order.status = 'finished';
          await order.save();
        }
      }
    }

    return res.json({ ok: true });
  }catch(e){
    console.error('merchant update order status error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// ========== 店铺信息接口 ==========
// GET /api/merchant/shop  获取当前商家店铺
router.get('/shop', auth, merchantOnly, async (req, res) => {
  try {
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) return res.json({ ok: true, data: null });
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant get shop error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/shop  更新当前商家店铺
router.put('/shop', auth, merchantOnly, async (req, res) => {
  try {
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) {
      // create if not exists
      let imagePath = req.body.image;

      // 处理 base64 图片（转文件）
      if (imagePath && imagePath.startsWith('data:image/')) {
        const matches = imagePath.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
        if (matches && matches.length === 3) {
          const mimeType = matches[1];
          const base64Data = matches[2];
          const buffer = Buffer.from(base64Data, 'base64');

          // 确定文件扩展名
          const extMap = {
            'image/jpeg': '.jpg',
            'image/jpg': '.jpg',
            'image/png': '.png',
            'image/gif': '.gif',
            'image/webp': '.webp'
          };
          const ext = extMap[mimeType] || '.jpg';

          // 创建上传目录
          const uploadDir = path.join(__dirname, '../uploads/shops');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }

          // 生成唯一文件名
          const filename = Date.now() + '-' + Math.round(Math.random() * 1E9) + ext;
          const filePath = path.join(uploadDir, filename);

          // 保存文件
          fs.writeFileSync(filePath, buffer);
          imagePath = `/uploads/shops/${filename}`;
          console.log('Shop image saved to file:', imagePath);
        }
      }

      const s = await Shop.create({ merchant_id: req.user.id, name: req.body.name || '', description: req.body.description || '', image: imagePath, status: 'active' });
      return res.json({ ok: true, data: s });
    }

    // 更新现有店铺
    const toUpdate = {};
    ['name', 'description', 'status'].forEach((k) => {
      if (req.body[k] !== undefined) toUpdate[k] = req.body[k];
    });

    // 处理图片更新
    if (req.body.image !== undefined) {
      if (req.body.image && req.body.image.startsWith('data:image/')) {
        // 删除旧图片
        if (shop.image && !shop.image.startsWith('data:')) {
          deleteImage(shop.image);
        }

        // 解析 base64 数据
        const matches = req.body.image.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
        if (matches && matches.length === 3) {
          const mimeType = matches[1];
          const base64Data = matches[2];
          const buffer = Buffer.from(base64Data, 'base64');

          // 确定文件扩展名
          const extMap = {
            'image/jpeg': '.jpg',
            'image/jpg': '.jpg',
            'image/png': '.png',
            'image/gif': '.gif',
            'image/webp': '.webp'
          };
          const ext = extMap[mimeType] || '.jpg';

          // 创建上传目录
          const uploadDir = path.join(__dirname, '../uploads/shops');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }

          // 生成唯一文件名
          const filename = Date.now() + '-' + Math.round(Math.random() * 1E9) + ext;
          const filePath = path.join(uploadDir, filename);

          // 保存文件
          fs.writeFileSync(filePath, buffer);
          toUpdate.image = `/uploads/shops/${filename}`;
          console.log('Shop image saved to file:', toUpdate.image);
        }
      } else if (req.body.image === null) {
        // 清空图片
        if (shop.image && !shop.image.startsWith('data:')) {
          deleteImage(shop.image);
        }
        toUpdate.image = null;
      }
    }

    await shop.update(toUpdate);
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant update shop error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/shop/status 切换店铺营业状态
router.put('/shop/status', auth, merchantOnly, async (req, res) => {
  try {
    const { status } = req.body;
    const allowed = ['active', 'closed'];
    if (!allowed.includes(status)) {
      return res.status(400).json({ ok: false, message: 'invalid status' });
    }
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) {
      return res.status(404).json({ ok: false, message: 'shop not found' });
    }
    shop.status = status;
    await shop.save();
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant toggle shop status error', e);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

// POST /api/merchant/shop/upload-base64  将 base64 图片保存到 shop.image
router.post('/shop/upload-base64', auth, merchantOnly, async (req, res) => {
  try{
    const { imageBase64 } = req.body;
    if(!imageBase64) return res.status(400).json({ error: 'imageBase64 required' });
    const Shop = require('../models').Shop;
    let shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if(!shop){
      shop = await Shop.create({ merchant_id: req.user.id, name: '', description: '', image: imageBase64, status: 'active' });
    } else {
      shop.image = imageBase64;
      await shop.save();
    }
    return res.json({ ok: true, data: { id: shop.id } });
  }catch(e){
    console.error('merchant upload base64 error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// ========== 商家用户信息接口 ==========
// GET /api/merchant/me  获取当前商家用户信息（用户头像、用户名、手机号、邮箱）
router.get('/me', auth, merchantOnly, async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: ['id', 'username', 'phone', 'email', 'avatar', 'role', 'status']
    });
    if (!user) return res.status(404).json({ ok: false, message: 'user not found' });
    return res.json({ ok: true, data: user });
  } catch (e) {
    console.error('merchant get me error', e);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

// PUT /api/merchant/me  更新当前商家用户信息
router.put('/me', auth, merchantOnly, async (req, res) => {
  try {
    console.log('PUT /api/merchant/me - req.body:', JSON.stringify(req.body));
    const user = await User.findByPk(req.user.id);
    if (!user) {
      console.log('User not found');
      return res.status(404).json({ ok: false, message: 'user not found' });
    }

    const { avatar, phone, email } = req.body;
    console.log('Fields to update:', { avatar: avatar ? 'present' : 'null', phone, email });

    // 更新手机号和邮箱
    if (phone !== undefined) {
      user.phone = phone;
      console.log('Updated phone:', phone);
    }
    if (email !== undefined) {
      user.email = email;
      console.log('Updated email:', email);
    }

    // 处理头像上传（base64 转 文件）
    if (avatar && avatar.startsWith('data:image/')) {
      // 删除旧头像文件
      if (user.avatar && !user.avatar.startsWith('data:')) {
        deleteImage(user.avatar);
      }

      // 解析 base64 数据
      const matches = avatar.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
      if (!matches || matches.length !== 3) {
        return res.status(400).json({ ok: false, message: 'Invalid image data' });
      }

      const mimeType = matches[1];
      const base64Data = matches[2];
      const buffer = Buffer.from(base64Data, 'base64');

      // 确定文件扩展名
      const extMap = {
        'image/jpeg': '.jpg',
        'image/jpg': '.jpg',
        'image/png': '.png',
        'image/gif': '.gif',
        'image/webp': '.webp'
      };
      const ext = extMap[mimeType] || '.jpg';

      // 创建上传目录
      const uploadDir = path.join(__dirname, '../uploads/avatars');
      if (!fs.existsSync(uploadDir)) {
        fs.mkdirSync(uploadDir, { recursive: true });
      }

      // 生成唯一文件名
      const filename = Date.now() + '-' + Math.round(Math.random() * 1E9) + ext;
      const filePath = path.join(uploadDir, filename);

      // 保存文件
      fs.writeFileSync(filePath, buffer);

      // 更新数据库中的路径
      user.avatar = `/uploads/avatars/${filename}`;
      console.log('Avatar saved to file:', user.avatar);
    }

    await user.save();
    console.log('User saved successfully');
    return res.json({ ok: true, data: user });
  } catch (e) {
    console.error('merchant update me error', e);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

// POST /api/merchant/change-password  商家修改密码
router.post('/change-password', auth, merchantOnly, async (req, res) => {
  try {
    const { oldPassword, newPassword } = req.body;
    if (!oldPassword || !newPassword) {
      return res.status(400).json({ ok: false, message: 'oldPassword and newPassword required' });
    }

    const user = await User.findByPk(req.user.id);
    if (!user) return res.status(404).json({ ok: false, message: 'user not found' });

    // 验证旧密码
    const match = await bcrypt.compare(oldPassword, user.password);
    if (!match) {
      return res.status(400).json({ ok: false, message: '旧密码错误' });
    }

    // 加密新密码
    const hash = await bcrypt.hash(newPassword, 10);
    user.password = hash;
    await user.save();

    return res.json({ ok: true, message: '密码修改成功' });
  } catch (e) {
    console.error('merchant change password error', e);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

module.exports = router;
