const express = require('express');
const router = express.Router();
const { Category } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');

// GET /api/categories
router.get('/', async (req, res) => {
  try{
    const rows = await Category.findAll({ order: [['sort_order','ASC'], ['id','ASC']] });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('list categories error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// POST /api/categories  (admin)
router.post('/', auth, adminOnly, async (req, res) => {
  try{
    const { name, sort_order } = req.body;
    if(!name) return res.status(400).json({ error: 'name required' });
    const c = await Category.create({ name, sort_order: sort_order || 0 });
    return res.json({ ok: true, id: c.id });
  }catch(e){
    console.error('create category error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/categories/:id (admin)
router.put('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const c = await Category.findByPk(id);
    if(!c) return res.status(404).json({ error: 'not found' });
    const { name, sort_order } = req.body;
    if(name) c.name = name;
    if(sort_order !== undefined) c.sort_order = sort_order;
    await c.save();
    return res.json({ ok: true });
  }catch(e){
    console.error('update category error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/categories/:id (admin)
router.delete('/:id', auth, adminOnly, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const c = await Category.findByPk(id);
    if(!c) return res.status(404).json({ error: 'not found' });
    await c.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('delete category error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
