# 3. Solutions apportées par le projet

## 3.1 Répartition avec Doctolib

Le projet **complète** Doctolib au lieu de le remplacer. Chaque outil fait ce qu'il fait le mieux :

| Prestation | Où se prend le rendez-vous | Pourquoi |
|---|---|---|
| Première consultation | **Doctolib** | Rendez-vous simple, point d'entrée de tous les patients, rappels SMS fournis |
| Accompagnement, remédiation cognitive | **Doctolib** | Séances simples et répétées |
| Bilan QI, bilan TDAH, restitution, bilan complet | **Site du cabinet** | Parcours en plusieurs séances avec un ordre imposé, que Doctolib ne gère pas |

```mermaid
flowchart LR
  A[Visiteur découvre<br/>les bilans sur le site] --> B[1re consultation<br/>réservée sur Doctolib]
  B --> C[Le praticien ouvre<br/>un parcours de bilan]
  C --> D[Le patient reçoit<br/>une invitation par e-mail]
  D --> E[Il réserve ses séances<br/>de tests sur le site]
  E --> F[Il réserve sa<br/>restitution sur le site]
```

**Comment éviter les doubles réservations sans synchronisation ?** Doctolib n'a pas d'API publique qui permettrait de synchroniser les deux agendas. La solution retenue est organisationnelle : **des plages horaires sont réservées aux bilans**. Elles sont ouvertes sur le site et fermées sur Doctolib, et inversement pour les autres plages. Les deux agendas ne peuvent donc jamais se chevaucher. Dans chaque agenda, la base de données empêche en plus toute double réservation.

## 3.2 Vue d'ensemble de l'application

| Partie | Pour qui | Rôle |
|---|---|---|
| **Site public multi-pages** | Visiteurs | Présenter les bilans, l'accompagnement, les tarifs, l'accès, et une page « Qui suis-je » (parcours du praticien et photos du cabinet) |
| **Réservation des bilans** | Patients invités | Réserver les séances de leur parcours dans le bon ordre |
| **Espace patient** | Patients | Suivre l'avancement du parcours, voir et annuler ses séances, gérer les patients du compte (ses enfants) et ses données |
| **Back-office** | Praticien | Ouvrir les parcours, gérer l'agenda des bilans et les plages horaires, traiter les demandes, gérer les contenus et la galerie photos |

## 3.3 Réponse à chaque problématique

| Problématique | Solution | Problèmes résolus |
|---|---|---|
| **A · Organisation des bilans** | Après la première consultation, le praticien ouvre un parcours en un clic. Le patient reçoit une invitation et réserve ses séances sur le site. Le système impose l'ordre : la restitution n'est réservable qu'après les séances de tests. Le patient suit son avancement dans son espace, le praticien voit tous les parcours en cours. Confirmation et rappel par e-mail pour chaque séance. | P2, P3, P4, P7, P8 |
| **B · Information et visibilité** | Une page par type de bilan (public, contenu, durée, prix, déroulé), une FAQ, une page tarifs. Une page « Qui suis-je » avec le parcours du praticien, sa photo et une galerie du cabinet (lieux, matériel de bilan, jeux). Contenus et horaires modifiables par le praticien. Référencement local. | P1, P5, P9, P10, P11 |
| **C · Demandes spécifiques** | Formulaire de demande par catégorie (question, demande d'une école, autre). Le praticien les traite dans le back-office avec un statut (nouvelle, en cours, traitée). Le téléphone reste affiché pour les urgences. | P6 |
| **D · Différenciation** | Un site à l'image du cabinet (charte issue de sa carte de visite), pédagogique, avec une réservation qui gère le parcours propre à la neuropsychologie. Le praticien reste propriétaire de ses données. | P12, P13, P14 |

## 3.4 Positionnement par rapport à l'existant

| Critère | Doctolib seul | Annuaire en ligne | Site vitrine classique | **Doctolib + ce projet** |
|---|---|---|---|---|
| Rendez-vous simples en ligne | Oui | Rarement | Non | **Oui (Doctolib)** |
| Parcours de bilan géré (invitation, ordre des séances, suivi) | Non | Non | Non | **Oui** |
| Explications détaillées sur les bilans | Courte présentation | Courte présentation | Variable | **Une page par bilan, déroulé, FAQ** |
| Présentation du praticien et du cabinet | Courte | Courte | Oui | **Page « Qui suis-je » et galerie** |
| Image personnalisée | Non, format imposé | Non | Oui | **Oui** |
| Demandes écrites suivies | Non | Parfois | Formulaire simple | **Oui, avec statuts** |

## 3.5 Réponse aux contraintes

| Contrainte | Réponse |
|---|---|
| Cohabitation avec Doctolib | Plages horaires dédiées aux bilans, fermées sur Doctolib. Liens directs vers la fiche Doctolib pour la première consultation et l'accompagnement. |
| RGPD et données sensibles | Aucune donnée de santé stockée (ni motif, ni diagnostic, ni résultat). Consentement tracé, droit à l'effacement depuis l'espace patient, durées de conservation, hébergement dans l'Union européenne. Voir la [stratégie de sécurité](07-strategie-securite.md). |
| Accessibilité | Objectif RGAA niveau AA : contrastes vérifiés dans la charte, navigation au clavier, textes courts. |
| Budget | Uniquement des outils gratuits ou open source. Seul coût éventuel : le nom de domaine. Voir les [outils](06-outils-et-technologies.md). |
| Praticien non technicien | Back-office simple. Les règles (délais, temps entre deux séances) sont des paramètres modifiables sans développeur. |

## 3.6 Hors périmètre

| Exclu | Pourquoi |
|---|---|
| Réservation de la première consultation et de l'accompagnement | Déjà assurée par Doctolib, avec rappels SMS |
| Statistiques d'activité, facturation, trésorerie | Déjà fournies par Doctolib et par l'application bancaire du praticien |
| Synchronisation automatique avec Doctolib | Pas d'API publique. Remplacée par les plages dédiées. |
| Paiement en ligne | Le règlement se fait au cabinet. |
| Téléconsultation | Le praticien ne la propose pas. |
| Dossier médical, comptes rendus | Données de santé : exigeraient un hébergeur certifié HDS. |
