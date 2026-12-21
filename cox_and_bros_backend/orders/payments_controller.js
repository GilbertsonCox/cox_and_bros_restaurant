const express = require('express');
const { operationsDb } = require('../config/db');
const { encrypt } = require('../security/encryption');
const { authMiddleware } = require('../auth/auth_middleware');

const router = express.Router();

// ---------- INITIER UN PAIEMENT ----------
router.post('/initiate', authMiddleware, async (req, res) => {
  try {
    const { commandeId, montantCfa, methode, phone } = req.body;

    if (!commandeId || !montantCfa || !methode) {
      return res.status(400).json({ error: 'Paramètres manquants.' });
    }

    // Vérifier que la commande appartient bien au client connecté
    const cmd = await operationsDb.query(
      `SELECT id, statut FROM commandes WHERE id = $1 AND client_id = $2`,
      [commandeId, req.user.sub]
    );
    if (cmd.rowCount === 0) {
      return res.status(404).json({ error: 'Commande introuvable.' });
    }

    const result = await operationsDb.query(
      `INSERT INTO paiements (commande_id, montant_cfa, methode, statut)
       VALUES ($1, $2, $3, 'en_attente')
       RETURNING id, commande_id, montant_cfa, methode, statut, date_paiement`,
      [commandeId, montantCfa, methode]
    );

    // En prod : appeler l'API Kkiapay avec la clé secrète (process.env.KKIAPAY_SECRET_KEY)
    // et renvoyer le paymentToken au client Flutter.
    res.status(201).json({
      paiement: result.rows[0],
      kkiapaySandbox: process.env.NODE_ENV !== 'production',
      phone,
    });
  } catch (e) {
    console.error('Payment initiate error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- CONFIRMER UN PAIEMENT (WEBHOOK / SANDBOX) ----------
router.post('/confirm', async (req, res) => {
  try {
    const { paiementId, referenceKkiapay, livreurBadge } = req.body;

    if (!paiementId) {
      return res.status(400).json({ error: 'paiementId manquant.' });
    }

    const refEnc = referenceKkiapay ? encrypt(referenceKkiapay) : null;

    const paiement = await operationsDb.query(
      `UPDATE paiements
       SET statut = 'valide', reference_encrypted = COALESCE($2, reference_encrypted)
       WHERE id = $1
       RETURNING id, commande_id, montant_cfa, statut`,
      [paiementId, refEnc]
    );

    if (paiement.rowCount === 0) {
      return res.status(404).json({ error: 'Paiement introuvable.' });
    }

    const commandeId = paiement.rows[0].commande_id;

    // Mettre à jour la commande
    await operationsDb.query(
      `UPDATE commandes SET statut = 'payee' WHERE id = $1`,
      [commandeId]
    );

    // Créer la livraison associée (si livreur fourni ou en attente d'affectation)
    let livreurId = null;
    if (livreurBadge) {
      const emp = await operationsDb.query(
        `SELECT id FROM employes WHERE badge_id = $1`,
        [livreurBadge]
      );
      if (emp.rowCount > 0) livreurId = emp.rows[0].id;
    }

    await operationsDb.query(
      `INSERT INTO livraisons (commande_id, livreur_id, statut)
       VALUES ($1, $2, 'en_cours')`,
      [commandeId, livreurId]
    );

    res.json({
      message: 'Paiement validé et livraison créée.',
      commandeId,
      paiement: paiement.rows[0],
    });
  } catch (e) {
    console.error('Payment confirm error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

module.exports = router;