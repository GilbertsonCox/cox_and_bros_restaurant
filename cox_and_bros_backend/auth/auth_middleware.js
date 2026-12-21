const { verifyAccessToken } = require('./auth_tokens');

function authMiddleware(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Token manquant.' });
  }
  const token = header.substring(7);
  try {
    req.user = verifyAccessToken(token);
    next();
  } catch (e) {
    return res.status(401).json({ error: 'Token invalide ou expiré.' });
  }
}

module.exports = { authMiddleware };