# Cabinet Massio Farah — Site et réservation en ligne

Projet présenté pour le titre professionnel **Concepteur Développeur d'Applications** (RNCP 37873, niveau 6).

Application web pour le cabinet de neuropsychologie de M. Massio Farah, à Lille : un site de présentation multi-pages, la réservation des parcours de bilan (en complément de Doctolib, qui gère les premières consultations), un espace patient et un back-office pour le praticien.

> Auteur : Thomas · Démarrage : novembre 2026 · Statut : analyse et conception

## Documentation

| # | Document | Contenu |
|---|---|---|
| 1 | [Contexte et problèmes](docs/01-contexte-et-problemes.md) | Le cabinet, la situation actuelle, les problèmes constatés |
| 2 | [Problématiques](docs/02-problematiques.md) | Les problèmes regroupés en grandes problématiques |
| 3 | [Solutions](docs/03-solutions.md) | Ce que le projet apporte, périmètre et hors périmètre |
| 4 | [Besoins des utilisateurs](docs/04-besoins-utilisateurs.md) | Acteurs, user stories, diagrammes et fiches de cas d'utilisation |
| 5 | [Méthodologie](docs/05-methodologie.md) | Méthode de travail retenue et justification |
| 6 | [Outils et technologies](docs/06-outils-et-technologies.md) | Choix techniques justifiés par des comparatifs |
| 7 | [Stratégie de sécurité](docs/07-strategie-securite.md) | Menaces, mesures, RGPD |
| 8 | [Stratégie de sauvegarde](docs/08-strategie-sauvegarde.md) | Sauvegardes, restauration, objectifs |

## Compétences du titre couvertes

| Bloc | Compétence | Où dans le projet |
|---|---|---|
| 1 | C1 · Installer et configurer son environnement de travail | Docker, Git, ESLint ([outils](docs/06-outils-et-technologies.md)) |
| 1 | C2 · Développer des interfaces utilisateur | Site public (dont Qui suis-je et galerie), réservation des bilans, espace patient, back-office |
| 1 | C3 · Développer des composants métier | Parcours de bilan (invitation, ordre des séances), calcul des créneaux, annulation |
| 1 | C4 · Contribuer à la gestion d'un projet informatique | [Méthodologie](docs/05-methodologie.md), tableau Kanban, conventions Git |
| 2 | C5 · Analyser les besoins et maquetter une application | Docs 1 à 4, maquettes Figma |
| 2 | C6 · Définir l'architecture logicielle | Architecture en couches, API REST |
| 2 | C7 · Concevoir et mettre en place une base de données relationnelle | MCD, MLD, script PostgreSQL |
| 2 | C8 · Développer des composants d'accès aux données SQL et NoSQL | Repositories PostgreSQL, journaux et images (GridFS) dans MongoDB |
| 3 | C9 · Préparer et exécuter les plans de tests | Tests unitaires, d'intégration, de bout en bout |
| 3 | C10 · Préparer et documenter le déploiement | Procédure, scripts, environnements |
| 3 | C11 · Contribuer à la mise en production DevOps | CI/CD GitHub Actions, conteneurs |

## Organisation du dépôt

```
cabinet-farah/
├── docs/        ← documentation d'analyse et de conception (ce dossier)
├── database/    ← scripts PostgreSQL et MongoDB
├── backend/     ← API Express (à venir)
└── frontend/    ← application React (à venir)
```
