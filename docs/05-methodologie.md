# 5. Méthodologie de travail

## 5.1 Méthodes comparées

| Critère | Cycle en V / cascade | Scrum | Kanban |
|---|---|---|---|
| Principe | Phases successives : spécification, conception, développement, tests, livraison | Sprints courts et fixes, avec un incrément livré à chaque sprint | Flux continu de tâches, limite du travail en cours |
| Besoin connu et figé dès le départ | Indispensable | Non nécessaire | Non nécessaire |
| Retours du client | À la fin | À chaque sprint | En continu |
| Gestion des changements | Coûteuse | Prévue | Prévue |
| Taille d'équipe adaptée | Toutes | 3 à 9 personnes, rôles distincts (PO, Scrum Master, équipe) | Toutes, y compris une seule personne |
| Visibilité sur l'avancement | Jalons de fin de phase | Burndown, revue de sprint | Tableau, temps de cycle |
| Adapté à ce projet | Non | En partie | En partie |

## 5.2 Choix : une méthode agile, inspirée de Scrum et visualisée en Kanban

### Pourquoi pas le cycle en V

- Plusieurs règles métier (délais d'annulation, temps entre deux rendez-vous, validation des premières consultations) n'ont été fixées qu'après plusieurs échanges avec le client, et pourront encore évoluer à l'usage. Le cycle en V suppose un besoin figé dès le départ.
- Le besoin a déjà évolué pendant le cadrage : le praticien est passé à la réservation Doctolib, et le projet a été recentré sur les parcours de bilan. D'autres ajustements viendront **en voyant l'application**. Un retour en fin de projet arriverait trop tard.
- Le projet doit aussi suivre le calendrier de la formation, avec des livrables intermédiaires réguliers.

### Pourquoi pas un Scrum « pur »

Scrum suppose une équipe et trois rôles distincts. Ici, je suis seul : je joue à la fois l'équipe de développement et le Scrum Master, et le client joue le rôle de Product Owner. Les cérémonies quotidiennes (daily) n'ont pas de sens pour une personne seule.

### La méthode retenue

J'utilise **le cadre de Scrum** (backlog priorisé, sprints de deux semaines, revue avec le client) et **un tableau Kanban** pour suivre les tâches au quotidien.

| Élément | Mise en œuvre |
|---|---|
| **Product Owner** | M. Farah : il valide les priorités et les fonctionnalités livrées |
| **Backlog produit** | Les user stories du [document 4](04-besoins-utilisateurs.md), priorisées en MoSCoW, dans GitHub Issues |
| **Sprint** | 2 semaines, avec un objectif clair |
| **Planification de sprint** | En début de sprint : choix des user stories et découpage en tâches |
| **Tableau Kanban** | GitHub Projects : À faire · En cours (2 maximum) · En revue · Terminé |
| **Revue de sprint** | Démonstration à M. Farah, recueil de ses retours, mise à jour du backlog |
| **Rétrospective** | Une courte note à chaque fin de sprint : ce qui a marché, ce qui a bloqué, ce que je change |

### Définition de « terminé »

Une user story est terminée quand :

- le code est relu et fusionné dans la branche principale par une pull request ;
- les tests unitaires et d'intégration passent dans la CI ;
- ESLint ne signale aucune erreur ;
- l'interface respecte la charte et les critères d'accessibilité ;
- la fonctionnalité est déployée en préproduction et validée en revue de sprint.

## 5.3 Planning prévisionnel

| Sprint | Période | Objectif |
|---|---|---|
| 0 · Cadrage | nov. – déc. 2026 | Besoins, charte, maquettes, modèle de données |
| 1 | janv. 2027 | Environnement Docker, squelette front et back, CI, site public |
| 2 | févr. 2027 | Authentification, invitations, plages bilans, calcul des créneaux |
| 3 | mars 2027 | Réservation des séances, parcours, e-mails, espace patient |
| 4 | avr. 2027 | Back-office : agenda, parcours en cours, demandes, contenus, galerie photos |
| 5 | mai 2027 | Tests de bout en bout, sécurité, recette avec le client, mise en production |
| — | juin 2027 | Dossier projet, présentation, passage blanc (25/06) |

## 5.4 Conventions Git

| Sujet | Convention |
|---|---|
| Modèle de branches | **GitHub Flow** : `main` toujours déployable et protégée, une branche par fonctionnalité (`feat/reservation-creneaux`), fusion par pull request |
| Messages de commit | **Conventional Commits** : `feat(reservation): calcul des créneaux libres`, `fix(auth): expiration du jeton`, `test`, `docs`, `chore`, `ci` |
| Issues | Une issue par user story, liée à la pull request qui la ferme |
| Versions | Étiquettes de version à chaque fin de sprint (`v0.1.0`, `v0.2.0`…) |

**Pourquoi GitHub Flow plutôt que Git Flow** : Git Flow (branches `develop`, `release`, `hotfix`) est pensé pour des équipes qui gèrent plusieurs versions en parallèle. Pour un développeur seul qui livre en continu, GitHub Flow est plus simple, et il colle bien à la CI/CD.
