# 4. Besoins des utilisateurs

## 4.1 Acteurs

| Acteur | Type | Description |
|---|---|---|
| **Visiteur** | Principal | Toute personne qui consulte le site : parent, adulte, aidant, école, professionnel qui oriente |
| **Patient** | Principal | Personne invitée à un parcours de bilan, qui possède un compte. Pour un enfant, c'est le parent (représentant légal) qui a le compte. Hérite des cas du visiteur. |
| **Praticien** | Principal | M. Farah, seul administrateur |
| **Planificateur** | Secondaire (système) | Tâche automatique : rappels, expiration des invitations, purge des données |
| **Service d'e-mail** | Secondaire (externe) | Envoie les e-mails transactionnels (Brevo) |
| **Doctolib** | Secondaire (externe) | Reçoit les visiteurs redirigés pour la première consultation et l'accompagnement |

## 4.2 Diagrammes de cas d'utilisation

### Site public

```mermaid
flowchart LR
  V([Visiteur])
  D([Doctolib])
  subgraph S[Site du cabinet]
    UC1((Consulter les bilans<br/>et les tarifs))
    UC2((Consulter Qui suis-je<br/>et la galerie))
    UC3((Consulter l'accès<br/>et les horaires))
    UC4((Envoyer une<br/>demande spécifique))
    UC5((Prendre une première<br/>consultation))
  end
  V --- UC1 & UC2 & UC3 & UC4 & UC5
  UC5 -. redirection .-> D
```

### Parcours de bilan et espace patient

```mermaid
flowchart LR
  P([Patient])
  M([Service d'e-mail])
  subgraph S[Espace patient]
    UC6((Activer son invitation<br/>et créer son compte))
    UC7((Se connecter))
    UC8((Réserver une<br/>séance de bilan))
    UC8a((Choisir<br/>un créneau libre))
    UC8b((Vérifier l'étape<br/>du parcours))
    UC9((Suivre l'avancement<br/>de son parcours))
    UC10((Annuler<br/>une séance))
    UC11((Ajouter un patient<br/>au compte · enfant))
    UC12((Modifier<br/>ses informations))
    UC13((Supprimer son compte<br/>et ses données))
    UC14((Réinitialiser<br/>son mot de passe))
  end
  P --- UC6 & UC7 & UC8 & UC9 & UC10 & UC11 & UC12 & UC13 & UC14
  UC8 -. include .-> UC8a
  UC8 -. include .-> UC8b
  UC8 -. include .-> UC7
  UC8 --- M
  UC10 --- M
  UC14 --- M
```

### Back-office du praticien

```mermaid
flowchart LR
  PR([Praticien])
  T([Planificateur])
  M([Service d'e-mail])
  subgraph S[Back-office]
    UC15((Ouvrir un parcours<br/>de bilan · invitation))
    UC16((Consulter l'agenda<br/>des bilans))
    UC17((Suivre les parcours<br/>en cours))
    UC18((Définir les plages bilans<br/>et les absences))
    UC19((Marquer une séance<br/>honorée ou non))
    UC20((Gérer les prestations<br/>et les tarifs))
    UC21((Traiter les demandes<br/>spécifiques))
    UC22((Gérer FAQ<br/>et articles))
    UC23((Gérer Qui suis-je<br/>et la galerie photos))
    UC24((Envoyer les rappels))
    UC25((Expirer les invitations<br/>et purger les données))
  end
  PR --- UC15 & UC16 & UC17 & UC18 & UC19 & UC20 & UC21 & UC22 & UC23
  T --- UC24 & UC25
  UC15 --- M
  UC24 --- M
```

## 4.3 User stories

Priorités MoSCoW : **M** indispensable, **S** important, **C** souhaitable, **W** pas dans cette version.

| ID | En tant que… | je veux… | afin de… | Prio | UC |
|---|---|---|---|---|---|
| US-01 | visiteur | comprendre chaque bilan, son déroulé et son coût | savoir si le cabinet répond à mon besoin | M | UC1 |
| US-02 | visiteur | découvrir le parcours du praticien et voir le cabinet | être en confiance avant de venir | M | UC2 |
| US-03 | visiteur | voir l'adresse, les horaires et l'accès | préparer ma venue | M | UC3 |
| US-04 | visiteur | envoyer une demande écrite | poser une question sans appeler | M | UC4 |
| US-05 | visiteur | accéder directement à la fiche Doctolib | réserver ma première consultation | M | UC5 |
| US-06 | patient | activer mon invitation et créer mon compte | accéder à mon parcours de bilan | M | UC6 |
| US-07 | patient | réserver mes séances de bilan dans le bon ordre | organiser mon bilan sans téléphoner | M | UC8 |
| US-08 | patient | voir où j'en suis dans mon parcours | savoir ce qui est fait et ce qui reste | M | UC9 |
| US-09 | patient | recevoir une confirmation et un rappel | ne pas oublier une séance | M | UC8, UC24 |
| US-10 | patient | annuler une séance | libérer le créneau si j'ai un empêchement | M | UC10 |
| US-11 | patient | gérer le compte de mon enfant | réserver pour lui en tant que représentant légal | M | UC11 |
| US-12 | patient | supprimer mon compte et mes données | exercer mon droit à l'effacement | M | UC13 |
| US-13 | praticien | ouvrir un parcours de bilan après la première consultation | que le patient réserve ses séances seul | M | UC15 |
| US-14 | praticien | définir mes plages réservées aux bilans et mes absences | ne jamais entrer en conflit avec Doctolib | M | UC18 |
| US-15 | praticien | voir l'agenda des bilans et l'avancement de chaque parcours | organiser mon travail | M | UC16, UC17 |
| US-16 | praticien | marquer une séance honorée ou non | faire avancer le parcours et suivre les absences | S | UC19 |
| US-17 | praticien | traiter les demandes spécifiques | répondre sans interrompre mes consultations | S | UC21 |
| US-18 | praticien | modifier mes prestations et tarifs | tenir le site à jour seul | S | UC20 |
| US-19 | praticien | gérer ma page Qui suis-je et la galerie photos | présenter mon cabinet | S | UC23 |
| US-20 | praticien | publier des articles et gérer la FAQ | informer et améliorer le référencement | C | UC22 |

## 4.4 Règles métier

Ces règles ont été validées par M. Farah en décembre 2026. Les valeurs chiffrées restent modifiables dans le back-office (table `parametre`).

| ID | Règle |
|---|---|
| RG-01 | Les séances de bilan ne sont proposées que dans les **plages réservées aux bilans** (fermées sur Doctolib), hors absences, et sans chevaucher une autre séance. |
| RG-02 | La durée d'une séance dépend de la prestation (45 min ou 1 h 30), plus un temps tampon de 15 min. |
| RG-03 | Deux séances actives ne peuvent jamais se chevaucher, y compris en cas de réservations simultanées. |
| RG-04 | Réservation au plus tard 24 h avant et au plus tôt 60 jours avant. |
| RG-05 | Une séance de bilan ne peut être réservée que dans un **parcours ouvert par le praticien**, après la première consultation faite sur Doctolib. |
| RG-06 | La restitution n'est réservable qu'une fois toutes les séances de tests du parcours honorées. |
| RG-07 | Le bilan complet comprend le bilan QI, le bilan TDAH et la restitution. Son tarif global de 500 € inclut la première consultation. |
| RG-08 | Annulation en ligne possible jusqu'à 48 h avant. Au-delà, il faut appeler le cabinet. |
| RG-09 | Pour un patient mineur, le titulaire du compte est le représentant légal. Âge minimum : 6 ans. |
| RG-10 | Statuts d'une séance : confirmée, annulée par le patient, annulée par le praticien, honorée, non honorée. |
| RG-11 | Une invitation est un lien à usage unique, valable 30 jours. |
| RG-12 | E-mails envoyés à la réservation, à l'annulation, et rappel 24 h avant chaque séance. |
| RG-13 | Un patient ne peut avoir qu'un seul parcours de bilan en cours à la fois. |

## 4.5 Fiches des cas d'utilisation principaux

### UC15 · Ouvrir un parcours de bilan

| | |
|---|---|
| **Acteur principal** | Praticien |
| **Acteur secondaire** | Service d'e-mail |
| **Objectif** | Permettre au patient de réserver lui-même les séances de son bilan |
| **Préconditions** | Le praticien est connecté. La première consultation a eu lieu (sur Doctolib). |
| **Règles** | RG-05, RG-07, RG-09, RG-11, RG-13 |

**Scénario nominal**

1. Le praticien clique sur « Ouvrir un parcours ».
2. Il saisit le patient (nom, prénom, date de naissance), l'adresse e-mail du titulaire du compte (le parent pour un enfant) et choisit la formule : bilan QI, bilan TDAH ou bilan complet.
3. Le système vérifie l'âge du patient (RG-09) et l'absence de parcours en cours (RG-13).
4. Le système crée le parcours avec ses étapes et génère un lien d'invitation à usage unique, valable 30 jours (RG-11).
5. Le système envoie l'invitation par e-mail.
6. Le parcours apparaît dans la liste des parcours en cours, au statut « invitation envoyée ».

**Scénarios alternatifs**

- **2a.** Le titulaire a déjà un compte : le parcours est rattaché à son compte et l'e-mail l'invite simplement à se connecter.
- **6a.** L'invitation expire sans être utilisée : le praticien peut la renvoyer.

**Exceptions**

- **3a.** Le patient a moins de 6 ans : le système refuse.
- **3b.** Le patient a déjà un parcours en cours : le système le signale et propose de l'ouvrir.

### UC6 · Activer son invitation et créer son compte

| | |
|---|---|
| **Acteur principal** | Patient (titulaire du compte) |
| **Préconditions** | Une invitation valide a été envoyée. |
| **Règles** | RG-09, RG-11 |

**Scénario nominal**

1. Le titulaire clique sur le lien de l'e-mail.
2. Le système vérifie le jeton : existant, non expiré, jamais utilisé.
3. Le système affiche le parcours proposé (patient, formule, étapes, tarif).
4. Le titulaire saisit ses coordonnées et choisit un mot de passe, puis accepte la politique de confidentialité.
5. Le système crée le compte, rattache le parcours et marque le jeton comme utilisé.
6. Le système affiche l'espace patient avec le parcours et le bouton « Réserver ma première séance ».

**Exceptions**

- **2a.** Jeton expiré ou déjà utilisé : le système l'explique et invite à contacter le cabinet.
- **4a.** Mot de passe trop faible : le système affiche les règles attendues.

### UC8 · Réserver une séance de bilan

| | |
|---|---|
| **Acteur principal** | Patient |
| **Acteur secondaire** | Service d'e-mail |
| **Préconditions** | Le patient est connecté et a un parcours en cours. |
| **Règles** | RG-01 à RG-06, RG-12 |

**Scénario nominal**

1. Depuis son parcours, le patient clique sur l'étape à réserver.
2. Le système vérifie que cette étape est réservable : séance de tests, ou restitution si toutes les séances de tests sont honorées (RG-06).
3. Le système calcule et affiche les créneaux libres de la semaine dans les plages réservées aux bilans (RG-01, RG-02, RG-04).
4. Le patient choisit un créneau.
5. Le système affiche un récapitulatif : prestation, patient, date, durée, lieu, règle d'annulation.
6. Le patient confirme.
7. Le système enregistre la séance au statut « confirmée ».
8. Le système envoie un e-mail de confirmation avec un lien d'annulation.
9. Le parcours affiché est mis à jour.

**Scénarios alternatifs**

- **3a.** Aucun créneau libre cette semaine : le patient passe à la semaine suivante, dans la limite de 60 jours.
- **4a.** Le patient change d'avis : il revient à l'étape précédente sans perdre ses choix.

**Exceptions**

- **2a.** La restitution est demandée trop tôt : l'étape reste verrouillée, avec la raison affichée.
- **7a.** Le créneau vient d'être pris (RG-03) : le système refuse, prévient le patient et réaffiche les créneaux à jour.
- **8a.** L'envoi de l'e-mail échoue : la séance reste enregistrée, l'erreur est journalisée et l'envoi est retenté.

```mermaid
sequenceDiagram
  actor P as Patient
  participant F as Front React
  participant A as API Express
  participant S as Service parcours
  participant DB as PostgreSQL
  participant M as Brevo
  P->>F: Choisit une étape et un créneau
  F->>A: POST /api/parcours/:id/seances
  A->>A: Vérifie la session et valide les données
  A->>S: reserverSeance(parcours, étape, créneau)
  S->>DB: Parcours en cours et étape réservable ? (RG-05, RG-06)
  DB-->>S: oui
  S->>DB: INSERT rendez_vous
  alt Créneau déjà pris (contrainte d'exclusion)
    DB-->>S: erreur exclusion_violation
    S-->>A: CreneauIndisponible
    A-->>F: 409 Conflict
    F-->>P: « Ce créneau vient d'être pris »
  else Créneau libre
    DB-->>S: séance créée
    S->>M: E-mail de confirmation
    S-->>A: séance
    A-->>F: 201 Created
    F-->>P: Parcours mis à jour
  end
```

### UC10 · Annuler une séance

| | |
|---|---|
| **Acteur principal** | Patient |
| **Préconditions** | La séance existe et est « confirmée ». |
| **Déclencheur** | Clic sur « Annuler » dans l'espace patient, ou sur le lien de l'e-mail |
| **Règles** | RG-08, RG-12 |

**Scénario nominal**

1. Le patient demande l'annulation.
2. Le système vérifie que la séance est à plus de 48 h.
3. Le système demande confirmation.
4. Le patient confirme.
5. Le système passe la séance en « annulée par le patient », enregistre la date et libère le créneau. L'étape du parcours redevient « à réserver ».
6. Le système envoie un e-mail au patient et prévient le praticien.

**Alternatif**

- **1a.** Le patient passe par le lien de l'e-mail sans être connecté : le système vérifie le jeton d'annulation (usage unique, non expiré), puis reprend à l'étape 2.

**Exceptions**

- **2a.** Moins de 48 h avant : le bouton est désactivé et le système affiche le numéro du cabinet.
- **1b.** Jeton invalide, expiré ou déjà utilisé : le système refuse et propose de se connecter.

### UC18 · Définir les plages bilans et les absences

| | |
|---|---|
| **Acteur principal** | Praticien |
| **Préconditions** | Le praticien est connecté. |
| **Règle** | RG-01 |

**Scénario nominal**

1. Le praticien ouvre « Plages et absences ».
2. Le système affiche les plages hebdomadaires réservées aux bilans et les absences à venir.
3. Le praticien ajoute ou modifie une plage (jour, heure de début, heure de fin), ou ajoute une absence.
4. Le système vérifie la cohérence (fin après début, plage comprise dans les horaires du cabinet).
5. Le système enregistre. Les créneaux proposés aux patients sont mis à jour.
6. Le système rappelle au praticien de fermer la même plage sur Doctolib.

**Exception**

- **5a.** Des séances existent déjà sur une plage supprimée ou pendant l'absence : le système les liste et demande s'il faut les annuler. Chaque patient concerné est alors prévenu par e-mail.

### UC24 · Envoyer les rappels

| | |
|---|---|
| **Acteur principal** | Planificateur |
| **Acteur secondaire** | Service d'e-mail |
| **Déclencheur** | Exécution automatique toutes les heures |
| **Règle** | RG-12 |

**Scénario nominal**

1. Le planificateur cherche les séances confirmées qui commencent dans moins de 24 h et dont le rappel n'a pas été envoyé.
2. Pour chacune, il envoie un e-mail de rappel.
3. Il enregistre la date d'envoi du rappel pour ne pas l'envoyer deux fois.

**Exception**

- **2a.** L'envoi échoue : la date n'est pas enregistrée, le rappel sera retenté à l'exécution suivante, et l'erreur est journalisée.
