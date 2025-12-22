const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { User, sequelize } = require('../models');

const JWT_SECRET = process.env.JWT_SECRET || 'secret_for_dev';

router.post('/register', async (req, res) => {
  try {
    console.log('register body', req.body);
    const { username, password, phone } = req.body;
    if (!username || !password) return res.status(400).json({ error: 'username and password required' });
    const exist = await User.findOne({ where: { username } });
    if (exist) return res.status(400).json({ error: 'username exists' });
    const hash = await bcrypt.hash(password, 10);
    console.log('hash done');
    const user = await User.create({ username, password: hash, phone });
    console.log('user created', user.id);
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
