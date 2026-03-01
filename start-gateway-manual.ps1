$jarPath = ".\gateway-service\target\gateway-service-0.0.1-SNAPSHOT.jar"

if (-not (Test-Path $jarPath)) {
    Write-Host "Erreur: Le fichier JAR n'existe pas. Veuillez lancer 'mvn package' d'abord." -ForegroundColor Red
    exit 1
}

Write-Host "Lancement du Gateway Service (Port 8888)..." -ForegroundColor Green
java -jar $jarPath
