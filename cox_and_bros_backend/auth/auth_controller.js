const express = require('express');
const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { clientsDb } = require('../config/db');
const { encrypt, decrypt, hashForLookup } = require('../security/encryption');
const security = require('../security/security_agent');
const { verifyCaptcha } = require('../security/verify_captcha');
const { issueTokens, verifyRefreshToken } = require('./auth_tokens');
const { authMiddleware } = require('./auth_middleware');

const router = express.Router();

// ---------- REGISTER ----------
router.post('/register', async (req, res) => {
  try {
    const { fullName, phone, email, password, captchaToken } = req.body;

    // 1. Anti-robot
    try {
      await verifyCaptcha(captchaToken, req.ip);
    } catch (e) {
      return res.status(403).json({ error: e.message });
    }

    // 2. Validation stricte
    const phoneCheck = security.validatePhone(phone);
    const emailCheck = security.validateEmail(email);

    if (!phoneCheck.valid || !emailCheck.valid) {
      await clientsDb.query(
        'INSERT INTO security_logs (ip_adresse, champ_concerne, raison) VALUES ($1,$2,$3)',
        [req.ip, !phoneCheck.valid ? 'telephone' : 'email', !phoneCheck.valid ? phoneCheck.error : emailCheck.error]
      );
      return res.status(400).json({ error: 'Données invalides.' });
    }

    if (!password || password.length < 6) {
      return res.status(400).json({ error: 'Mot de passe : minimum 6 caractères.' });
    }

    // 3. Vérifier unicité (via hash déterministe)
    const phoneHash = hashForLookup(phoneCheck.normalized);
    const emailHash = hashForLookup(emailCheck.normalized);

    const existing = await clientsDb.query(
      'SELECT id FROM clients WHERE telephone_hash = $1 OR email_hash = $2',
      [phoneHash, emailHash]
    );
    if (existing.rowCount > 0) {
      return res.status(409).json({ error: 'Numéro ou email déjà inscrit.' });
    }

    // 4. Hachage du mot de passe + chiffrement des champs sensibles
    const passwordHash = await bcrypt.hash(password, 12);
    const phoneEnc = encrypt(phoneCheck.normalized);
    const emailEnc = encrypt(emailCheck.normalized);

    // 5. Insertion
    const result = await clientsDb.query(
      `INSERT INTO clients
         (nom_complet, telephone_encrypted, telephone_hash, email_encrypted, email_hash, mot_de_passe_hash)
       VALUES ($1,$2,$3,$4,$5,$6)
       RETURNING id, nom_complet, solde_cfa`,
      [fullName, phoneEnc, phoneHash, emailEnc, emailHash, passwordHash]
    );

    // 6. Tokens JWT
    const { accessToken, refreshToken } = issueTokens(result.rows[0].id);

    res.status(201).json({
      accessToken,
      refreshToken,
      client: result.rows[0],
    });
  } catch (e) {
    console.error('Register error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- LOGIN ----------
router.post('/login', async (req, res) => {
  try {
    const { phone, password, captchaToken } = req.body;

    try {
      await verifyCaptcha(captchaToken, req.ip);
    } catch (e) {
      return res.status(403).json({ error: e.message });
    }

    const phoneCheck = security.validatePhone(phone);
    if (!phoneCheck.valid) {
      return res.status(400).json({ error: 'Numéro invalide.' });
    }

    const phoneHash = hashForLookup(phoneCheck.normalized);

    const result = await clientsDb.query(
      `SELECT id, nom_complet, mot_de_passe_hash, solde_cfa, est_actif
       FROM clients WHERE telephone_hash = $1`,
      [phoneHash]
    );

    if (result.rowCount === 0) {
      return res.status(401).json({ error: 'Numéro ou mot de passe incorrect.' });
    }

    const client = result.rows[0];
    if (!client.est_actif) {
      return res.status(403).json({ error: 'Compte désactivé.' });
    }

    const valid = await bcrypt.compare(password, client.mot_de_passe_hash);
    if (!valid) {
      return res.status(401).json({ error: 'Numéro ou mot de passe incorrect.' });
    }

    await clientsDb.query(
      'UPDATE clients SET derniere_connexion = NOW() WHERE id = $1',
      [client.id]
    );

    const { accessToken, refreshToken } = issueTokens(client.id);

    res.json({
      accessToken,
      refreshToken,
      client: {
        id: client.id,
        nom_complet: client.nom_complet,
        solde_cfa: client.solde_cfa,
      },
    });
  } catch (e) {
    console.error('Login error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- ME (profil authentifié) ----------
router.get('/me', authMiddleware, async (req, res) => {
  try {
    const result = await clientsDb.query(
      `SELECT id, nom_complet, telephone_encrypted, email_encrypted, solde_cfa, photo_url, date_creation
       FROM clients WHERE id = $1`,
      [req.user.sub]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({ error: 'Client introuvable.' });
    }

    const c = result.rows[0];
    res.json({
      id: c.id,
      nom_complet: c.nom_complet,
      telephone: decrypt(c.telephone_encrypted),
      email: decrypt(c.email_encrypted),
      solde_cfa: c.solde_cfa,
      photo_url: c.photo_url,
      date_creation: c.date_creation,
    });
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- REFRESH ----------
router.post('/refresh', async (req, res) => {
  try {
    const { refreshToken } = req.body;
    if (!refreshToken) return res.status(400).json({ error: 'refreshToken manquant.' });

    let payload;
    try {
      payload = verifyRefreshToken(refreshToken);
    } catch (e) {
      return res.status(401).json({ error: 'Refresh token invalide.' });
    }

    // On stocke uniquement le hash du refresh token en base
    const tokenHash = crypto.createHash('sha256').update(refreshToken).digest('hex');

    const found = await clientsDb.query(
      `SELECT id, client_id, expires_at, revoked FROM refresh_tokens WHERE token_hash = $1`,
      [tokenHash]
    );

    if (found.rowCount === 0) {
      return res.status(401).json({ error: 'Refresh token inconnu.' });
    }
    const record = found.rows[0];
    if (record.revoked || new Date(record.expires_at) < new Date()) {
      return res.status(401).json({ error: 'Refresh token expiré ou révoqué.' });
    }

    // Rotation : on révoque l'ancien et on en émet un nouveau
    await clientsDb.query('UPDATE refresh_tokens SET revoked = TRUE WHERE id = $1', [record.id]);

    const { accessToken, refreshToken: newRefresh } = issueTokens(record.client_id);

    const newHash = crypto.createHash('sha256').update(newRefresh).digest('hex');
    const expires = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);

    await clientsDb.query(
      'INSERT INTO refresh_tokens (client_id, token_hash, expires_at) VALUES ($1,$2,$3)',
      [record.client_id, newHash, expires]
    );

    res.json({ accessToken, refreshToken: newRefresh });
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- LOGOUT ----------
router.post('/logout', authMiddleware, async (req, res) => {
  try {
    const { refreshToken } = req.body;
    if (refreshToken) {
      const hash = crypto.createHash('sha256').update(refreshToken).digest('hex');
      await clientsDb.query('UPDATE refresh_tokens SET revoked = TRUE WHERE token_hash = $1', [hash]);
    }
    res.json({ message: 'Déconnecté.' });
  } catch (e) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

module.exports = router;