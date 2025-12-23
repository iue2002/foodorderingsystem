const express = require('express');
const router = express.Router();
const { Address, User } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');

// POST /api/addresses  create for current user
router.post('/', auth, async (req, res) => {
  try{
    const userId = req.user.id;
    const { consignee, phone, detail, is_default } = req.body;
    const a = await Address.create({ user_id: userId, consignee, phone, detail, is_default: is_default ? 1 : 0 });
    return res.json({ ok: true, id: a.id });
  }catch(e){
    console.error('create address', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// GET /api/addresses/user/:userId  (owner or admin)
router.get('/user/:userId', auth, async (req, res) => {
  try{
    const uid = Number(req.params.userId);
    if(req.user.id !== uid && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    const rows = await Address.findAll({ where: { user_id: uid } });
    return res.json({ ok: true, data: rows });
  }catch(e){
    console.error('list addresses', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/addresses/:id  (owner or admin)
router.put('/:id', auth, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const a = await Address.findByPk(id);
    if(!a) return res.status(404).json({ error: 'not found' });
    if(req.user.id !== a.user_id && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    const { consignee, phone, detail, is_default } = req.body;
    if(consignee !== undefined) a.consignee = consignee;
    if(phone !== undefined) a.phone = phone;
    if(detail !== undefined) a.detail = detail;
    if(is_default !== undefined) a.is_default = is_default ? 1 : 0;
    await a.save();
    return res.json({ ok: true });
  }catch(e){
    console.error('update address', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// DELETE /api/addresses/:id (owner or admin)
router.delete('/:id', auth, async (req, res) => {
  try{
    const id = Number(req.params.id);
    const a = await Address.findByPk(id);
    if(!a) return res.status(404).json({ error: 'not found' });
    if(req.user.id !== a.user_id && req.user.role !== 'admin') return res.status(403).json({ error: 'forbidden' });
    await a.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error('delete address', e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
