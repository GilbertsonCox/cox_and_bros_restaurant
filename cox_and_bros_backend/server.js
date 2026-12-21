require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { rateLimit } = require('express-rate-limit');
const authRoutes = require('./auth/auth_controller');
const ordersRoutes = require('./orders/orders_controller');
const paymentsRoutes = require('./orders/payments_controller');

const app = express();
app.use(cors());
app.use(express.json());

// Rate-limiting sur les routes sensibles
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 10,
  message: { error: 'Trop de tentatives. Réessayez plus tard.' },
});

app.get('/', (req, res) => {
  res.json({ message: 'API sécurisée Restaurant Cox & Bros', version: '1.0.0' });
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'Cox & Bros Backend' });
});

app.use('/api/auth', authLimiter, authRoutes);

app.use('/api/orders', ordersRoutes);
app.use('/api/payments', paymentsRoutes);

const PORT = process.env.PORT || 3000;

const server = app.listen(PORT, () => {
  console.log(` Serveur démarré sur http://localhost:${PORT}`);
});

server.on('error', (err) => {
  console.error(' Erreur serveur:', err);
});

// Force Node à garder le processus en vie (évite le clean exit immédiat)
server.ref();
setInterval(() => {}, 60 * 60 * 1000);