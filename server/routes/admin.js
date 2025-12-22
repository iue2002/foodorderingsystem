const express = require('express');
const router = express.Router();
const { Order, OrderDetail, Dish, sequelize } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');
const { Op } = require('sequelize');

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

module.exports = router;
