# 7. Stratégie de sécurité

## 7.1 Ce qu'on protège

| Bien à protéger | Sensibilité | Pourquoi |
|---|---|---|
| Identité et coordonnées des patients | Élevée | Données personnelles. Le fait de consulter un neuropsychologue peut révéler une information sensible. |
| Patients mineurs | Élevée | Données d'enfants, protection renforcée |
| Agenda et rendez-vous | Moyenne | Révèlent qui vient, quand et pour quelle prestation |
| Comptes (e-mails, mots de passe) | Élevée | Un compte volé donne accès aux rendez-vous d'une famille |
| Back-office du praticien | Critique | Accès à toutes les données |
| Disponibilité du service | Moyenne | Sans réservation en ligne, retour au téléphone |

**Principe de base : minimiser les données.** L'application ne stocke **aucune donnée de santé** : ni motif de consultation, ni diagnostic, ni résultat de test, ni compte rendu. Elle n'entre donc pas dans le champ de l'hébergement de données de santé (certification HDS), et une fuite aurait moins de conséquences.

## 7.2 Menaces et mesures (OWASP Top 10)

| Risque OWASP | Exemple dans le projet | Mesures |
|---|---|---|
| **A01 · Contrôle d'accès défaillant** | Un patient modifie l'identifiant dans l'URL pour voir le rendez-vous d'un autre | Vérification côté serveur, sur chaque route, que la ressource appartient à l'utilisateur. Rôles PATIENT et PRATICIEN contrôlés par un middleware. Refus par défaut. |
| **A02 · Défaillances cryptographiques** | Mots de passe lisibles en cas de fuite | Mots de passe hachés avec **Argon2id**. Jetons (e-mail, réinitialisation, annulation) stockés sous forme de hash SHA-256. HTTPS obligatoire, HSTS. |
| **A03 · Injection** | `'; DROP TABLE patient; --` dans un champ | **Requêtes SQL paramétrées** uniquement. Validation des entrées avec un schéma (Zod). Échappement automatique par React contre le XSS. Pas d'opérateurs MongoDB venant de l'utilisateur. |
| **A04 · Conception non sécurisée** | Double réservation par deux requêtes simultanées | Règles métier garanties par la base (contrainte d'exclusion, CHECK). Limite de deux rendez-vous en attente par compte. |
| **A05 · Mauvaise configuration** | Messages d'erreur qui révèlent la pile technique | En-têtes de sécurité avec **Helmet** (CSP, X-Frame-Options…). CORS limité au domaine du front. Erreurs génériques en production. Pas de compte par défaut. |
| **A06 · Composants vulnérables** | Une dépendance npm avec une faille connue | `npm audit` et **Dependabot** dans la CI. Images Docker officielles et mises à jour. |
| **A07 · Authentification défaillante** | Attaque par force brute sur la connexion | Limitation du nombre de tentatives (`express-rate-limit`) et blocage temporaire du compte. Politique de mot de passe conforme aux recommandations de la CNIL. Vérification de l'e-mail. Message identique si l'e-mail existe ou non. |
| **A08 · Intégrité des données et du logiciel** | Code modifié avant le déploiement | Branche `main` protégée, déploiement uniquement depuis la CI. Fichier de verrouillage des dépendances versionné. |
| **A09 · Journalisation insuffisante** | Une attaque passe inaperçue | Journal de sécurité dans MongoDB : connexions réussies et échouées, blocages, actions du back-office. Adresses IP hachées. Conservation 12 mois. |
| **A10 · Falsification de requête côté serveur (SSRF)** | — | L'API n'appelle aucune URL fournie par l'utilisateur. |

### Envoi de photos (galerie, page Qui suis-je)

L'envoi de fichiers est une source classique de failles. Mesures prévues :

- envoi réservé au praticien connecté ;
- types acceptés limités à JPEG, PNG et WebP, vérifiés sur le **contenu réel** du fichier et pas seulement sur son extension ;
- taille maximale de 5 Mo ;
- image **ré-encodée** côté serveur (bibliothèque sharp), ce qui supprime les métadonnées (position GPS, appareil) et tout contenu caché ;
- nom de fichier généré par le serveur, jamais celui fourni par l'utilisateur.

### Invitations aux parcours de bilan

- Lien à usage unique, valable 30 jours, contenant un jeton aléatoire long.
- Seul le hash du jeton est stocké en base.
- Le jeton est invalidé dès son utilisation.

## 7.3 Authentification et sessions

```mermaid
sequenceDiagram
  actor U as Utilisateur
  participant F as Front
  participant A as API
  participant DB as PostgreSQL
  U->>F: E-mail + mot de passe
  F->>A: POST /api/auth/connexion (HTTPS)
  A->>A: Limite de tentatives
  A->>DB: Recherche de l'utilisateur
  A->>A: Vérification Argon2id
  alt Identifiants valides
    A-->>F: Cookie de session HttpOnly, Secure, SameSite=Strict
  else Identifiants invalides
    A->>DB: tentatives_echouees + 1 (blocage à 5)
    A-->>F: 401 « Identifiants incorrects »
  end
```

| Choix | Justification |
|---|---|
| Jeton JWT court (15 min) dans un **cookie HttpOnly** | Inaccessible au JavaScript de la page, ce qui protège du vol de session par XSS |
| Jeton de rafraîchissement, avec rotation à chaque usage | Permet de rester connecté sans allonger la durée de vie du jeton principal |
| `SameSite=Strict` et jeton CSRF sur les formulaires | Protection contre la falsification de requêtes intersites |
| Déconnexion qui invalide le jeton côté serveur | Une session volée ne reste pas utilisable après la déconnexion |

## 7.4 Sécurité par couche

| Couche | Mesures |
|---|---|
| **Front (React)** | Aucune donnée sensible en `localStorage`. Validation des formulaires (confort de l'utilisateur, jamais suffisante seule). Content Security Policy. |
| **API (routes et contrôleurs)** | Validation de toutes les entrées, authentification, contrôle des rôles, limitation du débit. |
| **Services métier** | Vérification des règles (prérequis, délais, propriété des données). |
| **Accès aux données** | Requêtes paramétrées, compte de base de données avec des droits minimaux (pas de droit DROP). |
| **Base de données** | Contraintes d'intégrité, connexion chiffrée (SSL), pas d'accès public direct. |
| **Infrastructure** | HTTPS, secrets dans des variables d'environnement (jamais dans Git), images Docker officielles. |

## 7.5 RGPD

| Exigence | Mise en œuvre |
|---|---|
| Base légale et consentement | Case de consentement à la création du compte et à l'envoi d'un message. Date du consentement enregistrée. |
| Minimisation | Aucune donnée de santé. Seules les données nécessaires au rendez-vous sont collectées. |
| Droit d'accès et de rectification | Modification des informations depuis l'espace patient |
| Droit à l'effacement | Suppression du compte depuis l'espace patient, en cascade sur les patients, les rendez-vous et les jetons |
| Durées de conservation | Données patient : 3 ans après le dernier rendez-vous. Messages et journaux : 12 mois, avec suppression automatique. |
| Hébergement | Serveurs situés dans l'Union européenne |
| Cookies | Uniquement les cookies nécessaires au fonctionnement, sans traceur publicitaire |
| Documentation | Registre des traitements et politique de confidentialité fournis au client |

## 7.6 Tests de sécurité prévus

- Tests automatisés : accès à la ressource d'un autre utilisateur refusé (403), injection SQL dans les champs, blocage après 5 échecs de connexion, jeton d'annulation réutilisé refusé.
- `npm audit` et Dependabot à chaque pull request.
- Scan de l'application en préproduction avec **OWASP ZAP** (outil gratuit).
- Vérification des en-têtes HTTP de sécurité.

## 7.7 Veille sécurité

- Suivi des alertes du **CERT-FR** et des avis de sécurité GitHub sur les dépendances du projet.
- Lecture de l'**OWASP Top 10** et des cheat sheets OWASP (Node.js, authentification, sessions).
- Guides de la **CNIL** pour les développeurs.
- Chaque vulnérabilité trouvée et corrigée pendant le projet est notée dans un journal, qui servira au dossier projet (exigence du référentiel).
