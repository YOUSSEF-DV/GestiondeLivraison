# 🚀 Démarrage des Microservices (SANS DOCKER)

## Démarrage Automatique (Recommandé)

**Clic droit sur le fichier** `start-all-services.ps1` → **Exécuter avec PowerShell**

Ce script ouvrira **3 terminaux** automatiquement, un pour chaque service.

---

## Démarrage Manuel

Si vous préférez démarrer manuellement, ouvrez **3 terminaux PowerShell** :

### Terminal 1 - Orders Service
```powershell
cd "c:\Users\nasse\OneDrive\Bureau\Gestion de Livraison\orders-service"
.\start.ps1
```

### Terminal 2 - Deliveries Service  
```powershell
cd "c:\Users\nasse\OneDrive\Bureau\Gestion de Livraison\deliveries-service"
.\start.ps1
```

### Terminal 3 - Tracking Service
```powershell
cd "c:\Users\nasse\OneDrive\Bureau\Gestion de Livraison\tracking-service"
.\start.ps1
```

---

## Vérification

Une fois les services démarrés, accédez à :

| Service | Swagger UI | Console H2 |
|---------|------------|------------|
| **Orders** | http://localhost:8082/swagger-ui.html | http://localhost:8082/h2-console |
| **Deliveries** | http://localhost:8083/swagger-ui.html | http://localhost:8083/h2-console |
| **Tracking** | http://localhost:8084/swagger-ui.html | http://localhost:8084/h2-console |

---

## Prérequis

- ✅ Java 17 installé
- ✅ Maven installé (vérifier avec `mvn -v`)
- ✅ Ports 8082, 8083, 8084 disponibles

---

## Résolution de Problèmes

### Maven non trouvé
Si le message "Maven n'est pas installé" apparaît:
1. Installer Maven depuis https://maven.apache.org/download.cgi
2. Ajouter Maven au PATH système
3. Redémarrer PowerShell

### Port déjà utilisé
Si un port est déjà utilisé, arrêter l'application qui l'utilise ou modifier le port dans `application.yml`

---

## Arrêt des Services

Appuyez sur **Ctrl+C** dans chaque terminal pour arrêter le service correspondant.
