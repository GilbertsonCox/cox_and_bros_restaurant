CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS employes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom VARCHAR(100) NOT NULL,
  role VARCHAR(50) NOT NULL,
  grade VARCHAR(50),
  badge_id VARCHAR(20) UNIQUE NOT NULL,
  photo_url TEXT
);

CREATE TABLE IF NOT EXISTS commandes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL,
  date_commande TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  statut VARCHAR(30) NOT NULL DEFAULT 'en_attente',
  total_cfa NUMERIC(12,2) NOT NULL CHECK (total_cfa >= 0),
  cuisinier_id UUID REFERENCES employes(id),
  livreur_id UUID REFERENCES employes(id),
  adresse_livraison TEXT
);

CREATE TABLE IF NOT EXISTS paiements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  commande_id UUID NOT NULL REFERENCES commandes(id) ON DELETE CASCADE,
  montant_cfa NUMERIC(12,2) NOT NULL,
  methode VARCHAR(30) NOT NULL,
  reference_encrypted TEXT,
  statut VARCHAR(20) NOT NULL DEFAULT 'en_attente',
  date_paiement TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS livraisons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  commande_id UUID NOT NULL REFERENCES commandes(id) ON DELETE CASCADE,
  livreur_id UUID REFERENCES employes(id),
  date_depart TIMESTAMPTZ,
  date_arrivee TIMESTAMPTZ,
  statut VARCHAR(20) DEFAULT 'en_cours'
);