const express = require('express');
const router = express.Router();
const { Coupon } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');

// POST /api/coupons/validate  { code, amount }
router.post('/validate', auth, async (req, res) => {
  try{
    const { code, amount } = req.body;
    if(!code) return res.status(400).json({ error: 'code required' });
    const now = new Date();
    const c = await Coupon.findOne({ where: { code } });
    if(!c) return res.status(404).json({ error: 'coupon not found' });
    if(c.start_time && new Date(c.start_time) > now) return res.status(400).json({ error: 'not started' });
    if(c.end_time && new Date(c.end_time) < now) return res.status(400).json({ error: 'expired' });
    if(amount !== undefined && Number(amount) < Number(c.min_amount)) return res.status(400).json({ error: 'minimum amount not met' });
    return res.json({ ok: true, coupon: c });
  }catch(e){
    console.error('validate coupon', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/coupons  (public list)
router.get('/', async (req, res) => {
  try{
    const rows = await Coupon.findAll({ order: [['create_time','DESC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('list coupons', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/coupons  (admin create)
router.post('/', auth, adminOnly, async (req, res) => {
  try{
    const { code, discount, min_amount, start_time, end_time } = req.body;
    if(!code || discount === undefined) return res.status(400).json({ error: 'code and discount required' });
    const c = await Coupon.create({ code, discount, min_amount: min_amount||0, start_time: start_time||null, end_time: end_time||null });
    return res.json({ ok: true, id: c.id });
  }catch(e){
    console.error('create coupon', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/coupons/:id  (admin)
router.delete('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const c = await Coupon.findByPk(id);
    if(!c) return res.status(404).json({ error: 'not found' });
    await c.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('delete coupon', e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;

