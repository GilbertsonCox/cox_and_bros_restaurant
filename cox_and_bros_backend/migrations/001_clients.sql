CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom_complet VARCHAR(120) NOT NULL,
  telephone_encrypted TEXT NOT NULL,
  email_encrypted TEXT NOT NULL,
  mot_de_passe_hash TEXT NOT NULL,
  photo_url TEXT,
  solde_cfa NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (solde_cfa >= 0),
  date_creation TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  derniere_connexion TIMESTAMPTZ,
  est_actif BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id BIGSERIAL PRIMARY KEY,
  client_id UUID NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS security_logs (
  id BIGSERIAL PRIMARY KEY,
  ip_adresse VARCHAR(45),
  champ_concerne VARCHAR(50),
  raison TEXT,
  date_evenement TIMESTAMPTZ DEFAULT NOW()
);