module.exports = function merchantOnly(req, res, next){
  if(!req.user) return res.status(401).json({ error: 'not authenticated' });
  // allow merchant or admin
  if(req.user.role !== 'merchant' && req.user.role !== 'admin') return res.status(403).json({ error: 'merchant only' });
  next();
};
