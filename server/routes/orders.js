const express = require('express');
const router = express.Router();
const { sequelize, Order, OrderDetail, Dish } = require('../models');
const auth = require('../middleware/auth');

// POST /api/orders
router.post('/', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const { items } = req.body; // [{dishId, quantity}]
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

    // transaction: create order and details
    const result = await sequelize.transaction(async (t) => {
      const order = await Order.create({ user_id: userId, total_price: total }, { transaction: t });
      for (const det of details) {
        await OrderDetail.create({ order_id: order.id, dish_id: det.dish_id, quantity: det.quantity, price: det.price }, { transaction: t });
      }
      return order;
    });

    return res.json({ ok: true, id: result.id });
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
