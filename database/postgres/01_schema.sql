-- =============================================================================
--  Cabinet Massio Farah - Neuropsychologue
--  Modèle physique de données (MPD) - PostgreSQL 16
--  Auteur : Thomas - Projet CDA (RNCP 37873)
-- =============================================================================
--  Choix de conception :
--   - Aucune donnée de santé n'est stockée (pas de motif, diagnostic, résultat).
--   - Les montants sont stockés en centimes (INTEGER) pour éviter les erreurs
--     d'arrondi des types flottants.
--   - Les dates/heures sont en TIMESTAMPTZ (fuseau Europe/Paris côté appli).
--   - La règle "pas de double réservation" (RG-03) est garantie par la base
--     elle-même grâce à une contrainte d'exclusion, même en cas de requêtes
--     simultanées.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS btree_gist;  -- nécessaire pour la contrainte d'exclusion
CREATE EXTENSION IF NOT EXISTS citext;      -- e-mails insensibles à la casse

-- -----------------------------------------------------------------------------
-- Types énumérés
-- -----------------------------------------------------------------------------
CREATE TYPE role_utilisateur AS ENUM ('PATIENT', 'PRATICIEN');
CREATE TYPE lien_patient     AS ENUM ('MOI_MEME', 'ENFANT', 'AUTRE');
CREATE TYPE statut_rdv       AS ENUM ('EN_ATTENTE', 'CONFIRME', 'ANNULE_PATIENT',
                                      'ANNULE_PRATICIEN', 'HONORE', 'NON_HONORE');
CREATE TYPE origine_rdv      AS ENUM ('EN_LIGNE', 'TELEPHONE');
CREATE TYPE statut_suivi     AS ENUM ('EN_COURS', 'TERMINE', 'ABANDONNE');
CREATE TYPE type_jeton       AS ENUM ('VERIFICATION_EMAIL', 'REINITIALISATION_MDP',
                                      'ANNULATION_RDV');
CREATE TYPE statut_article   AS ENUM ('BROUILLON', 'PUBLIE', 'ARCHIVE');

-- -----------------------------------------------------------------------------
-- Fonction utilitaire : mise à jour automatique de date_modification
-- -----------------------------------------------------------------------------
CREATE FUNCTION maj_date_modification() RETURNS trigger AS $$
BEGIN
  NEW.date_modification := now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- -----------------------------------------------------------------------------
-- UTILISATEUR : titulaire d'un compte (patient/parent ou praticien)
-- -----------------------------------------------------------------------------
CREATE TABLE utilisateur (
  id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email              CITEXT       NOT NULL UNIQUE,
  mot_de_passe_hash  VARCHAR(255) NOT NULL,              -- argon2id
  role               role_utilisateur NOT NULL DEFAULT 'PATIENT',
  nom                VARCHAR(100) NOT NULL,
  prenom             VARCHAR(100) NOT NULL,
  telephone          VARCHAR(20)  NOT NULL,
  email_verifie_le   TIMESTAMPTZ,
  consentement_le    TIMESTAMPTZ  NOT NULL,              -- RGPD : preuve du consentement
  tentatives_echouees SMALLINT    NOT NULL DEFAULT 0,    -- anti brute-force
  bloque_jusqu_au    TIMESTAMPTZ,
  derniere_connexion TIMESTAMPTZ,
  date_creation      TIMESTAMPTZ  NOT NULL DEFAULT now(),
  date_modification  TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT ck_utilisateur_email CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  CONSTRAINT ck_utilisateur_tel   CHECK (telephone ~ '^\+?[0-9 .]{10,20}$')
);
CREATE TRIGGER trg_utilisateur_maj BEFORE UPDATE ON utilisateur
  FOR EACH ROW EXECUTE FUNCTION maj_date_modification();

-- -----------------------------------------------------------------------------
-- PATIENT : personne reçue en consultation, gérée par un compte utilisateur.
-- Un parent peut gérer plusieurs patients (lui-même et ses enfants).
-- Pour un patient mineur, le titulaire du compte est le représentant légal (RG-08).
-- -----------------------------------------------------------------------------
CREATE TABLE patient (
  id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  utilisateur_id    BIGINT       NOT NULL REFERENCES utilisateur(id) ON DELETE CASCADE,
  nom               VARCHAR(100) NOT NULL,
  prenom            VARCHAR(100) NOT NULL,
  date_naissance    DATE         NOT NULL,
  lien              lien_patient NOT NULL DEFAULT 'MOI_MEME',
  date_creation     TIMESTAMPTZ  NOT NULL DEFAULT now(),
  date_modification TIMESTAMPTZ  NOT NULL DEFAULT now(),
  -- RG-08 : âge minimum 6 ans (vérifié aussi côté application à la date du RDV).
  -- CURRENT_DATE dans un CHECK est toléré ici car la condition ne peut que rester vraie
  -- avec le temps (un patient valide aujourd'hui le reste demain).
  CONSTRAINT ck_patient_naissance CHECK (date_naissance <= CURRENT_DATE - INTERVAL '6 years'
                                     AND date_naissance >  DATE '1900-01-01')
);
CREATE INDEX ix_patient_utilisateur ON patient(utilisateur_id);
-- Un seul patient "MOI_MEME" par compte
CREATE UNIQUE INDEX ux_patient_moi_meme ON patient(utilisateur_id) WHERE lien = 'MOI_MEME';
CREATE TRIGGER trg_patient_maj BEFORE UPDATE ON patient
  FOR EACH ROW EXECUTE FUNCTION maj_date_modification();

-- -----------------------------------------------------------------------------
-- PRESTATION : type de consultation proposé
-- -----------------------------------------------------------------------------
CREATE TABLE prestation (
  id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  libelle              VARCHAR(150) NOT NULL,
  slug                 VARCHAR(150) NOT NULL UNIQUE,
  description          TEXT,
  duree_minutes        SMALLINT     NOT NULL,
  tarif_centimes       INTEGER      NOT NULL,
  validation_requise   BOOLEAN      NOT NULL DEFAULT false,  -- RG-10
  reservable_en_ligne  BOOLEAN      NOT NULL DEFAULT true,
  actif                BOOLEAN      NOT NULL DEFAULT true,
  ordre_affichage      SMALLINT     NOT NULL DEFAULT 0,
  date_creation        TIMESTAMPTZ  NOT NULL DEFAULT now(),
  date_modification    TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT ck_prestation_duree CHECK (duree_minutes BETWEEN 15 AND 240),
  CONSTRAINT ck_prestation_tarif CHECK (tarif_centimes >= 0)
);
CREATE TRIGGER trg_prestation_maj BEFORE UPDATE ON prestation
  FOR EACH ROW EXECUTE FUNCTION maj_date_modification();

-- -----------------------------------------------------------------------------
-- PREREQUIS : association réflexive sur PRESTATION (RG-05)
-- "Pour réserver <prestation>, le patient doit avoir honoré <prestation_requise>"
-- -----------------------------------------------------------------------------
CREATE TABLE prestation_prerequis (
  prestation_id          BIGINT NOT NULL REFERENCES prestation(id) ON DELETE CASCADE,
  prestation_requise_id  BIGINT NOT NULL REFERENCES prestation(id) ON DELETE RESTRICT,
  PRIMARY KEY (prestation_id, prestation_requise_id),
  CONSTRAINT ck_prerequis_different CHECK (prestation_id <> prestation_requise_id)
);

-- -----------------------------------------------------------------------------
-- FORMULE : offre groupée en plusieurs séances (ex. bilan complet, RG-06)
-- -----------------------------------------------------------------------------
CREATE TABLE formule (
  id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  libelle                VARCHAR(150) NOT NULL,
  slug                   VARCHAR(150) NOT NULL UNIQUE,
  description            TEXT,
  tarif_global_centimes  INTEGER      NOT NULL CHECK (tarif_global_centimes >= 0),
  actif                  BOOLEAN      NOT NULL DEFAULT true
);

-- COMPOSER : association porteuse FORMULE <-> PRESTATION avec l'ordre des étapes
CREATE TABLE formule_etape (
  formule_id     BIGINT   NOT NULL REFERENCES formule(id) ON DELETE CASCADE,
  ordre          SMALLINT NOT NULL CHECK (ordre >= 1),
  prestation_id  BIGINT   NOT NULL REFERENCES prestation(id) ON DELETE RESTRICT,
  PRIMARY KEY (formule_id, ordre)
);

-- SUIVI : un patient engagé dans une formule
CREATE TABLE suivi_formule (
  id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  patient_id             BIGINT       NOT NULL REFERENCES patient(id) ON DELETE CASCADE,
  formule_id             BIGINT       NOT NULL REFERENCES formule(id) ON DELETE RESTRICT,
  statut                 statut_suivi NOT NULL DEFAULT 'EN_COURS',
  tarif_applique_centimes INTEGER     NOT NULL,   -- figé au moment de l'engagement
  date_debut             TIMESTAMPTZ  NOT NULL DEFAULT now(),
  date_fin               TIMESTAMPTZ
);
CREATE INDEX ix_suivi_patient ON suivi_formule(patient_id);

-- -----------------------------------------------------------------------------
-- RENDEZ_VOUS
-- -----------------------------------------------------------------------------
CREATE TABLE rendez_vous (
  id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  patient_id              BIGINT      NOT NULL REFERENCES patient(id) ON DELETE CASCADE,
  prestation_id           BIGINT      NOT NULL REFERENCES prestation(id) ON DELETE RESTRICT,
  suivi_formule_id        BIGINT      REFERENCES suivi_formule(id) ON DELETE SET NULL,
  debut                   TIMESTAMPTZ NOT NULL,
  fin                     TIMESTAMPTZ NOT NULL,
  statut                  statut_rdv  NOT NULL DEFAULT 'EN_ATTENTE',
  origine                 origine_rdv NOT NULL DEFAULT 'EN_LIGNE',
  tarif_applique_centimes INTEGER     NOT NULL,   -- figé : un changement de tarif n'impacte pas les RDV pris
  rappel_envoye_le        TIMESTAMPTZ,            -- RG-11
  annule_le               TIMESTAMPTZ,
  date_creation           TIMESTAMPTZ NOT NULL DEFAULT now(),
  date_modification       TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT ck_rdv_chrono CHECK (fin > debut),
  CONSTRAINT ck_rdv_annulation CHECK (
    (statut IN ('ANNULE_PATIENT','ANNULE_PRATICIEN')) = (annule_le IS NOT NULL)),
  -- RG-03 : deux RDV actifs ne peuvent pas se chevaucher (garanti par la base)
  CONSTRAINT ex_rdv_chevauchement EXCLUDE USING gist (
    tstzrange(debut, fin, '[)') WITH &&
  ) WHERE (statut IN ('EN_ATTENTE', 'CONFIRME'))
);
CREATE INDEX ix_rdv_patient ON rendez_vous(patient_id);
CREATE INDEX ix_rdv_debut   ON rendez_vous(debut);
CREATE INDEX ix_rdv_rappel  ON rendez_vous(debut) WHERE statut = 'CONFIRME' AND rappel_envoye_le IS NULL;
CREATE TRIGGER trg_rdv_maj BEFORE UPDATE ON rendez_vous
  FOR EACH ROW EXECUTE FUNCTION maj_date_modification();

-- -----------------------------------------------------------------------------
-- HORAIRE_HEBDOMADAIRE : plages de travail récurrentes (RG-01)
-- -----------------------------------------------------------------------------
CREATE TABLE horaire_hebdomadaire (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  jour_semaine  SMALLINT NOT NULL CHECK (jour_semaine BETWEEN 1 AND 7),  -- 1 = lundi (ISO 8601)
  heure_debut   TIME     NOT NULL,
  heure_fin     TIME     NOT NULL,
  valide_du     DATE     NOT NULL DEFAULT CURRENT_DATE,
  valide_au     DATE,
  CONSTRAINT ck_horaire_heures CHECK (heure_fin > heure_debut),
  CONSTRAINT ck_horaire_validite CHECK (valide_au IS NULL OR valide_au >= valide_du)
);

-- INDISPONIBILITE : congés, absences, formations (RG-01)
CREATE TABLE indisponibilite (
  id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  debut    TIMESTAMPTZ  NOT NULL,
  fin      TIMESTAMPTZ  NOT NULL,
  libelle  VARCHAR(150),
  CONSTRAINT ck_indispo_chrono CHECK (fin > debut)
);
CREATE INDEX ix_indispo_periode ON indisponibilite USING gist (tstzrange(debut, fin, '[)'));

-- -----------------------------------------------------------------------------
-- PARAMETRE : règles métier ajustables par le praticien sans redéploiement
-- -----------------------------------------------------------------------------
CREATE TABLE parametre (
  cle          VARCHAR(80) PRIMARY KEY,
  valeur       VARCHAR(255) NOT NULL,
  description  VARCHAR(255)
);

-- -----------------------------------------------------------------------------
-- JETON : jetons à usage unique (vérification e-mail, mot de passe, annulation)
-- Seul le hash SHA-256 est stocké : une fuite de la base ne permet pas de les utiliser.
-- -----------------------------------------------------------------------------
CREATE TABLE jeton (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  utilisateur_id  BIGINT      NOT NULL REFERENCES utilisateur(id) ON DELETE CASCADE,
  rendez_vous_id  BIGINT      REFERENCES rendez_vous(id) ON DELETE CASCADE,
  type            type_jeton  NOT NULL,
  hash            CHAR(64)    NOT NULL UNIQUE,
  expire_le       TIMESTAMPTZ NOT NULL,
  utilise_le      TIMESTAMPTZ,
  date_creation   TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT ck_jeton_rdv CHECK ((type = 'ANNULATION_RDV') = (rendez_vous_id IS NOT NULL))
);
CREATE INDEX ix_jeton_utilisateur ON jeton(utilisateur_id);

-- -----------------------------------------------------------------------------
-- Contenus éditoriaux
-- -----------------------------------------------------------------------------
CREATE TABLE article (
  id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  auteur_id         BIGINT         NOT NULL REFERENCES utilisateur(id) ON DELETE RESTRICT,
  titre             VARCHAR(200)   NOT NULL,
  slug              VARCHAR(200)   NOT NULL UNIQUE,
  extrait           VARCHAR(300),
  contenu           TEXT           NOT NULL,
  statut            statut_article NOT NULL DEFAULT 'BROUILLON',
  publie_le         TIMESTAMPTZ,
  date_creation     TIMESTAMPTZ    NOT NULL DEFAULT now(),
  date_modification TIMESTAMPTZ    NOT NULL DEFAULT now(),
  CONSTRAINT ck_article_publication CHECK (statut <> 'PUBLIE' OR publie_le IS NOT NULL)
);
CREATE TRIGGER trg_article_maj BEFORE UPDATE ON article
  FOR EACH ROW EXECUTE FUNCTION maj_date_modification();

CREATE TABLE question_faq (
  id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  question         VARCHAR(300) NOT NULL,
  reponse          TEXT         NOT NULL,
  ordre_affichage  SMALLINT     NOT NULL DEFAULT 0,
  publie           BOOLEAN      NOT NULL DEFAULT true
);

-- -----------------------------------------------------------------------------
-- Vue : agenda du praticien (utilisée par le back-office)
-- -----------------------------------------------------------------------------
CREATE VIEW v_agenda AS
SELECT r.id, r.debut, r.fin, r.statut, r.origine,
       p.prenom || ' ' || p.nom          AS patient,
       p.lien,
       u.telephone                       AS telephone_contact,
       pr.libelle                        AS prestation,
       f.libelle                         AS formule
FROM rendez_vous r
JOIN patient p        ON p.id = r.patient_id
JOIN utilisateur u    ON u.id = p.utilisateur_id
JOIN prestation pr    ON pr.id = r.prestation_id
LEFT JOIN suivi_formule s ON s.id = r.suivi_formule_id
LEFT JOIN formule f   ON f.id = s.formule_id;
