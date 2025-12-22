const jwt = require('jsonwebtoken');
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '..', '.env') });
const JWT_SECRET = process.env.JWT_SECRET || 'dev_secret';

module.exports = function authMiddleware(req, res, next){
  const auth = req.headers.authorization || '';
  const m = auth.match(/^Bearer\s+(.+)$/i);
  if(!m) return res.status(401).json({ error: 'no token' });
  const token = m[1];
  try{
    const payload = jwt.verify(token, JWT_SECRET);
    req.user = payload;
    next();
  }catch(e){
    return res.status(401).json({ error: 'invalid token' });
  }
};
