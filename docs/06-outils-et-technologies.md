# 6. Outils et technologies

## 6.1 Méthode de comparaison

Pour chaque choix, je compare plusieurs solutions avec une grille de critères pondérés. Les notes vont de 1 à 5 : ce sont **mes évaluations**, justifiées dans le texte. Quand un chiffre extérieur est cité, sa source est indiquée.

Critères communs à tous les choix :

- **Adéquation au besoin** du cabinet ;
- **Gratuité** : contrainte du projet, budget nul ;
- **Courbe d'apprentissage** par rapport à ce que je connais et au délai ;
- **Écosystème et communauté** : documentation, bibliothèques, aide disponible ;
- **Employabilité** : demande sur le marché, critère mis en avant par la formation.

## 6.2 Front-end

| Critère | Poids | React (Vite) | Vue.js | Angular |
|---|---|---|---|---|
| Adéquation (site + espace patient + back-office) | 3 | 5 | 5 | 4 |
| Courbe d'apprentissage | 2 | 4 | 5 | 2 |
| Écosystème | 2 | 5 | 4 | 4 |
| Employabilité | 3 | 5 | 3 | 4 |
| **Total pondéré (/50)** | | **48** | **42** | **36** |

**Choix : React avec Vite et React Router.**

- React est la bibliothèque front-end la plus utilisée : 44,7 % des répondants du Stack Overflow Developer Survey 2025, contre 18,2 % pour Angular et 17,6 % pour Vue.js.
- Angular impose un cadre complet (TypeScript, modules, RxJS) qui alourdit un projet de cette taille.
- Vue.js est plus simple à apprendre, mais moins demandé sur le marché français.
- Vite démarre et recharge beaucoup plus vite que Create React App, qui n'est plus maintenu.

## 6.3 Back-end

| Critère | Poids | Node.js + Express | NestJS | Symfony (PHP) |
|---|---|---|---|---|
| Adéquation (API REST en couches) | 3 | 4 | 5 | 5 |
| Courbe d'apprentissage | 2 | 5 | 3 | 3 |
| Même langage que le front | 2 | 5 | 5 | 1 |
| Écosystème | 1 | 5 | 4 | 5 |
| Employabilité | 2 | 5 | 3 | 4 |
| **Total pondéré (/50)** | | **47** | **41** | **36** |

**Choix : Node.js et Express.**

- Un seul langage (JavaScript) sur tout le projet : moins de changements de contexte pour un développeur seul.
- Express est léger : **je construis moi-même l'architecture en couches** (routes, contrôleurs, services, repositories). C'est plus formateur et plus facile à expliquer au jury qu'un framework qui l'impose.
- Node.js est la technologie web la plus utilisée (48,7 %) et Express arrive à 19,9 %, loin devant NestJS (6,7 %), selon le Stack Overflow Developer Survey 2025.
- NestJS aurait apporté une structure toute faite, mais avec TypeScript, les décorateurs et l'injection de dépendances, l'apprentissage est plus long pour le délai.

## 6.4 Bases de données

### Base relationnelle

| Critère | Poids | PostgreSQL | MySQL / MariaDB | SQLite |
|---|---|---|---|---|
| Empêcher les doubles réservations dans la base | 3 | 5 | 2 | 1 |
| Types utiles (dates avec fuseau, ENUM, e-mail sans casse) | 2 | 5 | 3 | 2 |
| Hébergement gratuit | 2 | 5 | 4 | 3 |
| Employabilité | 2 | 5 | 5 | 2 |
| Écosystème Node.js | 1 | 5 | 5 | 4 |
| **Total pondéré (/50)** | | **50** | **35** | **21** |

**Choix : PostgreSQL 16.**

- Sa **contrainte d'exclusion** sur des plages horaires garantit directement dans la base que deux rendez-vous ne se chevauchent pas (règle RG-03), même si deux patients valident en même temps. MySQL n'a pas d'équivalent : il faudrait le gérer dans le code, avec un risque d'erreur.
- PostgreSQL est la base la plus utilisée par les développeurs selon le Stack Overflow Developer Survey 2025.

### Base NoSQL

**Choix : MongoDB**, pour les journaux d'activité, les demandes spécifiques et les **images de la galerie** (stockées avec GridFS).

- L'hébergement gratuit de l'API (Render) n'a pas de disque permanent : un fichier enregistré sur le serveur disparaît à chaque redémarrage. Stocker les photos dans MongoDB avec GridFS règle ce problème sans service payant supplémentaire. Les photos sont redimensionnées et compressées à l'envoi, donc le volume reste faible.

- Ces données sont volumineuses, peu liées entre elles, de structure variable, et doivent expirer automatiquement. MongoDB gère tout cela nativement (index TTL).
- Les rendez-vous et les patients restent dans PostgreSQL, parce qu'ils exigent des transactions et des contraintes d'intégrité.
- Le titre demande des composants d'accès aux données SQL **et** NoSQL (compétence C8).

### Accès aux données

| Critère | Poids | Requêtes SQL paramétrées (`pg`) | Prisma | Sequelize |
|---|---|---|---|---|
| Accès à la contrainte d'exclusion et aux types PostgreSQL | 3 | 5 | 3 | 3 |
| Maîtrise et compréhension du SQL | 2 | 5 | 3 | 3 |
| Productivité | 2 | 3 | 5 | 4 |
| Protection contre les injections SQL | 3 | 5 | 5 | 5 |
| **Total pondéré (/50)** | | **46** | **40** | **38** |

**Choix : requêtes SQL paramétrées avec le pilote `pg`**, regroupées dans des repositories, et le pilote officiel `mongodb` pour MongoDB. Le schéma existe déjà en SQL natif et utilise des fonctions avancées de PostgreSQL qu'un ORM gère mal. Les requêtes paramétrées protègent des injections SQL. Je pourrai expliquer au jury chaque requête exécutée.

## 6.5 Outils de travail

| Besoin | Outil retenu | Alternatives étudiées | Justification |
|---|---|---|---|
| Éditeur | VS Code | WebStorm | Gratuit, IDE le plus utilisé (Stack Overflow Survey 2025), extensions PostgreSQL, ESLint et Docker |
| Versions | Git + GitHub | GitLab | Gratuit avec dépôts privés, intègre Issues, Projects et Actions dans un seul outil |
| Gestion de projet | GitHub Projects | Trello, Jira | Directement relié aux issues et aux pull requests. Jira est surdimensionné pour une personne seule. |
| Maquettes | Figma (offre gratuite) | Penpot | Standard du marché, composants et variables. Penpot reste une alternative open source. |
| Modélisation des données | Looping | JMerise, draw.io | Gratuit, notation Merise, génère le MLD |
| Diagrammes UML | Mermaid (dans les .md) | PlantUML, draw.io | Diagrammes versionnés avec le code et affichés directement par GitHub |
| Conteneurs | Docker + Docker Compose | Podman | Standard, gratuit pour un usage personnel ou étudiant |
| Qualité du code | ESLint + Prettier | — | Erreurs détectées avant le commit, style homogène |
| Tests | Vitest, Supertest, Playwright | Jest, Cypress | Vitest s'intègre nativement avec Vite. Playwright est gratuit et teste plusieurs navigateurs. |
| CI/CD | GitHub Actions | GitLab CI, Jenkins | Intégré à GitHub, gratuit pour les dépôts publics, sans serveur à maintenir |
| E-mails | Brevo | SendGrid, Resend | Offre gratuite de 300 e-mails par jour, société française |

## 6.6 Hébergement

| Critère | Poids | Render + Neon + MongoDB Atlas | VPS (OVH, Hetzner…) | Vercel + Supabase |
|---|---|---|---|---|
| Gratuité | 3 | 5 | 1 | 4 |
| Maintenance serveur | 2 | 5 | 2 | 5 |
| Données en Europe | 2 | 5 | 5 | 4 |
| Compatibilité avec Express et MongoDB | 2 | 5 | 5 | 2 |
| Montée en charge et fiabilité | 1 | 3 | 4 | 4 |
| **Total pondéré (/50)** | | **48** | **31** | **38** |

**Choix : Render** (front et API), **Neon** (PostgreSQL) et **MongoDB Atlas** (MongoDB), sur des régions européennes.

- Les trois ont une offre gratuite sans carte bancaire.
- Limite connue : l'API gratuite de Render se met en veille après 15 minutes sans visite, et le réveil prend environ une minute. C'est acceptable pour la soutenance. Pour l'usage réel du cabinet, une petite offre payante pourra être proposée au client.
- La base PostgreSQL gratuite de Render expire au bout de 30 jours, d'où le choix de Neon, sans expiration.

## 6.7 Synthèse de la pile technique

```mermaid
flowchart LR
  U([Navigateur]) --> F[React + Vite<br/>Render]
  F -->|API REST JSON| A[Node.js + Express<br/>Render]
  A --> PG[(PostgreSQL 16<br/>Neon)]
  A --> MG[(MongoDB<br/>Atlas)]
  A --> B[Brevo<br/>e-mails]
  G[GitHub Actions] -->|tests + déploiement| F & A
```

## Sources

- [Stack Overflow Developer Survey 2025 — Technologies](https://survey.stackoverflow.co/2025/technology/)
- [Render — Deploy for Free](https://render.com/free)
- [Neon — limites de l'offre gratuite](https://neon.com/faqs/free-plan-limits-and-quotas)
- [MongoDB Atlas — limites du cluster gratuit](https://www.mongodb.com/docs/atlas/reference/free-shared-limitations/)
- [Brevo — limites de l'offre gratuite](https://help.brevo.com/hc/en-us/articles/208580669)
