const express = require('express');
const router = express.Router();
const { Order, OrderDetail, Dish, User, Shop, sequelize } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');
const { Op } = require('sequelize');

// GET /api/admin/orders - 获取所有订单列表
router.get('/orders', auth, adminOnly, async (req, res) => {
  try{
    const { page = 1, limit = 20, status, userId, merchantId, shopId } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);
    
    const where = {};
    if(status) where.status = status;
    if(userId) where.user_id = parseInt(userId);
    if(merchantId) where.merchant_id = parseInt(merchantId);
    if(shopId) where.shop_id = parseInt(shopId);

    const { count, rows } = await Order.findAndCountAll({
      where,
      include: [
        {
          model: OrderDetail,
          as: 'items',
          include: [{ model: Dish }]
        },
        {
          model: User,
          as: 'user',
          attributes: ['id', 'username', 'phone', 'email'],
          required: true
        },
        {
          model: Shop,
          as: 'shop',
          attributes: ['id', 'name'],
          required: false
        }
      ],
      order: [['create_time', 'DESC']],
      limit: parseInt(limit),
      offset: offset
    });

    return res.json({ 
      ok: true, 
      data: rows, 
      total: count,
      page: parseInt(page),
      limit: parseInt(limit)
    });
  }catch(e){
    console.error('admin list orders error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/admin/orders/:id/status  -- body { status: 'paid' }
router.put('/orders/:id/status', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const { status } = req.body;
    if(!['pending','paid','finished','cancelled'].includes(status)) return res.status(400).json({ error: 'invalid status' });
    const order = await Order.findByPk(id);
    if(!order) return res.status(404).json({ error: 'order not found' });
    order.status = status;
    await order.save();
    return res.json({ ok: true });
  }catch(e){
    console.error('admin update order status error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/admin/stats/sales?from=YYYY-MM-DD&to=YYYY-MM-DD&top=10
router.get('/stats/sales', auth, adminOnly, async (req, res) => {
  try{
    const from = req.query.from ? new Date(req.query.from) : new Date(0);
    const to = req.query.to ? new Date(req.query.to) : new Date();
    const topN = parseInt(req.query.top, 10) || 10;

    // Sum quantity per dish for orders in range and status in ['paid','finished']
    const rows = await sequelize.query(
      `SELECT od.dish_id as dishId, d.name as dishName, SUM(od.quantity) as totalQuantity, SUM(od.quantity*od.price) as totalAmount
       FROM order_detail od
       JOIN orders o ON o.id = od.order_id
       JOIN dish d ON d.id = od.dish_id
       WHERE o.create_time BETWEEN :from AND :to AND o.status IN ('paid','finished')
       GROUP BY od.dish_id, d.name
       ORDER BY totalQuantity DESC
       LIMIT :limit`,
      {
        replacements: { from: from.toISOString().slice(0,19).replace('T',' '), to: to.toISOString().slice(0,19).replace('T',' '), limit: topN },
        type: sequelize.QueryTypes.SELECT
      }
    );

    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('admin stats error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/admin/dishes/:id/status  -- body { status: 0|1 }
router.put('/dishes/:id/status', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const status = Number(req.body.status);
    if (![0,1].includes(status)) return res.status(400).json({ error: 'invalid status' });
    const dish = await Dish.findByPk(id);
    if(!dish) return res.status(404).json({ error: 'dish not found' });
    dish.status = status;
    await dish.save();
    return res.json({ ok: true });
  }catch(e){
    console.error('admin update dish status error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/admin/users
router.get('/users', auth, adminOnly, async (req, res) => {
  try{
    const { User } = require('../models');
    const users = await User.findAll({ attributes: ['id','username','phone','role','create_time'], order: [['id','ASC']] });
    return res.json({ ok: true, users });
  }catch(e){
    console.error('admin list users error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/admin/users/:id  获取单个用户详情
router.get('/users/:id', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const { User } = require('../models');
    const user = await User.findByPk(uid, { attributes: ['id','username','phone','email','avatar','role','status','create_time','last_login_time'] });
    if(!user) return res.status(404).json({ error: 'user not found' });
    return res.json({ ok: true, data: user });
  }catch(e){
    console.error('admin get user detail error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/admin/users/:id  更新用户信息（admin 权限）
router.put('/users/:id', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const { User } = require('../models');
    const user = await User.findByPk(uid);
    if(!user) return res.status(404).json({ error: 'user not found' });
    // 允许更新字段：username, phone, email, role, status, avatar
    const toUpdate = {};
    ['username','phone','email','role','status','avatar'].forEach(k => {
      if (req.body[k] !== undefined) toUpdate[k] = req.body[k];
    });
    await user.update(toUpdate);
    return res.json({ ok: true });
  }catch(e){
    console.error('admin update user error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/admin/users/:id  删除用户
router.delete('/users/:id', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const { User } = require('../models');
    const user = await User.findByPk(uid);
    if(!user) return res.status(404).json({ error: 'user not found' });
    await user.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('admin delete user error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/admin/users/:id/refund  管理员为用户退款（在订单层面） body: { orderId, reason }
router.post('/users/:id/refund', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const orderId = Number(req.body.orderId);
    const reason = req.body.reason || '';
    const { Order, Log } = require('../models');
    const order = await Order.findByPk(orderId);
    if(!order) return res.status(404).json({ error: 'order not found' });
    if(order.user_id !== uid) return res.status(400).json({ error: 'order does not belong to user' });
    // 简单处理：将订单状态设为 cancelled，记录日志
    order.status = 'cancelled';
    await order.save();
    await Log.create({ user_id: req.user.id, action: 'admin_refund', target_type: 'order', target_id: orderId, detail: JSON.stringify({ reason, amount: order.total_price }) });
    return res.json({ ok: true });
  }catch(e){
    console.error('admin refund error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/admin/users/:id/change_password  管理员为用户重置密码（body: { password })
router.post('/users/:id/change_password', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const { password } = req.body;
    if(!password) return res.status(400).json({ error: 'password required' });
    const bcrypt = require('bcrypt');
    const { User } = require('../models');
    const user = await User.findByPk(uid);
    if(!user) return res.status(404).json({ error: 'user not found' });
    const hash = await bcrypt.hash(password, 10);
    user.password = hash;
    await user.save();
    await require('../models').Log.create({ user_id: req.user.id, action: 'admin_change_password', target_type: 'user', target_id: uid, detail: '' });
    return res.json({ ok: true });
  }catch(e){
    console.error('admin change password error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/admin/users/:id/role  -- body { role: 'admin'|'customer' }
router.put('/users/:id/role', auth, adminOnly, async (req, res) => {
  try{
    const uid = Number(req.params.id);
    const { role } = req.body;
    if (!['admin','customer'].includes(role)) return res.status(400).json({ error: 'invalid role' });
    const { User } = require('../models');
    const user = await User.findByPk(uid);
    if(!user) return res.status(404).json({ error: 'user not found' });
    user.role = role;
    await user.save();
    return res.json({ ok: true });
  }catch(e){
    console.error('admin change user role error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/admin/stats/revenue?from=YYYY-MM-DD&to=YYYY-MM-DD
router.get('/stats/revenue', auth, adminOnly, async (req, res) => {
  try{
    const from = req.query.from ? new Date(req.query.from) : new Date(0);
    const to = req.query.to ? new Date(req.query.to) : new Date();
    const rows = await sequelize.query(
      `SELECT DATE(o.create_time) as day, SUM(o.total_price) as revenue, COUNT(o.id) as ordersCount
       FROM orders o
       WHERE o.create_time BETWEEN :from AND :to AND o.status IN ('paid','finished')
       GROUP BY DATE(o.create_time)
       ORDER BY day ASC`,
      { replacements: { from: from.toISOString().slice(0,19).replace('T',' '), to: to.toISOString().slice(0,19).replace('T',' ') }, type: sequelize.QueryTypes.SELECT }
    );
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('admin revenue error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;

// GET /api/admin/order_shops  -- debug: list OrderShop rows (admin only)
router.get('/order_shops', auth, adminOnly, async (req, res) => {
  console.log('admin order_shops called', req.query);
  try{
    const { OrderShop, Order, User } = require('../models');
    const where = {};
    if(req.query.order_id) where.order_id = Number(req.query.order_id);
    if(req.query.merchant_id) where.merchant_id = Number(req.query.merchant_id);
    if(req.query.status) where.status = req.query.status;

    const rows = await OrderShop.findAll({ where, include: [ { model: Order }, { model: User, as: 'merchant', attributes: ['id','username'] } ], order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('admin list order_shops error', e && e.stack ? e.stack : e);
    return res.status(500).json({ error: 'server error', detail: e && e.message ? e.message : String(e) });
  }
});

// ========== 商家申请审核相关 ==========
// GET /api/admin/merchants/pending  列出待审核的商家申请
router.get('/merchants/pending', auth, adminOnly, async (req, res) => {
  try {
    const { User, Shop } = require('../models');
    // 假定申请商家是用户注册后 role='merchant' 且 status='pending'
    const rows = await User.findAll({ where: { role: 'merchant', status: 'pending' }, attributes: ['id','username','phone','email','role','status','create_time'] , include: [{ model: Shop }], order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  } catch (e) {
    console.error('admin list pending merchants error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/admin/merchants/:id/approve  审核通过
router.post('/merchants/:id/approve', auth, adminOnly, async (req, res) => {
  try {
    const uid = Number(req.params.id);
    const { User, Shop } = require('../models');
    const user = await User.findByPk(uid);
    if (!user) return res.status(404).json({ error: 'user not found' });
    // 将用户状态置为 active，确保 role 为 merchant
    user.status = 'active';
    user.role = 'merchant';
    await user.save();
    // 同步激活商家店铺（如果存在）
    const shop = await Shop.findOne({ where: { merchant_id: uid } });
    if (shop) {
      shop.status = 'active';
      await shop.save();
    }
    return res.json({ ok: true });
  } catch (e) {
    console.error('admin approve merchant error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/admin/merchants/:id/reject  拒绝申请（可选 reason）
router.post('/merchants/:id/reject', auth, adminOnly, async (req, res) => {
  try {
    const uid = Number(req.params.id);
    const { reason } = req.body;
    const { User, Shop, Log } = require('../models');
    const user = await User.findByPk(uid);
    if (!user) return res.status(404).json({ error: 'user not found' });
    // 将角色恢复为 customer，并将 status 设为 locked
    user.role = 'customer';
    user.status = 'locked';
    await user.save();
    // 标记店铺为拒绝（若存在）
    const shop = await Shop.findOne({ where: { merchant_id: uid } });
    if (shop) {
      shop.status = 'rejected';
      await shop.save();
    }
    // 记录拒绝原因到日志（如果传入）
    if (reason) {
      await Log.create({ user_id: req.user.id, action: 'merchant_reject', target_type: 'user', target_id: uid, detail: JSON.stringify({ reason }) });
    }
    return res.json({ ok: true });
  } catch (e) {
    console.error('admin reject merchant error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

