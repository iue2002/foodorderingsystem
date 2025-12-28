const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { User, sequelize } = require('../models');
const auth = require('../middleware/auth');
const { deleteImage } = require('../utils/fileUtils');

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

// GET /api/me - 获取当前登录用户信息
router.get('/me', auth, async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: ['id', 'username', 'phone', 'email', 'avatar', 'role', 'status', 'create_time', 'last_login_time']
    });
    if (!user) {
      return res.status(404).json({ error: 'user not found' });
    }
    return res.json({ ok: true, data: user });
  } catch (err) {
    console.error('get user info error', err);
    return res.status(500).json({ error: 'server error' });
  }
});

// PUT /api/me - 更新当前用户信息（手机号、邮箱、头像）
router.put('/me', auth, async (req, res) => {
  try {
    console.log('PUT /api/me - req.body:', JSON.stringify(req.body));
    const user = await User.findByPk(req.user.id);
    if (!user) {
      console.log('User not found');
      return res.status(404).json({ ok: false, message: 'user not found' });
    }

    const { avatar, phone, email } = req.body;
    console.log('Fields to update:', { avatar: avatar ? 'present' : 'null', phone, email });

    // 更新手机号和邮箱
    if (phone !== undefined) {
      user.phone = phone;
      console.log('Updated phone:', phone);
    }
    if (email !== undefined) {
      user.email = email;
      console.log('Updated email:', email);
    }

    // 处理头像上传（base64 转 文件）
    if (avatar && avatar.startsWith('data:image/')) {
      // 删除旧头像文件
      if (user.avatar && !user.avatar.startsWith('data:')) {
        deleteImage(user.avatar);
      }

      const fs = require('fs');
      const path = require('path');
      const timestamp = Date.now();
      const filename = `${timestamp}-${Math.random().toString(36).substring(7)}.png`;
      const uploadDir = path.join(__dirname, '..', 'uploads', 'avatars');
      const uploadPath = path.join(uploadDir, filename);

      // 确保目录存在
      if (!fs.existsSync(uploadDir)) {
        fs.mkdirSync(uploadDir, { recursive: true });
      }

      // 解码 base64 并保存文件
      const base64Data = avatar.replace(/^data:image\/\w+;base64,/, '');
      fs.writeFileSync(uploadPath, base64Data, 'base64');

      // 更新用户头像 URL
      user.avatar = `/uploads/avatars/${filename}`;
      console.log('Updated avatar:', user.avatar);
    } else if (avatar !== undefined) {
      user.avatar = avatar;
      console.log('Updated avatar (URL):', user.avatar);
    }

    await user.save();
    console.log('User updated successfully');

    return res.json({ ok: true, data: user });
  } catch (err) {
    console.error('update user info error', err);
    return res.status(500).json({ ok: false, message: 'server error' });
  }
});

module.exports = router;
