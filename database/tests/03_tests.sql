-- =============================================================================
--  Tests des contraintes de la base (données fictives, annulées en fin de script)
--  Exécution : psql -v ON_ERROR_STOP=1 -f 03_tests.sql
-- =============================================================================
BEGIN;

INSERT INTO utilisateur (email, mot_de_passe_hash, nom, prenom, telephone, consentement_le)
VALUES ('parent.test@example.com', '$argon2id$test', 'Testeur', 'Alex', '06 00 00 00 00', now());

INSERT INTO patient (utilisateur_id, nom, prenom, date_naissance, lien)
SELECT id, 'Testeur', 'Alex', DATE '1985-04-12', 'MOI_MEME' FROM utilisateur WHERE email = 'parent.test@example.com';
INSERT INTO patient (utilisateur_id, nom, prenom, date_naissance, lien)
SELECT id, 'Testeur', 'Lou', DATE '2016-09-03', 'ENFANT' FROM utilisateur WHERE email = 'parent.test@example.com';

-- RDV de référence : lundi 4 janvier 2027, 9h00-9h45
INSERT INTO rendez_vous (patient_id, prestation_id, debut, fin, statut, tarif_applique_centimes)
SELECT p.id, pr.id, '2027-01-04 09:00+01', '2027-01-04 09:45+01', 'CONFIRME', pr.tarif_centimes
FROM patient p, prestation pr WHERE p.prenom = 'Lou' AND pr.slug = 'premiere-consultation';

-- T1 (RG-03) : un RDV qui chevauche doit être refusé par la base
DO $$
BEGIN
  INSERT INTO rendez_vous (patient_id, prestation_id, debut, fin, tarif_applique_centimes)
  SELECT p.id, pr.id, '2027-01-04 09:30+01', '2027-01-04 10:15+01', 5000
  FROM patient p, prestation pr WHERE p.prenom = 'Alex' AND pr.slug = 'premiere-consultation';
  RAISE EXCEPTION 'ECHEC T1 : chevauchement accepté';
EXCEPTION WHEN exclusion_violation THEN
  RAISE NOTICE 'OK T1 : chevauchement refusé (RG-03)';
END $$;

-- T2 : un RDV qui commence à la fin du précédent est accepté (intervalle [debut, fin) )
DO $$
BEGIN
  INSERT INTO rendez_vous (patient_id, prestation_id, debut, fin, tarif_applique_centimes)
  SELECT p.id, pr.id, '2027-01-04 09:45+01', '2027-01-04 10:30+01', 5000
  FROM patient p, prestation pr WHERE p.prenom = 'Alex' AND pr.slug = 'premiere-consultation';
  RAISE NOTICE 'OK T2 : RDV contigu accepté';
END $$;

-- T3 : un créneau libéré par une annulation est de nouveau réservable
UPDATE rendez_vous SET statut = 'ANNULE_PATIENT', annule_le = now()
WHERE debut = '2027-01-04 09:00+01';
DO $$
BEGIN
  INSERT INTO rendez_vous (patient_id, prestation_id, debut, fin, tarif_applique_centimes)
  SELECT p.id, pr.id, '2027-01-04 09:00+01', '2027-01-04 09:45+01', 5000
  FROM patient p, prestation pr WHERE p.prenom = 'Lou' AND pr.slug = 'premiere-consultation';
  RAISE NOTICE 'OK T3 : créneau annulé de nouveau réservable';
END $$;

-- T4 : statut annulé sans date d'annulation refusé
DO $$
BEGIN
  UPDATE rendez_vous SET statut = 'ANNULE_PRATICIEN' WHERE debut = '2027-01-04 09:45+01';
  RAISE EXCEPTION 'ECHEC T4';
EXCEPTION WHEN check_violation THEN
  RAISE NOTICE 'OK T4 : annulation sans date refusée';
END $$;

-- T5 (RG-08) : patient de moins de 6 ans refusé
DO $$
BEGIN
  INSERT INTO patient (utilisateur_id, nom, prenom, date_naissance, lien)
  SELECT id, 'Testeur', 'Bébé', CURRENT_DATE - INTERVAL '2 years', 'ENFANT'
  FROM utilisateur WHERE email = 'parent.test@example.com';
  RAISE EXCEPTION 'ECHEC T5';
EXCEPTION WHEN check_violation THEN
  RAISE NOTICE 'OK T5 : patient de moins de 6 ans refusé';
END $$;

-- T6 : e-mail en double (casse différente) refusé grâce à CITEXT
DO $$
BEGIN
  INSERT INTO utilisateur (email, mot_de_passe_hash, nom, prenom, telephone, consentement_le)
  VALUES ('PARENT.Test@example.com', 'x', 'X', 'Y', '06 00 00 00 01', now());
  RAISE EXCEPTION 'ECHEC T6';
EXCEPTION WHEN unique_violation THEN
  RAISE NOTICE 'OK T6 : e-mail en double refusé';
END $$;

-- T7 : la formule bilan complet compte 4 étapes et son tarif = somme des prestations
DO $$
DECLARE n int; somme int; tarif int;
BEGIN
  SELECT count(*), sum(p.tarif_centimes), max(f.tarif_global_centimes) INTO n, somme, tarif
  FROM formule f JOIN formule_etape e ON e.formule_id = f.id JOIN prestation p ON p.id = e.prestation_id
  WHERE f.slug = 'bilan-complet';
  IF n = 4 AND somme = tarif THEN RAISE NOTICE 'OK T7 : bilan complet = 4 étapes, % €', tarif/100;
  ELSE RAISE EXCEPTION 'ECHEC T7 : % étapes, somme %, tarif %', n, somme, tarif; END IF;
END $$;

-- T8 (RG-05) : requête des prérequis non remplis pour Alex avant un bilan QI
DO $$
DECLARE manquant text;
BEGIN
  SELECT string_agg(req.libelle, ', ') INTO manquant
  FROM prestation_prerequis pp
  JOIN prestation cible ON cible.id = pp.prestation_id AND cible.slug = 'bilan-qi'
  JOIN prestation req   ON req.id = pp.prestation_requise_id
  WHERE NOT EXISTS (
    SELECT 1 FROM rendez_vous r JOIN patient p ON p.id = r.patient_id
    WHERE p.prenom = 'Alex' AND r.prestation_id = req.id AND r.statut = 'HONORE');
  IF manquant IS NOT NULL THEN RAISE NOTICE 'OK T8 : prérequis manquant détecté (%)', manquant;
  ELSE RAISE EXCEPTION 'ECHEC T8'; END IF;
END $$;

-- T9 : la vue agenda renvoie les RDV actifs
SELECT debut, statut, patient, prestation FROM v_agenda ORDER BY debut;

ROLLBACK;
