-- =============================================================================
--  Données initiales (référentiel réel du cabinet, d'après sa fiche Doctolib)
-- =============================================================================
BEGIN;

-- Prestations
INSERT INTO prestation (libelle, slug, description, duree_minutes, tarif_centimes, validation_requise, ordre_affichage) VALUES
 ('Première consultation', 'premiere-consultation',
  'Entretien initial pour comprendre la demande, retracer le parcours et définir les évaluations utiles.',
  45, 5000, true, 1),
 ('Bilan psychométrique QI (WISC / WAIS)', 'bilan-qi',
  'Évaluation du fonctionnement intellectuel et exploration du haut potentiel (HPI/THPI).',
  90, 20000, false, 2),
 ('Bilan attentionnel TDAH', 'bilan-tdah',
  'Exploration de l''attention, de la concentration et des fonctions exécutives.',
  90, 20000, false, 3),
 ('Séance de restitution', 'restitution',
  'Présentation des résultats, remise du compte rendu et pistes d''accompagnement.',
  45, 5000, false, 4),
 ('Accompagnement thérapeutique ou remédiation cognitive', 'accompagnement',
  'Séance individuelle de suivi thérapeutique ou d''entraînement cognitif.',
  45, 5000, false, 5);

-- Prérequis (RG-05) : bilans après une première consultation, restitution après un bilan
INSERT INTO prestation_prerequis (prestation_id, prestation_requise_id)
SELECT p.id, r.id FROM prestation p, prestation r
WHERE (p.slug, r.slug) IN (('bilan-qi','premiere-consultation'),
                           ('bilan-tdah','premiere-consultation'),
                           ('accompagnement','premiere-consultation'));
-- La restitution exige au moins un bilan : traité côté service (prérequis "l'un ou l'autre")

-- Formule bilan complet (RG-06) : 50 + 200 + 200 + 50 = 500 €
INSERT INTO formule (libelle, slug, description, tarif_global_centimes) VALUES
 ('Bilan complet', 'bilan-complet',
  'Première consultation, bilan QI, bilan TDAH et séance de restitution.', 50000);

INSERT INTO formule_etape (formule_id, ordre, prestation_id)
SELECT f.id, e.ordre, p.id
FROM formule f
CROSS JOIN (VALUES (1,'premiere-consultation'),(2,'bilan-qi'),(3,'bilan-tdah'),(4,'restitution')) AS e(ordre, slug)
JOIN prestation p ON p.slug = e.slug
WHERE f.slug = 'bilan-complet';

-- Horaires : du lundi (1) au samedi (6), 9h-13h et 14h-19h
INSERT INTO horaire_hebdomadaire (jour_semaine, heure_debut, heure_fin, valide_du)
SELECT j, h.debut, h.fin, DATE '2026-01-01'
FROM generate_series(1, 6) AS j
CROSS JOIN (VALUES (TIME '09:00', TIME '13:00'), (TIME '14:00', TIME '19:00')) AS h(debut, fin);

-- Paramètres des règles métier (valeurs "à valider" du cahier des charges)
INSERT INTO parametre (cle, valeur, description) VALUES
 ('tampon_minutes',            '15', 'RG-02 : temps entre deux rendez-vous'),
 ('delai_min_reservation_h',   '24', 'RG-04 : réservation au plus tard X heures avant'),
 ('horizon_max_reservation_j', '60', 'RG-04 : réservation au plus tôt X jours avant'),
 ('delai_annulation_h',        '48', 'RG-07 : annulation en ligne jusqu''à X heures avant'),
 ('rappel_avant_h',            '24', 'RG-11 : envoi du rappel X heures avant'),
 ('max_rdv_non_confirmes',     '2',  'RG-12 : nombre max de RDV en attente par compte'),
 ('pas_creneaux_minutes',      '15', 'Granularité des créneaux proposés');

-- Compte praticien (le hash est remplacé au premier déploiement par une commande dédiée)
INSERT INTO utilisateur (email, mot_de_passe_hash, role, nom, prenom, telephone, email_verifie_le, consentement_le)
VALUES ('contact@cabinet-farah.example', '$argon2id$A_REMPLACER', 'PRATICIEN',
        'FARAH', 'Massio', '07 67 69 67 69', now(), now());

-- FAQ
INSERT INTO question_faq (question, reponse, ordre_affichage) VALUES
 ('Les consultations sont-elles remboursées ?',
  'Les consultations ne sont pas remboursées par l''Assurance Maladie. Certaines mutuelles prennent en charge une partie des séances : renseignez-vous auprès de la vôtre.', 1),
 ('À partir de quel âge recevez-vous les enfants ?',
  'Le cabinet reçoit les enfants à partir de 6 ans, les adolescents et les adultes.', 2),
 ('Comment se déroule un bilan ?',
  'Le bilan commence par une première consultation, se poursuit par une ou plusieurs séances de tests, puis se termine par une séance de restitution avec remise d''un compte rendu.', 3),
 ('Quels moyens de paiement acceptez-vous ?',
  'Espèces, carte bancaire et virement bancaire, au cabinet.', 4),
 ('Le cabinet est-il accessible ?',
  'Le cabinet est en rez-de-chaussée, sans ascenseur. Un parking payant se trouve à proximité.', 5);

COMMIT;
