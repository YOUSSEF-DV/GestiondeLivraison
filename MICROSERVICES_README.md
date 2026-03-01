# Architecture Microservices - Gestion de Livraison

## 🏗️ Architecture

L'application a été divisée en **3 microservices indépendants** :

```
┌─────────────────────────────────────────────────────┐
│                  Microservices                      │
├─────────────────────────────────────────────────────┤
│                                                     │
│  📦 Orders Service (8082)                           │
│  ├─ Order, Package, Sender, Recipient               │
│  └─ Base: H2 (orders_db)                            │
│                                                     │
│  🚚 Deliveries Service (8083)                       │
│  ├─ Delivery, Route, Driver, Vehicle                │
│  ├─ Base: H2 (deliveries_db)                        │
│  └─ Dépend: orders-service                          │
│                                                     │
│  📍 Tracking Service (8084)                         │
│  ├─ Status, Event, Location, Proof                  │
│  ├─ Base: H2 (tracking_db)                          │
│  └─ Dépend: orders-service, deliveries-service      │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## 🚀 Démarrage Rapide

### Option 1: Démarrage avec Maven (Recommandé pour développement)

Ouvrir **3 terminaux séparés** :

**Terminal 1 - Orders Service**
```powershell
cd orders-service
mvn clean install
mvn spring-boot:run
```

**Terminal 2 - Deliveries Service**
```powershell
cd deliveries-service
mvn clean install
mvn spring-boot:run
```

**Terminal 3 - Tracking Service**
```powershell
cd tracking-service
mvn clean install
mvn spring-boot:run
```

### Option 2: Démarrage avec Docker Compose

```powershell
# Build tous les services
docker-compose build

# Démarrer tous les services
docker-compose up

# Ou en mode détaché
docker-compose up -d

# Arrêter tous les services
docker-compose down
```

## 📡 Accès aux Services

| Service | Port | Swagger UI | H2 Console |
|---------|------|------------|------------|
| **Orders** | 8082 | http://localhost:8082/swagger-ui.html | http://localhost:8082/h2-console |
| **Deliveries** | 8083 | http://localhost:8083/swagger-ui.html | http://localhost:8083/h2-console |
| **Tracking** | 8084 | http://localhost:8084/swagger-ui.html | http://localhost:8084/h2-console |

### Configuration H2 Console
- **JDBC URL**: Voir application.yml de chaque service
  - Orders: `jdbc:h2:mem:orders_db`
  - Deliveries: `jdbc:h2:mem:deliveries_db`
  - Tracking: `jdbc:h2:mem:tracking_db`
- **Username**: `sa`
- **Password**: *(vide)*

## 📦 Structure des Microservices

### Orders Service (Port 8082)
```
orders-service/
├── src/main/java/com/delivery/orders/
│   ├── entity/         # Order, Package, Sender, Recipient
│   ├── repository/     # JPA Repositories
│   ├── service/        # Business Logic
│   └── controller/     # REST Endpoints
├── pom.xml
├── Dockerfile
└── application.yml
```

**Endpoints principaux:**
- `GET/POST /api/orders` - Gestion des commandes
- `GET/POST /api/packages` - Gestion des colis
- `GET/POST /api/senders` - Gestion des expéditeurs
- `GET/POST /api/recipients` - Gestion des destinataires

### Deliveries Service (Port 8083)
```
deliveries-service/
├── src/main/java/com/delivery/deliveries/
│   ├── entity/         # Delivery, Route, Driver, Vehicle
│   ├── repository/     # JPA Repositories
│   ├── service/        # Business Logic
│   └── controller/     # REST Endpoints
├── src/main/java/com/delivery/batch/
│   ├── config/         # Spring Batch Configuration
│   └── scheduler/      # Job Scheduler
├── pom.xml
├── Dockerfile
└── application.yml
```

**Endpoints principaux:**
- `GET/POST /api/deliveries` - Gestion des livraisons
- `GET/POST /api/routes` - Gestion des itinéraires
- `GET/POST /api/drivers` - Gestion des chauffeurs
- `GET/POST /api/vehicles` - Gestion des véhicules

**Fonctionnalités:**
- ✅ Spring Batch intégré pour rapports quotidiens
- ✅ Communication REST avec orders-service

### Tracking Service (Port 8084)
```
tracking-service/
├── src/main/java/com/delivery/tracking/
│   ├── entity/         # Status, Event, Location, Proof
│   ├── repository/     # JPA Repositories
│   ├── service/        # Business Logic
│   └── controller/     # REST Endpoints
├── pom.xml
├── Dockerfile
└── application.yml
```

**Endpoints principaux:**
- `GET/POST /api/status` - Historique des statuts
- `GET/POST /api/events` - Événements de suivi
- `GET/POST /api/locations` - Géolocalisation GPS
- `GET/POST /api/proofs` - Preuves de livraison

**Fonctionnalités:**
- ✅ Communication REST avec orders-service et deliveries-service

## 🔧 Technologies Utilisées

- **Framework**: Spring Boot 3.2.0
- **Database**: H2 (une par service)
- **Documentation**: Swagger/OpenAPI
- **Build**: Maven
- **Container**: Docker
- **Batch**: Spring Batch (deliveries-service)
- **Logging**: SLF4J

## 📊 Communication Inter-Services

Les services communiquent via **REST HTTP** :

```
Tracking Service ──REST──> Orders Service
                  └──REST──> Deliveries Service

Deliveries Service ──REST──> Orders Service
```

Configuration dans `application.yml`:
```yaml
services:
  orders-service:
    url: http://localhost:8082
  deliveries-service:
    url: http://localhost:8083
```

## 🧪 Tests

### Test individuel d'un service
```powershell
cd orders-service
mvn test
```

### Test de communication inter-services

1. **Démarrer tous les services**
2. **Créer une commande** dans orders-service:
   ```bash
   POST http://localhost:8082/api/orders
   ```
3. **Créer une livraison** dans deliveries-service qui référence la commande
4. **Créer un événement de suivi** dans tracking-service

## 📝 Logs

Chaque service a des logs identifiés:
- `[ORDERS-SERVICE]` - Orders Service
- `[DELIVERIES-SERVICE]` - Deliveries Service
- `[TRACKING-SERVICE]` - Tracking Service

## 🔄 Migration depuis le Monolithe

Les 3 microservices ont été extraits du monolithe original situé dans le dossier parent. Chaque service conserve:
- ✅ Toutes les entités JPA
- ✅ Tous les repositories
- ✅ Toutes les interfaces et implémentations de services
- ✅ Tous les controllers REST
- ✅ Les validations et contraintes métier

## 🎯 Prochaines Étapes (Optionnel)

- [ ] Ajouter Spring Cloud Config pour configuration centralisée
- [ ] Implémenter Service Discovery (Eureka)
- [ ] Ajouter API Gateway
- [ ] Implémenter Circuit Breaker (Resilience4j)
- [ ] Ajouter monitoring (Prometheus + Grafana)
- [ ] Implémenter distributed tracing (Zipkin)

## 📞 Support

Pour toute question sur l'architecture ou le déploiement, consultez la documentation Swagger de chaque service.

---

**Version**: 1.0.0  
**Date**: 2025-11-25  
**Architecture**: Microservices avec communication REST
