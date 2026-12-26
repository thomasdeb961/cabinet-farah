# 4. Besoins des utilisateurs

## 4.1 Acteurs

| Acteur | Type | Description |
|---|---|---|
| **Visiteur** | Principal | Toute personne qui consulte le site : parent, adulte, aidant, professionnel qui oriente (médecin, enseignant) |
| **Patient** | Principal | Visiteur qui possède un compte. Pour un enfant, c'est le parent (représentant légal) qui a le compte. Hérite de tous les cas du visiteur. |
| **Praticien** | Principal | M. Farah, seul administrateur |
| **Planificateur** | Secondaire (système) | Tâche automatique qui envoie les rappels et purge les données expirées |
| **Service d'e-mail** | Secondaire (externe) | Envoie les e-mails transactionnels (Brevo) |

```mermaid
flowchart LR
  V([Visiteur]) --> P([Patient])
  classDef actor fill:#FBE3D3,stroke:#E2763A,color:#1F1B16
  class V,P actor
```
*Le patient est un visiteur authentifié : il peut faire tout ce que fait le visiteur.*

## 4.2 Diagrammes de cas d'utilisation

### Site public et réservation

```mermaid
flowchart LR
  V([Visiteur])
  P([Patient])
  M([Service d'e-mail])
  subgraph S[Application Cabinet Farah]
    UC1((Consulter les prestations<br/>et les tarifs))
    UC2((Consulter l'accès<br/>et les horaires))
    UC3((Envoyer un message<br/>de contact))
    UC4((Créer un compte))
    UC5((Se connecter))
    UC6((Réserver<br/>un rendez-vous))
    UC6a((Choisir<br/>un créneau libre))
    UC6b((Vérifier les<br/>prérequis du parcours))
  end
  V --- UC1 & UC2 & UC3 & UC4
  P --- UC5 & UC6
  UC6 -. include .-> UC6a
  UC6 -. include .-> UC6b
  UC6 -. include .-> UC5
  UC4 --- M
  UC6 --- M
```

### Espace patient

```mermaid
flowchart LR
  P([Patient])
  M([Service d'e-mail])
  subgraph S[Espace patient]
    UC7((Consulter<br/>ses rendez-vous))
    UC8((Annuler<br/>un rendez-vous))
    UC9((Ajouter un patient<br/>au compte · enfant))
    UC10((Modifier<br/>ses informations))
    UC11((Supprimer son compte<br/>et ses données))
    UC12((Réinitialiser<br/>son mot de passe))
  end
  P --- UC7 & UC8 & UC9 & UC10 & UC11 & UC12
  UC8 --- M
  UC12 --- M
```

### Back-office du praticien

```mermaid
flowchart LR
  PR([Praticien])
  T([Planificateur])
  M([Service d'e-mail])
  subgraph S[Back-office]
    UC13((Consulter l'agenda))
    UC14((Valider ou refuser<br/>une demande))
    UC15((Ajouter un RDV<br/>pris par téléphone))
    UC16((Définir horaires<br/>et absences))
    UC17((Gérer les prestations<br/>et les tarifs))
    UC18((Traiter les messages<br/>de contact))
    UC19((Gérer FAQ<br/>et articles))
    UC20((Consulter le<br/>tableau de bord))
    UC21((Marquer un RDV<br/>honoré ou non honoré))
    UC22((Envoyer les rappels))
    UC23((Purger les données<br/>expirées))
  end
  PR --- UC13 & UC14 & UC15 & UC16 & UC17 & UC18 & UC19 & UC20 & UC21
  T --- UC22 & UC23
  UC14 --- M
  UC22 --- M
```

## 4.3 User stories

Priorités MoSCoW : **M** indispensable, **S** important, **C** souhaitable, **W** pas dans cette version.

| ID | En tant que… | je veux… | afin de… | Prio | UC |
|---|---|---|---|---|---|
| US-01 | visiteur | consulter les prestations, leur déroulé et leurs tarifs | savoir si le cabinet répond à mon besoin | M | UC1 |
| US-02 | visiteur | voir l'adresse, les horaires et l'accès | préparer ma venue | M | UC2 |
| US-03 | visiteur | envoyer un message au cabinet | poser une question avant de réserver | M | UC3 |
| US-04 | visiteur | créer un compte | réserver et suivre mes rendez-vous | M | UC4 |
| US-05 | patient | voir les créneaux libres d'une prestation | choisir un moment qui me convient | M | UC6 |
| US-06 | patient | réserver pour moi ou pour mon enfant | obtenir un rendez-vous sans téléphoner | M | UC6, UC9 |
| US-07 | patient | recevoir une confirmation et un rappel | ne pas oublier mon rendez-vous | M | UC6, UC22 |
| US-08 | patient | annuler un rendez-vous | libérer le créneau si j'ai un empêchement | M | UC8 |
| US-09 | patient | supprimer mon compte et mes données | exercer mon droit à l'effacement | M | UC11 |
| US-10 | praticien | définir mes horaires et mes absences | que seuls mes vrais créneaux soient proposés | M | UC16 |
| US-11 | praticien | voir mon agenda par jour et par semaine | organiser mes journées | M | UC13 |
| US-12 | praticien | ajouter un rendez-vous pris par téléphone | garder un seul agenda | M | UC15 |
| US-13 | praticien | valider ou refuser une première demande | vérifier qu'elle relève de ma pratique | S | UC14 |
| US-14 | praticien | modifier mes prestations et tarifs | tenir le site à jour seul | S | UC17 |
| US-15 | praticien | traiter les messages de contact | répondre aux demandes | S | UC18 |
| US-16 | praticien | marquer un rendez-vous honoré ou non | suivre les absences | S | UC21 |
| US-17 | praticien | publier des articles et gérer la FAQ | informer et améliorer le référencement | C | UC19 |
| US-18 | praticien | consulter un tableau de bord | suivre l'activité du cabinet | C | UC20 |
| US-19 | patient | payer en ligne | régler à l'avance | W | — |

## 4.4 Règles métier

Les valeurs ci-dessous (délais, temps tampon, validation des premières consultations) ont été validées par M. Farah en décembre 2026. Elles restent modifiables dans le back-office (table `parametre`).

| ID | Règle |
|---|---|
| RG-01 | Un créneau n'est proposé que dans les horaires d'ouverture, hors absences, et s'il ne chevauche aucun rendez-vous actif. |
| RG-02 | La durée du créneau dépend de la prestation (45 min ou 1 h 30), plus un temps tampon de 15 min. |
| RG-03 | Deux rendez-vous actifs ne peuvent jamais se chevaucher, y compris en cas de réservations simultanées. |
| RG-04 | Réservation au plus tard 24 h avant et au plus tôt 60 jours avant. |
| RG-05 | Un bilan ou un accompagnement exige une première consultation honorée. Une restitution exige un bilan honoré. |
| RG-06 | Le bilan complet regroupe 4 séances dans un ordre fixe, pour un tarif global de 500 €. |
| RG-07 | Annulation en ligne possible jusqu'à 48 h avant. Au-delà, il faut appeler le cabinet. |
| RG-08 | Pour un patient mineur, le titulaire du compte est le représentant légal. Âge minimum : 6 ans. |
| RG-09 | Statuts d'un rendez-vous : en attente, confirmé, annulé par le patient, annulé par le praticien, honoré, non honoré. |
| RG-10 | Les premières consultations restent « en attente » jusqu'à validation du praticien. |
| RG-11 | E-mails envoyés à la réservation, à la confirmation, à l'annulation, et rappel 24 h avant. |
| RG-12 | Un compte ne peut pas avoir plus de deux rendez-vous en attente en même temps. |

## 4.5 Fiches des cas d'utilisation principaux

### UC6 · Réserver un rendez-vous

| | |
|---|---|
| **Acteur principal** | Patient |
| **Acteur secondaire** | Service d'e-mail |
| **Objectif** | Obtenir un rendez-vous sans téléphoner |
| **Préconditions** | Le patient est connecté. Son adresse e-mail est vérifiée. |
| **Déclencheur** | Le patient clique sur « Prendre rendez-vous » |
| **Règles** | RG-01 à RG-05, RG-08, RG-10 à RG-12 |

**Scénario nominal**

1. Le système affiche les prestations. Celles dont les prérequis ne sont pas remplis sont verrouillées, avec la raison affichée (RG-05).
2. Le patient choisit une prestation.
3. Le patient indique pour qui est le rendez-vous : lui-même ou un patient de son compte.
4. Le système calcule et affiche les créneaux libres de la semaine (RG-01, RG-02, RG-04).
5. Le patient choisit un créneau.
6. Le système affiche un récapitulatif : prestation, date, durée, tarif, lieu, règle d'annulation.
7. Le patient confirme.
8. Le système enregistre le rendez-vous avec le statut « en attente » pour une première consultation, « confirmé » sinon (RG-10).
9. Le système envoie un e-mail de confirmation contenant un lien d'annulation.
10. Le système affiche la page de confirmation.

**Scénarios alternatifs**

- **3a.** Le patient veut réserver pour un enfant qui n'est pas encore dans le compte : il l'ajoute (UC9), puis reprend à l'étape 4.
- **4a.** Aucun créneau libre cette semaine : le patient passe à la semaine suivante, dans la limite de 60 jours.
- **5a.** Le patient change d'avis : il revient à l'étape précédente sans perdre ses choix.

**Exceptions**

- **7a.** Le créneau vient d'être pris par quelqu'un d'autre (RG-03) : le système refuse l'enregistrement, prévient le patient et réaffiche les créneaux à jour.
- **7b.** Le compte a déjà deux rendez-vous en attente (RG-12) : le système refuse et explique pourquoi.
- **9a.** L'envoi de l'e-mail échoue : le rendez-vous reste enregistré, l'erreur est journalisée et l'envoi est retenté.

**Postconditions** : le rendez-vous existe, le créneau n'est plus proposé à personne, un e-mail est envoyé ou planifié.

```mermaid
sequenceDiagram
  actor P as Patient
  participant F as Front React
  participant A as API Express
  participant S as Service réservation
  participant DB as PostgreSQL
  participant M as Brevo
  P->>F: Choisit prestation et créneau
  F->>A: POST /api/rendez-vous
  A->>A: Vérifie le jeton et valide les données
  A->>S: reserver(patient, prestation, créneau)
  S->>DB: Prérequis remplis ? (RG-05)
  DB-->>S: oui
  S->>DB: INSERT rendez_vous
  alt Créneau déjà pris (contrainte d'exclusion)
    DB-->>S: erreur exclusion_violation
    S-->>A: CreneauIndisponible
    A-->>F: 409 Conflict
    F-->>P: « Ce créneau vient d'être pris »
  else Créneau libre
    DB-->>S: rendez-vous créé
    S->>M: E-mail de confirmation
    S-->>A: rendez-vous
    A-->>F: 201 Created
    F-->>P: Page de confirmation
  end
```

### UC8 · Annuler un rendez-vous

| | |
|---|---|
| **Acteur principal** | Patient |
| **Préconditions** | Le rendez-vous existe et est « en attente » ou « confirmé ». |
| **Déclencheur** | Clic sur « Annuler » dans l'espace patient, ou sur le lien de l'e-mail |
| **Règles** | RG-07, RG-11 |

**Scénario nominal**

1. Le patient demande l'annulation.
2. Le système vérifie que le rendez-vous est à plus de 48 h.
3. Le système demande confirmation.
4. Le patient confirme.
5. Le système passe le rendez-vous en « annulé par le patient », enregistre la date d'annulation et libère le créneau.
6. Le système envoie un e-mail au patient et prévient le praticien.

**Alternatif**

- **1a.** Le patient passe par le lien de l'e-mail sans être connecté : le système vérifie le jeton d'annulation (usage unique, non expiré), puis reprend à l'étape 2.

**Exceptions**

- **2a.** Moins de 48 h avant : le bouton est désactivé et le système affiche le numéro du cabinet.
- **1b.** Jeton invalide, expiré ou déjà utilisé : le système refuse et propose de se connecter.

**Postconditions** : le créneau est de nouveau proposé aux autres patients.

### UC14 · Valider ou refuser une demande

| | |
|---|---|
| **Acteur principal** | Praticien |
| **Préconditions** | Le praticien est connecté. Une première consultation est « en attente ». |
| **Règles** | RG-09, RG-10, RG-11 |

**Scénario nominal**

1. Le praticien ouvre la liste des demandes en attente.
2. Le système affiche chaque demande : patient, âge, représentant légal s'il y a lieu, prestation, date.
3. Le praticien valide une demande.
4. Le système passe le rendez-vous en « confirmé » et envoie un e-mail de confirmation.

**Alternatif**

- **3a.** Le praticien refuse : il peut ajouter un court message. Le rendez-vous passe en « annulé par le praticien », le créneau est libéré et le patient est prévenu par e-mail.

### UC16 · Définir ses horaires et ses absences

| | |
|---|---|
| **Acteur principal** | Praticien |
| **Préconditions** | Le praticien est connecté. |
| **Règles** | RG-01 |

**Scénario nominal**

1. Le praticien ouvre « Horaires et absences ».
2. Le système affiche les plages hebdomadaires actuelles et les absences à venir.
3. Le praticien ajoute une absence (dates de début et de fin, libellé).
4. Le système vérifie que la fin est après le début.
5. Le système enregistre l'absence. Les créneaux concernés ne sont plus proposés.

**Exception**

- **5a.** Des rendez-vous existent déjà pendant l'absence : le système les liste et demande au praticien s'il veut les annuler. Chaque patient concerné est alors prévenu par e-mail.

### UC22 · Envoyer les rappels

| | |
|---|---|
| **Acteur principal** | Planificateur |
| **Acteur secondaire** | Service d'e-mail |
| **Déclencheur** | Exécution automatique toutes les heures |
| **Règle** | RG-11 |

**Scénario nominal**

1. Le planificateur cherche les rendez-vous confirmés qui commencent dans moins de 24 h et dont le rappel n'a pas été envoyé.
2. Pour chacun, il envoie un e-mail de rappel.
3. Il enregistre la date d'envoi du rappel pour ne pas l'envoyer deux fois.

**Exception**

- **2a.** L'envoi échoue : la date n'est pas enregistrée, le rappel sera retenté à l'exécution suivante, et l'erreur est journalisée.
