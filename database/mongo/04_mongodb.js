// =============================================================================
//  Cabinet Massio Farah - Collections MongoDB (données non relationnelles)
//  Exécution : mongosh "mongodb://localhost:27017/cabinet" 04_mongodb.js
// =============================================================================
//  Pourquoi MongoDB ici ?
//   - journal_activite : volume élevé, écriture seule, structure variable selon
//     l'action (connexion, modification d'agenda...), expiration automatique.
//   - messages_contact : documents autonomes, champs susceptibles d'évoluer,
//     suppression automatique au bout de 12 mois (RGPD).
//   - statistiques_visites : compteurs agrégés par jour, mis à jour par $inc.
//  Aucune donnée de santé n'est stockée.
// =============================================================================

const UN_AN = 365 * 24 * 3600;

db.createCollection("journal_activite", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["date", "type", "niveau"],
    properties: {
      date:           { bsonType: "date" },
      type:           { enum: ["CONNEXION_REUSSIE", "CONNEXION_ECHOUEE", "COMPTE_BLOQUE",
                               "RDV_CREE", "RDV_ANNULE", "RDV_MODIFIE",
                               "HORAIRES_MODIFIES", "PRESTATION_MODIFIEE",
                               "COMPTE_SUPPRIME", "ERREUR_SERVEUR"] },
      niveau:         { enum: ["INFO", "ALERTE", "ERREUR"] },
      utilisateur_id: { bsonType: ["long", "int", "null"] },   // id PostgreSQL
      ip_hash:        { bsonType: "string" },                  // IP hachée (RGPD)
      details:        { bsonType: "object" }                   // structure libre selon le type
    }
  }}
});
db.journal_activite.createIndex({ date: 1 }, { expireAfterSeconds: UN_AN }); // purge automatique
db.journal_activite.createIndex({ utilisateur_id: 1, date: -1 });
db.journal_activite.createIndex({ type: 1, date: -1 });

db.createCollection("messages_contact", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["recu_le", "nom", "email", "message", "statut", "consentement"],
    properties: {
      recu_le:      { bsonType: "date" },
      nom:          { bsonType: "string", maxLength: 100 },
      email:        { bsonType: "string", pattern: "^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$" },
      telephone:    { bsonType: "string" },
      sujet:        { enum: ["INFORMATION", "BILAN", "ACCOMPAGNEMENT", "AUTRE"] },
      message:      { bsonType: "string", maxLength: 3000 },
      statut:       { enum: ["NOUVEAU", "LU", "TRAITE"] },
      consentement: { bsonType: "bool" },
      traite_le:    { bsonType: "date" }
    }
  }}
});
db.messages_contact.createIndex({ recu_le: 1 }, { expireAfterSeconds: UN_AN });
db.messages_contact.createIndex({ statut: 1, recu_le: -1 });

db.createCollection("statistiques_visites", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["jour", "page", "vues"],
    properties: {
      jour:  { bsonType: "string", pattern: "^\\d{4}-\\d{2}-\\d{2}$" },
      page:  { bsonType: "string" },
      vues:  { bsonType: ["int", "long"], minimum: 0 },
      clics_reservation: { bsonType: ["int", "long"], minimum: 0 }
    }
  }}
});
db.statistiques_visites.createIndex({ jour: 1, page: 1 }, { unique: true });

// Exemples d'écriture depuis l'API (couche d'accès aux données) :
// db.journal_activite.insertOne({ date: new Date(), type: "CONNEXION_ECHOUEE", niveau: "ALERTE",
//                                 utilisateur_id: null, ip_hash: "…", details: { email: "…" } });
// db.statistiques_visites.updateOne({ jour: "2027-01-04", page: "/bilans/tdah" },
//                                   { $inc: { vues: 1 } }, { upsert: true });
