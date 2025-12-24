const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { User, sequelize } = require('../models');

const JWT_SECRET = process.env.JWT_SECRET || 'secret_for_dev';

router.post('/register', async (req, res) => {
  try {
    console.log('register body', req.body);
    const { username, password, phone, email, role, shopName, shopDescription, shopImage } = req.body;
    if (!username || !password) return res.status(400).json({ error: 'username and password required' });
    const exist = await User.findOne({ where: { username } });
    if (exist) return res.status(400).json({ error: 'username exists' });
    const hash = await bcrypt.hash(password, 10);
    console.log('hash done');

    // if registering as merchant, set role to 'merchant' and status to 'pending'
    const userData = { username, password: hash, phone };
    if (email) userData.email = email;
    if (role === 'merchant') {
      userData.role = 'merchant';
      userData.status = 'pending';
    }

    const user = await User.create(userData);
    console.log('user created', user.id);

    // If merchant registration includes shop info, create shop record linked to user
    if (role === 'merchant' && shopName) {
      const Shop = require('../models').Shop;
      await Shop.create({ name: shopName, description: shopDescription || '', image: shopImage || null, merchant_id: user.id, status: 'pending' });
    }

    return res.json({ ok: true, id: user.id, username: user.username });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'server error' });
  }
});

router.post('/login', async (req, res) => {
  try {
    console.log('login body', req.body);
    const { username, password } = req.body;
    if (!username || !password) return res.status(400).json({ error: 'username and password required' });
    const user = await User.findOne({ where: { username } });
    console.log('found user', !!user);
    if (!user) return res.status(400).json({ error: 'invalid credentials' });
    const match = await bcrypt.compare(password, user.password);
    console.log('bcrypt match', match);
    if (!match) return res.status(400).json({ error: 'invalid credentials' });
    const token = jwt.sign({ id: user.id, role: user.role, username: user.username }, JWT_SECRET, { expiresIn: '7d' });
    console.log('jwt created');
    return res.json({ ok: true, token });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'server error' });
  }
});

module.exports = router;
