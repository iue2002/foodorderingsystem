const express = require('express');
const router = express.Router();
const { Review, Order } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');

// POST /api/reviews  (auth) { order_id, dish_id, score, content }
router.post('/', auth, async (req, res) => {
  try{
    const userId = req.user.id;
    const { order_id, dish_id, score, content } = req.body;
    if(!order_id || !dish_id || !score) return res.status(400).json({ error: 'order_id,dish_id,score required' });
    // optional: verify order belongs to user
    const order = await Order.findByPk(order_id);
    if(!order) return res.status(400).json({ error: 'order not found' });
    if(order.user_id !== userId && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    const r = await Review.create({ order_id, user_id: userId, dish_id, score, content });
    return res.json({ ok: true, id: r.id });
  }catch(e){
    console.error('create review', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/reviews/dish/:dishId
router.get('/dish/:dishId', async (req, res) => {
  try{
    const dishId = Number(req.params.dishId);
    const rows = await Review.findAll({ where: { dish_id: dishId }, order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('list reviews for dish', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/reviews/order/:orderId  (auth owner/admin)
router.get('/order/:orderId', auth, async (req, res) => {
  try{
    const orderId = Number(req.params.orderId);
    const rows = await Review.findAll({ where: { order_id: orderId } });
    // check ownership
    const OrderModel = require('../models').Order;
    const order = await OrderModel.findByPk(orderId);
    if(order && req.user.id !== order.user_id && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('list reviews for order', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/reviews  (admin list all)
router.get('/', auth, adminOnly, async (req, res) => {
  try{
    const rows = await Review.findAll({ order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('admin list reviews', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/reviews/:id  (admin)
router.delete('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const r = await Review.findByPk(id);
    if(!r) return res.status(404).json({ error: 'not found' });
    await r.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('delete review', e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;

