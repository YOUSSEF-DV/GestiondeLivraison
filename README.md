# Gestion de Livraison - Application Spring Boot

Application standalone de gestion logistique pour transporteur/courrier express.

## 🚀 Démarrage Rapide

1. **Ouvrir dans IntelliJ IDEA**
   ```
   File → Open → Sélectionner ce dossier
   ```

2. **Lancer l'application**
   - Ouvrir `src/main/java/com/delivery/DeliveryApplication.java`
   - Clic droit → Run 'DeliveryApplication'

3. **Accéder à l'application**
   - **Swagger UI**: http://localhost:8081/swagger-ui/index.html
   - **H2 Console**: http://localhost:8081/h2-console
     - URL: `jdbc:h2:mem:delivery_db`
     - User: `sa`
     - Password: (vide)

## ✅ Fonctionnalités

### Service Commandes
- Gestion des commandes (Order)
- Gestion des colis avec tracking (Package)
- Gestion des expéditeurs (Sender)
- Gestion des destinataires (Recipient)

### Service Livraisons
- Gestion des livraisons (Delivery)
- Gestion des itinéraires (Route)
- Gestion des chauffeurs (Driver)
- Gestion des véhicules (Vehicle)

### Service Tracking
- Historique des statuts (Status)
- Événements de suivi (Event)
- Géolocalisation GPS (Location)
- Preuves de livraison (Proof)

### Système Batch
- Rapports quotidiens de performance (01h00)
- Export CSV dans `./reports/`

## 🗂️ Structure

```
src/main/java/com/delivery/
├── orders/          Service Commandes
│   ├── entity/      Order, Package, Sender, Recipient
│   ├── repository/  Repositories JPA
│   ├── service/     Interfaces (IService) + Implémentations
│   └── controller/  REST Controllers
├── deliveries/      Service Livraisons
│   ├── entity/      Delivery, Route, Driver, Vehicle
│   ├── repository/  Repositories JPA
│   ├── service/     Interfaces (IService) + Implémentations
│   └── controller/  REST Controllers
├── tracking/        Service Tracking
│   ├── entity/      Status, Event, Location, Proof
│   ├── repository/  Repositories JPA
│   ├── service/     Interfaces (IService) + Implémentations
│   └── controller/  REST Controllers
├── kafka/           Événements (optionnel)
├── batch/           Rapports quotidiens
└── config/          Configuration
```

## 📚 Documentation

- **API complète**: Swagger UI après démarrage
- **Vérification conformité**: [VERIFICATION_CAHIER_DES_CHARGES.md](VERIFICATION_CAHIER_DES_CHARGES.md)
- **Mode standalone**: [STANDALONE_MODE.md](STANDALONE_MODE.md)

## ⚙️ Configuration

**Base de données**: H2 en mémoire (aucune installation requise)

**Kafka**: Désactivé par défaut (mode standalone)

## 🧪 Test Rapide

Via Swagger UI:
1. POST `/api/senders` - Créer un expéditeur
2. POST `/api/recipients` - Créer un destinataire
3. POST `/api/orders` - Créer une commande
4. GET `/api/packages/tracking/{code}` - Suivre un colis

## 📊 Conformité

✅ **100%** conforme au cahier des charges
- 12 entités implémentées
- CRUD complet sur tous les services
- Flux Kafka (optionnel)
- Batch rapports quotidiens

## 🛠️ Technologies

- Spring Boot 3.2.0
- Spring Data JPA
- H2 Database
- Spring Batch
- Swagger/OpenAPI 3
- Lombok

---

**Application prête à l'emploi - aucune dépendance externe !**
