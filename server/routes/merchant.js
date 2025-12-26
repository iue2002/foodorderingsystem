const express = require('express');
const router = express.Router();
const { sequelize, Dish, Order, OrderDetail, OrderShop } = require('../models');
const auth = require('../middleware/auth');
const merchantOnly = require('../middleware/merchant');
const { deleteImage } = require('../utils/fileUtils');

// GET /api/merchant/dishes  -- list dishes belonging to current merchant
router.get('/dishes', auth, merchantOnly, async (req, res) => {
  try{
    const merchantId = req.user.id;
    const kw = (req.query.kw || '').trim();
    if (kw && kw.length > 0) {
      // 使用 LIKE 搜索，更兼容
      const { Op } = require('sequelize');
      const rows = await Dish.findAll({
        where: {
          merchant_id: merchantId,
          [Op.or]: [
            { name: { [Op.like]: `%${kw}%` } },
            { description: { [Op.like]: `%${kw}%` } }
          ]
        },
        order: [['id','DESC']]
      });
      return res.json({ ok: true, data: rows });
    }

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
    // 尝试找到商家对应的店铺，将 dish 关联到 shop
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: merchantId } });
    const shopId = shop ? shop.id : null;
    const d = await Dish.create({ name, price, image, description, status, category_id, stock, merchant_id: merchantId, shop_id: shopId });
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
    
    // 如果更新了图片，删除旧图片
    if (req.body.image && d.image && d.image !== req.body.image) {
      deleteImage(d.image);
    }
    
    // 防止商家通过请求修改 merchant_id/shop_id
    const toUpdate = { ...req.body };
    delete toUpdate.merchant_id;
    delete toUpdate.shop_id;
    await d.update(toUpdate);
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
    
    // 删除菜品前，先删除关联的图片
    if (d.image) {
      deleteImage(d.image);
    }
    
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

// ========== 店铺信息接口 ==========
// GET /api/merchant/shop  获取当前商家店铺
router.get('/shop', auth, merchantOnly, async (req, res) => {
  try {
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) return res.json({ ok: true, data: null });
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant get shop error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/shop  更新当前商家店铺
router.put('/shop', auth, merchantOnly, async (req, res) => {
  try {
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) {
      // create if not exists
      const s = await Shop.create({ merchant_id: req.user.id, name: req.body.name || '', description: req.body.description || '', image: req.body.image || null, status: 'active' });
      return res.json({ ok: true, data: s });
    }
    const toUpdate = {};
    ['name', 'description', 'image', 'status'].forEach((k) => {
      if (req.body[k] !== undefined) toUpdate[k] = req.body[k];
    });
    await shop.update(toUpdate);
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant update shop error', e);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/merchant/shop/status 切换店铺营业状态
router.put('/shop/status', auth, merchantOnly, async (req, res) => {
  try {
    const { status } = req.body;
    const allowed = ['active', 'closed'];
    if (!allowed.includes(status)) {
      return res.status(400).json({ ok: false, message: 'invalid status' });
    }
    const Shop = require('../models').Shop;
    const shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if (!shop) {
      return res.status(404).json({ ok: false, message: 'shop not found' });
    }
    shop.status = status;
    await shop.save();
    return res.json({ ok: true, data: shop });
  } catch (e) {
    console.error('merchant toggle shop status error', e);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

// POST /api/merchant/shop/upload-base64  将 base64 图片保存到 shop.image
router.post('/shop/upload-base64', auth, merchantOnly, async (req, res) => {
  try{
    const { imageBase64 } = req.body;
    if(!imageBase64) return res.status(400).json({ error: 'imageBase64 required' });
    const Shop = require('../models').Shop;
    let shop = await Shop.findOne({ where: { merchant_id: req.user.id } });
    if(!shop){
      shop = await Shop.create({ merchant_id: req.user.id, name: '', description: '', image: imageBase64, status: 'active' });
    } else {
      shop.image = imageBase64;
      await shop.save();
    }
    return res.json({ ok: true, data: { id: shop.id } });
  }catch(e){
    console.error('merchant upload base64 error', e);
    return res.status(500).json({ error: 'server error' });
  }
});
