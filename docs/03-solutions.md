# 3. Solutions apportées par le projet

## 3.1 Vue d'ensemble

Une application web composée de quatre parties :

| Partie | Pour qui | Rôle |
|---|---|---|
| **Site public multi-pages** | Visiteurs | Présenter le cabinet, les bilans, l'accompagnement, les tarifs, l'accès |
| **Réservation en ligne** | Patients | Choisir une prestation et un créneau libre, 24 h/24 |
| **Espace patient** | Patients | Voir, annuler ses rendez-vous, gérer les patients du compte (ses enfants) et ses données |
| **Back-office** | Praticien | Gérer l'agenda, les horaires, les demandes, les prestations, les messages et les contenus |

## 3.2 Réponse à chaque problématique

| Problématique | Solution | Problèmes résolus |
|---|---|---|
| **A · Accès aux rendez-vous** | Réservation en ligne en 3 étapes, avec uniquement les créneaux réellement libres. Annulation en un clic depuis l'espace patient ou le lien de l'e-mail, jusqu'à 48 h avant. Le praticien ajoute lui-même les rendez-vous pris par téléphone pour garder un seul agenda. | P1, P5, P7, P8 |
| **B · Information et orientation** | Une page par type de bilan, avec le public concerné, ce qui est évalué, la durée, le prix et le déroulé. Une FAQ. Une page tarifs claire. Un référencement local (balises, données structurées). Le système de réservation impose le bon parcours : impossible de réserver un bilan sans première consultation. | P2, P3, P6, P11 |
| **C · Fiabilité de l'agenda** | E-mail de confirmation et rappel automatique la veille. Statuts de rendez-vous (en attente, confirmé, honoré, non honoré). Horaires, absences et tarifs modifiables par le praticien dans le back-office, et répercutés partout. La base de données empêche toute double réservation. | P4, P9, P12 |
| **D · Pilotage** | Tableau de bord : rendez-vous à venir, demandes en attente, prestations les plus demandées, taux d'annulation. | P10 |

## 3.3 Réponse aux contraintes

| Contrainte | Réponse |
|---|---|
| RGPD et données sensibles | Aucune donnée de santé stockée (ni motif, ni diagnostic, ni résultat). Consentement tracé, droit à l'effacement depuis l'espace patient, durées de conservation, hébergement dans l'Union européenne. Voir la [stratégie de sécurité](07-strategie-securite.md). |
| Accessibilité | Objectif RGAA niveau AA : contrastes vérifiés dans la charte, navigation au clavier, textes courts. |
| Budget | Uniquement des outils gratuits ou open source. Seul coût éventuel : le nom de domaine. Voir les [outils](06-outils-et-technologies.md). |
| Praticien non technicien | Back-office simple. Les règles métier (délais, temps entre deux rendez-vous) sont des paramètres modifiables sans développeur. |

## 3.4 Hors périmètre

| Exclu | Pourquoi |
|---|---|
| Paiement en ligne | Le règlement se fait au cabinet. Évite la complexité et les risques liés aux paiements. |
| Téléconsultation | Le praticien ne la propose pas. |
| Dossier médical, comptes rendus | Données de santé : exigeraient un hébergeur certifié HDS. |
| Synchronisation avec Doctolib | Pas d'API ouverte pour un praticien individuel. |
