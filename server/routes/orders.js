const express = require('express');
const router = express.Router();
const { sequelize, Order, OrderDetail, Dish, OrderShop } = require('../models');
const auth = require('../middleware/auth');

// POST /api/orders
router.post('/', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const { items, couponCode } = req.body; // [{dishId, quantity}], couponCode optional
    if (!items || !Array.isArray(items) || items.length === 0) return res.status(400).json({ error: 'items required' });

    // fetch dishes
    const dishIds = items.map(i => i.dishId);
    const dishes = await Dish.findAll({ where: { id: dishIds } });
    if (dishes.length !== dishIds.length) return res.status(400).json({ error: 'some dish not found' });

    // calculate total
    const dishMap = {};
    dishes.forEach(d => { dishMap[d.id] = d; });
    let total = 0;
    const details = [];
    for (const it of items) {
      const d = dishMap[it.dishId];
      const qty = Number(it.quantity) || 0;
      if (qty <= 0) return res.status(400).json({ error: 'invalid quantity' });
      const price = Number(d.price);
      total += price * qty;
      details.push({ dish_id: it.dishId, quantity: qty, price });
    }

    // coupon handling (optional)
    let coupon = null;
    let discount = 0;
    if (couponCode) {
      const { Coupon } = require('../models');
      coupon = await Coupon.findOne({ where: { code: couponCode } });
      if (!coupon) return res.status(400).json({ error: 'invalid coupon' });
      // check min amount
      const min = Number(coupon.min_amount || 0);
      const now = new Date();
      if (Number(total) < min) return res.status(400).json({ error: 'coupon min amount not met' });
      if (coupon.start_time && new Date(coupon.start_time) > now) return res.status(400).json({ error: 'coupon not active yet' });
      if (coupon.end_time && new Date(coupon.end_time) < now) return res.status(400).json({ error: 'coupon expired' });
      discount = Number(coupon.discount) || 0;
      if (discount > total) discount = total;
    }

    // transaction: create order, details, per-merchant order_shop entries and coupon_usage if applicable
    const result = await sequelize.transaction(async (t) => {
      const finalTotal = Number(total) - Number(discount || 0);

      // 确定订单所属的店铺和商家（假设所有菜品来自同一店铺）
      const firstDish = dishes[0];
      const shopId = firstDish.shop_id || null;
      const merchantId = firstDish.merchant_id || null;

      const order = await Order.create({
        user_id: userId,
        shop_id: shopId,
        merchant_id: merchantId,
        total_price: finalTotal,
        coupon_id: coupon ? coupon.id : null,
        discount_amount: discount
      }, { transaction: t });

      for (const det of details) {
        await OrderDetail.create({ order_id: order.id, dish_id: det.dish_id, quantity: det.quantity, price: det.price }, { transaction: t });
      }

      // create per-merchant order_shop rows so each merchant has independent status
      const merchantIds = new Set();
      dishes.forEach(d => { if (d.merchant_id) merchantIds.add(d.merchant_id); });
      for (const mid of Array.from(merchantIds)) {
        await OrderShop.create({ order_id: order.id, merchant_id: mid, status: 'pending' }, { transaction: t });
      }

      if (coupon) {
        const { CouponUsage } = require('../models');
        await CouponUsage.create({ coupon_id: coupon.id, user_id: userId, order_id: order.id, amount_saved: discount }, { transaction: t });
      }
      return order;
    });

    return res.json({ ok: true, id: result.id, discount });
  } catch (err) {
    console.error('create order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/orders/:id
router.get('/:id', auth, async (req, res) => {
  try {
    const id = Number(req.params.id);
    const order = await Order.findByPk(id, { include: [{ model: OrderDetail, include: [{ model: Dish }] }] });
    if (!order) return res.status(404).json({ error: 'order not found' });
    // authorization: allow owner or admin
    if (req.user.id !== order.user_id && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    return res.json({ ok: true, order });
  } catch (err) {
    console.error('get order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/orders/user/:userId
router.get('/user/:userId', auth, async (req, res) => {
  try {
    const userId = Number(req.params.userId);
    if (req.user.id !== userId && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    const orders = await Order.findAll({ where: { user_id: userId }, order: [['create_time', 'DESC']] });
    return res.json({ ok: true, orders });
  } catch (err) {
    console.error('list user orders error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
