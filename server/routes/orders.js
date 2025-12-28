const express = require('express');
const router = express.Router();
const { sequelize, Order, OrderDetail, Dish, OrderShop, Shop } = require('../models');
const auth = require('../middleware/auth');

// POST /api/orders
router.post('/', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const { items, addressId, payType, remark } = req.body;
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
      // 检查库存
      if (d.stock < qty) return res.status(400).json({ error: `菜品 ${d.name} 库存不足` });
      const price = Number(d.price);
      total += price * qty;
      details.push({ dish_id: it.dishId, quantity: qty, price });
    }

    // transaction: create order and details
    const result = await sequelize.transaction(async (t) => {
      // 确定订单所属的店铺和商家
      const firstDish = dishes[0];
      const shopId = firstDish.shop_id || null;
      const merchantId = firstDish.merchant_id || null;

      const order = await Order.create({
        user_id: userId,
        shop_id: shopId,
        merchant_id: merchantId,
        total_price: total,
        address_id: addressId || null,
        pay_type: payType || 'wechat',
        remark: remark || null
      }, { transaction: t });

      for (const det of details) {
        await OrderDetail.create({ order_id: order.id, dish_id: det.dish_id, quantity: det.quantity, price: det.price }, { transaction: t });
        // 扣减库存和增加销量
        await Dish.update(
          { stock: sequelize.literal(`stock - ${det.quantity}`), sales: sequelize.literal(`sales + ${det.quantity}`) },
          { where: { id: det.dish_id }, transaction: t }
        );
      }

      // create per-merchant order_shop rows
      const merchantIds = new Set();
      dishes.forEach(d => { if (d.merchant_id) merchantIds.add(d.merchant_id); });
      for (const mid of Array.from(merchantIds)) {
        await OrderShop.create({ order_id: order.id, merchant_id: mid, status: 'pending' }, { transaction: t });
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
    const order = await Order.findByPk(id, { include: [{ model: OrderDetail, as: 'items', include: [{ model: Dish }] }] });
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
    const orders = await Order.findAll({
      where: { user_id: userId },
      order: [['create_time', 'DESC']],
      include: [
        {
          model: OrderDetail,
          as: 'items',
          include: [
            {
              model: Dish,
              include: [{ model: Shop }]
            }
          ]
        }
      ]
    });
    return res.json({ ok: true, data: orders });
  } catch (err) {
    console.error('list user orders error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/orders/:id/cancel - 用户取消订单
router.put('/:id/cancel', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const orderId = Number(req.params.id);

    const order = await Order.findByPk(orderId);
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.user_id !== userId) return res.status(403).json({ error: 'forbidden' });
    if (order.status !== 'pending') return res.status(400).json({ error: 'order cannot be cancelled' });

    // 取消订单，恢复库存
    await sequelize.transaction(async (t) => {
      order.status = 'cancelled';
      await order.save({ transaction: t });

      // 恢复库存和减少销量
      const details = await OrderDetail.findAll({ where: { order_id: orderId }, transaction: t });
      for (const det of details) {
        await Dish.update(
          { stock: sequelize.literal(`stock + ${det.quantity}`), sales: sequelize.literal(`sales - ${det.quantity}`) },
          { where: { id: det.dish_id }, transaction: t }
        );
      }
    });

    return res.json({ ok: true });
  } catch (err) {
    console.error('cancel order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/orders/:id/pay - 用户支付订单
router.put('/:id/pay', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const orderId = Number(req.params.id);

    const order = await Order.findByPk(orderId);
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.user_id !== userId) return res.status(403).json({ error: 'forbidden' });
    if (order.status !== 'pending') return res.status(400).json({ error: 'order cannot be paid' });

    // 支付订单，更新状态和支付时间，支付后变成待配送
    order.status = 'delivering';
    order.pay_time = new Date();
    await order.save();

    return res.json({ ok: true });
  } catch (err) {
    console.error('pay order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/orders/:id/cancel - 用户或商家取消订单
router.put('/:id/cancel', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    const orderId = Number(req.params.id);
    const { cancelBy, cancelReason } = req.body; // cancelBy: 'customer' 或 'merchant'

    const order = await Order.findByPk(orderId);
    if (!order) return res.status(404).json({ error: 'order not found' });
    
    // 用户只能取消自己的订单，商家只能取消自己的订单
    const isMerchant = req.user.role === 'merchant';
    if (isMerchant) {
      if (order.merchant_id !== userId) return res.status(403).json({ error: 'forbidden' });
    } else {
      if (order.user_id !== userId) return res.status(403).json({ error: 'forbidden' });
    }
    
    // 已完成或已取消的订单不能取消
    if (order.status === 'completed' || order.status === 'cancelled') {
      return res.status(400).json({ error: 'order cannot be cancelled' });
    }

    // 取消订单，恢复库存
    await sequelize.transaction(async (t) => {
      order.status = 'cancelled';
      order.cancel_by = cancelBy || (isMerchant ? 'merchant' : 'customer');
      order.cancel_reason = cancelReason || null;
      await order.save({ transaction: t });

      // 恢复库存和减少销量
      const details = await OrderDetail.findAll({ where: { order_id: orderId }, transaction: t });
      for (const det of details) {
        await Dish.update(
          { stock: sequelize.literal(`stock + ${det.quantity}`), sales: sequelize.literal(`sales - ${det.quantity}`) },
          { where: { id: det.dish_id }, transaction: t }
        );
      }
    });

    return res.json({ ok: true });
  } catch (err) {
    console.error('cancel order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/orders/:id/deliver - 商家开始配送
router.put('/:id/deliver', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    if (req.user.role !== 'merchant') return res.status(403).json({ error: 'forbidden' });
    const orderId = Number(req.params.id);

    const order = await Order.findByPk(orderId);
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.merchant_id !== userId) return res.status(403).json({ error: 'forbidden' });
    
    // 只有待配送状态的订单可以开始配送
    if (order.status !== 'delivering') return res.status(400).json({ error: 'order cannot be delivered' });

    // 开始配送
    order.status = 'delivered';
    await order.save();

    return res.json({ ok: true });
  } catch (err) {
    console.error('deliver order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/orders/:id/complete - 商家完成配送
router.put('/:id/complete', auth, async (req, res) => {
  try {
    const userId = req.user && req.user.id;
    if (!userId) return res.status(401).json({ error: 'not authenticated' });
    if (req.user.role !== 'merchant') return res.status(403).json({ error: 'forbidden' });
    const orderId = Number(req.params.id);

    const order = await Order.findByPk(orderId);
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.merchant_id !== userId) return res.status(403).json({ error: 'forbidden' });

    // 待配送或配送中状态的订单可以完成
    if (order.status !== 'delivering' && order.status !== 'delivered') {
      return res.status(400).json({ error: 'order cannot be completed' });
    }

    // 完成配送
    order.status = 'completed';
    await order.save();

    return res.json({ ok: true });
  } catch (err) {
    console.error('complete order error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
