const express = require('express');
const { operationsDb } = require('../config/db');
const { authMiddleware } = require('../auth/auth_middleware');

const router = express.Router();

// ---------- CRÉER UNE COMMANDE ----------
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { totalCfa, deliveryMode, address, distanceKm, deliveryFee } = req.body;
    const clientId = req.user.sub;

    if (!totalCfa || totalCfa <= 0) {
      return res.status(400).json({ error: 'Montant total invalide.' });
    }

    const result = await operationsDb.query(
      `INSERT INTO commandes
         (client_id, statut, total_cfa, adresse_livraison)
       VALUES ($1, 'en_attente_paiement', $2, $3)
       RETURNING id, client_id, statut, total_cfa, adresse_livraison, date_commande`,
      [clientId, totalCfa, address || null]
    );

    res.status(201).json({
      commande: result.rows[0],
      meta: { deliveryMode, distanceKm, deliveryFee },
    });
  } catch (e) {
    console.error('Order create error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- HISTORIQUE DU CLIENT ----------
router.get('/me', authMiddleware, async (req, res) => {
  try {
    const clientId = req.user.sub;

    const commandes = await operationsDb.query(
      `SELECT c.id, c.statut, c.total_cfa, c.adresse_livraison, c.date_commande,
              e_cuis.nom AS cuisinier_nom, e_cuis.badge_id AS cuisinier_badge,
              e_liv.nom AS livreur_nom, e_liv.badge_id AS livreur_badge,
              p.methode AS paiement_methode, p.statut AS paiement_statut
       FROM commandes c
       LEFT JOIN employes e_cuis ON e_cuis.id = c.cuisinier_id
       LEFT JOIN employes e_liv ON e_liv.id = c.livreur_id
       LEFT JOIN paiements p ON p.commande_id = c.id
       WHERE c.client_id = $1
       ORDER BY c.date_commande DESC`,
      [clientId]
    );

    res.json({ commandes: commandes.rows });
  } catch (e) {
    console.error('Order history error:', e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ---------- DÉTAIL D'UNE COMMANDE ----------
router.get('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const clientId = req.user.sub;

    const commande = await operationsDb.query(
      `SELECT * FROM commandes WHERE id = $1 AND client_id = $2`,
      [id, clientId]
    );

    if (commande.rowCount === 0) {
      return res.status(404).json({ error: 'Commande introuvable.' });
    }

    const paiement = await operationsDb.query(
      `SELECT * FROM paiements WHERE commande_id = $1 ORDER BY date_paiement DESC LIMIT 1`,
      [id]
    );

    const livraison = await operationsDb.query(
      `SELECT * FROM livraisons WHERE commande_id = $1 LIMIT 1`,
      [id]
    );

    res.json({
      commande: commande.rows[0],
      paiement: paiement.rows[0] || null,
      livraison: livraison.rows[0] || null,
    });
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

module.exports = router;