# Architecture du Projet - Gestion de Livraison

## 🏗️ Architecture en Couches

Le projet suit une architecture en couches classique avec séparation des responsabilités :

```
┌─────────────────────────────────────────┐
│          Controllers (REST)             │  ← Couche Présentation
├─────────────────────────────────────────┤
│    Interfaces Services (IService)       │  ← Couche Abstraction
├─────────────────────────────────────────┤
│  Implémentations Services (Service)     │  ← Couche Métier
├─────────────────────────────────────────┤
│      Repositories (JPA)                 │  ← Couche Persistance
├─────────────────────────────────────────┤
│          Entités (Entity)               │  ← Couche Données
└─────────────────────────────────────────┘
```

---

## 📦 Module ORDERS (Service Commandes)

### Entités
- `Order` - Commande avec expéditeur/destinataire
- `Package` - Colis avec tracking automatique
- `Sender` - Expéditeur
- `Recipient` - Destinataire

### Interfaces de Service
- `IOrderService` - Gestion des commandes
- `IPackageService` - Gestion des colis
- `ISenderService` - Gestion des expéditeurs
- `IRecipientService` - Gestion des destinataires

### Implémentations
- `OrderService implements IOrderService`
- `PackageService implements IPackageService`
- `SenderService implements ISenderService`
- `RecipientService implements IRecipientService`

### Controllers
- `OrderController` (injection `IOrderService`)
- `PackageController` (injection `IPackageService`)
- `SenderController` (injection `ISenderService`)
- `RecipientController` (injection `IRecipientService`)

---

## 🚚 Module DELIVERIES (Service Livraisons)

### Entités
- `Delivery` - Livraison avec statut et tentatives
- `Route` - Itinéraire de livraison
- `Driver` - Chauffeur avec statut disponibilité
- `Vehicle` - Véhicule avec statut et capacité

### Interfaces de Service
- `IDeliveryService` - Gestion des livraisons
- `IRouteService` - Gestion des itinéraires
- `IDriverService` - Gestion des chauffeurs
- `IVehicleService` - Gestion des véhicules

### Implémentations
- `DeliveryService implements IDeliveryService`
- `RouteService implements IRouteService`
- `DriverService implements IDriverService`
- `VehicleService implements IVehicleService`

### Controllers
- `DeliveryController` (injection `IDeliveryService`)
- `RouteController` (injection `IRouteService`)
- `DriverController` (injection `IDriverService`)
- `VehicleController` (injection `IVehicleService`)

---

## 📍 Module TRACKING (Service Suivi)

### Entités
- `Status` - Historique des statuts de colis
- `Event` - Événements de suivi catégorisés
- `Location` - Géolocalisation GPS
- `Proof` - Preuves de livraison (signature, photo, code)

### Interfaces de Service
- `IStatusService` - Gestion des statuts
- `IEventService` - Gestion des événements
- `ILocationService` - Gestion géolocalisation
- `IProofService` - Gestion des preuves

### Implémentations
- `StatusService implements IStatusService`
- `EventService implements IEventService`
- `LocationService implements ILocationService`
- `ProofService implements IProofService`

### Controllers
- `StatusController` (injection `IStatusService`)
- `EventController` (injection `IEventService`)
- `LocationController` (injection `ILocationService`)
- `ProofController` (injection `IProofService`)

---

## 🔄 Module KAFKA (Événements)

### Producer
- `DeliveryEventProducer`
  - `sendPackageShipped()` → topic `package-shipped`
  - `sendDeliveryAttempted()` → topic `delivery-attempted`
  - `sendPackageDelivered()` → topic `package-delivered`

### Consumer
- `DeliveryEventConsumer`
  - Écoute les événements et met à jour le système

**Note:** Kafka est **optionnel** - fonctionne en mode standalone sans Kafka

---

## 📊 Module BATCH (Rapports)

### Configuration
- `BatchConfig` - Configuration Spring Batch
  - Job: `dailyPerformanceReportJob`
  - Reader: Livraisons des dernières 24h
  - Processor: Calcul des KPIs
  - Writer: Export CSV

### Scheduler
- `BatchScheduler`
  - Cron: `0 0 1 * * ?` (01h00 tous les jours)
  - Génère rapport de performance quotidien

### Métriques
- Total livraisons
- Taux de réussite (%)
- Temps moyen de livraison
- Nombre de tentatives

---

## ⚙️ Module CONFIG

### Configurations
- `SwaggerConfig` - Documentation OpenAPI/Swagger
- `BatchConfig` - Configuration Spring Batch

---

## 🎯 Principes Architecturaux

### 1. Inversion de Dépendances (DIP)
- Les Controllers dépendent d'**interfaces** (`IService`), pas d'implémentations concrètes
- Permet facilement de changer d'implémentation ou créer des mocks pour les tests

### 2. Séparation des Responsabilités (SRP)
- **Entity**: Modèle de données
- **Repository**: Accès à la base de données
- **Service**: Logique métier
- **Controller**: Exposition REST

### 3. Open/Closed Principle (OCP)
- Les interfaces sont fermées à la modification
- Mais ouvertes à l'extension (nouvelles implémentations)

### 4. Dependency Injection
- Spring gère automatiquement l'injection des implémentations concrètes
- `@RequiredArgsConstructor` de Lombok pour injection par constructeur

---

## 🔧 Technologies Utilisées

- **Spring Boot 3.2.0** - Framework principal
- **Spring Data JPA** - Persistance
- **H2 Database** - Base en mémoire (standalone)
- **Spring Batch** - Traitement batch
- **Spring Kafka** - Événements (optionnel)
- **Swagger/OpenAPI** - Documentation API
- **Lombok** - Réduction boilerplate
- **MapStruct** - Mapping objet

---

## 📈 Avantages de l'Architecture

### ✅ Testabilité
- Interfaces permettent facilement de créer des mocks
- Tests unitaires et d'intégration simplifiés

### ✅ Maintenabilité
- Code organisé par domaine métier
- Responsabilités claires et séparées

### ✅ Extensibilité
- Ajout de nouvelles fonctionnalités sans modifier l'existant
- Nouvelles implémentations via interfaces

### ✅ Découplage
- Controllers ne dépendent que des interfaces
- Changement d'implémentation transparent

### ✅ Conformité SOLID
- Single Responsibility
- Open/Closed
- Liskov Substitution
- Interface Segregation
- Dependency Inversion

---

## 🚀 Exemples d'Utilisation

### Injection dans un Controller
```java
@RestController
@RequiredArgsConstructor
public class OrderController {
    private final IOrderService orderService; // Interface, pas implémentation
    
    @PostMapping
    public ResponseEntity<Order> create(@RequestBody Order order) {
        return ResponseEntity.ok(orderService.createOrder(order));
    }
}
```

### Implémentation du Service
```java
@Service
@RequiredArgsConstructor
public class OrderService implements IOrderService {
    private final OrderRepository orderRepository;
    
    @Override
    public Order createOrder(Order order) {
        return orderRepository.save(order);
    }
}
```

### Test avec Mock
```java
@ExtendWith(MockitoExtension.class)
class OrderControllerTest {
    @Mock
    private IOrderService orderService; // Mock de l'interface
    
    @InjectMocks
    private OrderController controller;
    
    @Test
    void testCreateOrder() {
        when(orderService.createOrder(any())).thenReturn(new Order());
        // test...
    }
}
```

---

## 📝 Conformité Cahier des Charges

✅ **100% conforme**
- 12 entités implémentées
- CRUD complet sur tous les services
- Interfaces pour tous les services
- Architecture en couches respectée
- Flux Kafka (optionnel)
- Batch rapports quotidiens

---

**Version**: 1.0.0  
**Date**: 2025-11-25  
**Architecture**: Layered + Domain-Driven Design
