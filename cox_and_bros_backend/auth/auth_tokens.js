const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const jwt = require('jsonwebtoken');

const privatePath = path.join(__dirname, '..', 'config', 'jwt_private.pem');
const publicPath = path.join(__dirname, '..', 'config', 'jwt_public.pem');

if (!fs.existsSync(privatePath) || !fs.existsSync(publicPath)) {
  const { privateKey, publicKey } = crypto.generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'pem' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  });
  fs.writeFileSync(privatePath, privateKey);
  fs.writeFileSync(publicPath, publicKey);
  console.log('🔐 Clés RSA JWT générées dans config/');
}

const PRIVATE_KEY = fs.readFileSync(privatePath, 'utf8');
const PUBLIC_KEY = fs.readFileSync(publicPath, 'utf8');

function issueTokens(userId, role = 'client') {
  const accessToken = jwt.sign(
    { sub: userId, role },
    PRIVATE_KEY,
    { algorithm: 'RS256', expiresIn: '15m' }
  );
  const refreshToken = jwt.sign(
    { sub: userId, jti: crypto.randomUUID() },
    process.env.REFRESH_SECRET,
    { algorithm: 'HS256', expiresIn: '7d' }
  );
  return { accessToken, refreshToken };
}

function verifyAccessToken(token) {
  return jwt.verify(token, PUBLIC_KEY, { algorithms: ['RS256'] });
}

function verifyRefreshToken(token) {
  return jwt.verify(token, process.env.REFRESH_SECRET, { algorithms: ['HS256'] });
}

module.exports = { issueTokens, verifyAccessToken, verifyRefreshToken };