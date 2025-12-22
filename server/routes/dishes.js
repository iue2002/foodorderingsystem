const express = require('express');
const router = express.Router();
const { Dish } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');

// GET /api/dishes?page=1&limit=20&kw=xxx
router.get('/', async (req, res) => {
  try{
    const page = Math.max(parseInt(req.query.page) || 1, 1);
    const limit = Math.min(parseInt(req.query.limit) || 20, 100);
    const kw = req.query.kw || '';
    const where = kw ? { name: { [require('sequelize').Op.like]: `%${kw}%` } } : {};
    const { count, rows } = await Dish.findAndCountAll({ where, offset: (page-1)*limit, limit, order: [['id','DESC']] });
    return res.json({ ok: true, total: count, data: rows });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/dishes/:id
router.get('/:id', async (req, res) => {
  try{
    const id = req.params.id;
    const d = await Dish.findByPk(id);
    if(!d) return res.status(404).json({ error: 'not found' });
    return res.json({ ok: true, data: d });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST (admin)
router.post('/', auth, adminOnly, async (req, res) => {
  try{
    const { name, price, image, description, status } = req.body;
    const d = await Dish.create({ name, price, image, description, status });
    return res.json({ ok: true, id: d.id });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT (admin)
router.put('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = req.params.id;
    const d = await Dish.findByPk(id);
    if(!d) return res.status(404).json({ error: 'not found' });
    await d.update(req.body);
    return res.json({ ok: true });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE (admin)
router.delete('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = req.params.id;
    const d = await Dish.findByPk(id);
    if(!d) return res.status(404).json({ error: 'not found' });
    await d.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
