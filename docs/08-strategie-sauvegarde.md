# 8. Stratégie de sauvegarde

## 8.1 Objectifs

| Indicateur | Objectif | Signification |
|---|---|---|
| **RPO** (perte de données maximale acceptable) | 24 h | Au pire, on perd les rendez-vous pris depuis la dernière sauvegarde de la nuit |
| **RTO** (durée maximale d'interruption) | 4 h | Le service doit être restauré dans la demi-journée |

Pour un cabinet tenu par une seule personne, ces objectifs sont raisonnables : en cas d'incident, les rendez-vous du jour sont aussi connus par les e-mails de confirmation, et le praticien peut prévenir ses patients par téléphone.

## 8.2 Ce qui est sauvegardé

| Donnée | Où | Importance | Fréquence |
|---|---|---|---|
| Base PostgreSQL (patients, rendez-vous, horaires, prestations) | Neon | Critique | Quotidienne + historique de restauration de Neon |
| Collections MongoDB (journaux, messages, statistiques) | MongoDB Atlas | Moyenne | Quotidienne (sauvegardes du cluster gratuit) |
| Code source, scripts SQL, configuration Docker | GitHub | Critique | À chaque commit (Git est la sauvegarde) |
| Variables d'environnement et secrets | Gestionnaire de mots de passe | Critique | À chaque changement |

Les fichiers de l'application sont reconstruits depuis GitHub : ils n'ont pas besoin d'être sauvegardés à part.

## 8.3 Règle 3-2-1

- **3 copies** des données : la base de production, la sauvegarde de l'hébergeur, l'export quotidien.
- **2 supports différents** : le service de l'hébergeur et un stockage séparé.
- **1 copie hors du site** : l'export quotidien est stocké chez un autre fournisseur que la base.

## 8.4 Mise en œuvre

```mermaid
flowchart LR
  PG[(PostgreSQL<br/>Neon)] -->|historique de restauration| N[Restauration Neon]
  GA[GitHub Actions<br/>chaque nuit à 3 h] -->|pg_dump chiffré| PG
  GA -->|fichier .dump chiffré| S[Stockage séparé<br/>artefact privé]
  MG[(MongoDB Atlas)] -->|instantané quotidien| AT[Sauvegarde Atlas]
```

1. **Export quotidien** : une tâche GitHub Actions planifiée exécute `pg_dump` chaque nuit.
2. **Chiffrement** : le fichier est chiffré (GPG) avant d'être stocké. Il contient des données personnelles.
3. **Rétention** : 7 sauvegardes quotidiennes et 4 hebdomadaires. Les plus anciennes sont supprimées automatiquement, ce qui respecte aussi les durées de conservation du RGPD.
4. **Avant chaque mise en production** qui modifie la base, un export manuel est fait.

## 8.5 Restauration

Une sauvegarde qui n'a jamais été restaurée n'est pas une sauvegarde fiable.

| Action | Fréquence |
|---|---|
| Restauration de la dernière sauvegarde dans une base de test, puis exécution du script de tests de la base | Une fois par mois, et à la fin de chaque sprint |
| Exercice complet : reconstruire le service depuis GitHub et la sauvegarde, en mesurant la durée | Avant la mise en production |

**Procédure de restauration** (détaillée dans la documentation de déploiement) :

1. Créer une nouvelle base vide.
2. Déchiffrer le fichier de sauvegarde.
3. Restaurer avec `pg_restore`.
4. Lancer le script de vérification de la base.
5. Pointer l'API vers la nouvelle base, puis vérifier le parcours de réservation.

## 8.6 Base de test

Le référentiel demande une base de test avec un jeu d'essai complet, restaurable en cas d'incident (compétence C7). La base de test est créée par les scripts du dossier `database/` : schéma, données initiales réelles du cabinet, puis données fictives de test. On peut donc la recréer à l'identique à tout moment avec `docker compose down -v && docker compose up`.
