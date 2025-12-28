const express = require('express');
const router = express.Router();
const { Dish, Shop } = require('../models');
const auth = require('../middleware/auth');
const adminOnly = require('../middleware/admin');
const { Op } = require('sequelize');
const { deleteImage } = require('../utils/fileUtils');

// GET /api/dishes?page=1&limit=20&kw=xxx
router.get('/', async (req, res) => {
  try{
    const page = Math.max(parseInt(req.query.page) ||1, 1);
    const limit = Math.min(parseInt(req.query.limit) || 20, 100);
    const kw = (req.query.kw || '').trim();

    // filters
    const categoryId = req.query.category_id ? parseInt(req.query.category_id) : null;
    const merchantId = req.query.merchant_id ? parseInt(req.query.merchant_id) : null;
    const status = typeof req.query.status !== 'undefined' ? parseInt(req.query.status) : null;
    const minPrice = typeof req.query.min_price !== 'undefined' ? parseFloat(req.query.min_price) : null;
    const maxPrice = typeof req.query.max_price !== 'undefined' ? parseFloat(req.query.max_price) : null;
    const available = req.query.available; // '1'|'true' to filter currently available and in-stock

    const sortBy = req.query.sort_by || 'id';
    const sortOrder = (req.query.sort_order || 'DESC').toUpperCase() === 'ASC' ? 'ASC' : 'DESC';

    const and = [];
    if(kw) and.push({ name: { [Op.like]: `%${kw}%` } });
    if(categoryId) and.push({ category_id: categoryId });
    if(merchantId) and.push({ merchant_id: merchantId });
    if(Number.isInteger(status)) and.push({ status });
    if(minPrice !== null) and.push({ price: { [Op.gte]: minPrice } });
    if(maxPrice !== null) and.push({ price: { [Op.lte]: maxPrice } });
    if(available === '1' || String(available).toLowerCase() === 'true'){
      const now = new Date();
      and.push({ stock: { [Op.gt]: 0 } });
      and.push({ [Op.or]: [ { available_from: null }, { available_from: { [Op.lte]: now } } ] });
      and.push({ [Op.or]: [ { available_to: null }, { available_to: { [Op.gte]: now } } ] });
    }

    const where = and.length ? { [Op.and]: and } : {};

    // map sort_by to actual columns (whitelist)
    const columnMap = {
      id: 'id',
      price: 'price',
      sales: 'sales',
      created: 'create_time'
    };
    const orderCol = columnMap[sortBy] || 'id';

    // Include shop info
    const include = [];
    include.push({
      model: Shop,
      as: 'shop',
      required: false,
      attributes: ['id', 'name', 'image']
    });

    // If keyword provided, prefer to use FULLTEXT search for better DB-level relevance
    if (kw && kw.length > 1) {
      try {
        // use MATCH ... AGAINST in boolean mode for relevance; include other filters
        const baseWhere = [];
        if (categoryId) baseWhere.push(`category_id = ${Number(categoryId)}`);
        if (Number.isInteger(status)) baseWhere.push(`status = ${Number(status)}`);
        if (minPrice !== null) baseWhere.push(`price >= ${Number(minPrice)}`);
        if (maxPrice !== null) baseWhere.push(`price <= ${Number(maxPrice)}`);
        if (available === '1' || String(available).toLowerCase() === 'true') baseWhere.push(`stock > 0`);
        const whereSql = baseWhere.length ? `AND ${baseWhere.join(' AND ')}` : '';
        const offset = (page - 1) * limit;
        const sql = `SELECT SQL_CALC_FOUND_ROWS * FROM dish WHERE MATCH(name,description) AGAINST(:kw IN BOOLEAN MODE) ${whereSql} ORDER BY ${orderCol} ${sortOrder} LIMIT ${offset}, ${limit}`;
        const rows = await Dish.sequelize.query(sql, { replacements: { kw }, type: Dish.sequelize.QueryTypes.SELECT });
        const totalRes = await Dish.sequelize.query('SELECT FOUND_ROWS() as total', { type: Dish.sequelize.QueryTypes.SELECT });
        const total = totalRes && totalRes[0] && totalRes[0].total ? Number(totalRes[0].total) : 0;
        return res.json({ ok: true, total, data: rows });
      } catch (e) {
        console.warn('FULLTEXT search failed, falling back to LIKE', e && e.message ? e.message : e);
        // fall through to LIKE-based search
      }
    }

    console.log('DISHES QUERY', { where: JSON.stringify(where), orderCol, sortOrder, page, limit });
    const { count, rows } = await Dish.findAndCountAll({ where, offset: (page-1)*limit, limit, order: [[orderCol, sortOrder]], include });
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
    const d = await Dish.findByPk(id, {
      include: [{
        model: Shop,
        as: 'shop',
        required: false,
        attributes: ['id', 'name', 'image']
      }]
    });
    if(!d) return res.status(404).json({ error: 'not found' });
    return res.json({ ok: true, data: d.toJSON() });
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

    // 删除菜品前，先删除关联的图片
    if (d.image) {
      deleteImage(d.image);
    }

    await d.destroy();
    return res.json({ ok: true });
  }catch(e){
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
