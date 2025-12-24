const express = require('express');
const router = express.Router();
const { sequelize, Dish, Order, OrderDetail, OrderShop } = require('../models');
const auth = require('../middleware/auth');
const merchantOnly = require('../middleware/merchant');

// GET /api/merchant/dishes  -- list dishes belonging to current merchant
router.get('/dishes', auth, merchantOnly, async (req, res) => {
  try{
    const merchantId = req.user.id;
    const rows = await Dish.findAll({ where: { merchant_id: merchantId }, order: [['id','DESC']] });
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
    const d = await Dish.create({ name, price, image, description, status, category_id, stock, merchant_id: merchantId });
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
    await d.update(req.body);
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
    await d.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('merchant delete dish error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/merchant/orders  -- list per-merchant order_shop entries (with order data)
router.get('/orders', auth, merchantOnly, async (req, res) => {
  try{
    const merchantId = req.user.id;
    const status = req.query.status; // optional filter on order_shop.status
    const where = { merchant_id: merchantId };
    if(status) where.status = status;

    const rows = await OrderShop.findAll({ where, include: [{ model: Order }], order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('merchant list orders error', e);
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

module.exports = router;
