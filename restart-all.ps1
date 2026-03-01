# Restart All Services

function Start-Service {
    param (
        [string]$Path,
        [string]$Name,
        [int]$Port
    )
    Write-Host "Starting $Name on port $Port..." -ForegroundColor Cyan
    # Try using Maven Wrapper (mvnw) first, assuming it exists. 
    # If not, the user should be using IntelliJ.
    $Command = "cd '$Path'; if (Test-Path 'mvnw') { .\mvnw spring-boot:run } else { echo 'Maven Wrapper not found! Please use IntelliJ to run this service.'; Read-Host 'Press Enter to exit'; }"
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $Command
    Start-Sleep -Seconds 15
}

$root = "c:\Users\nasse\OneDrive\Bureau\Gestion de Livraison"

# 1. Infrastructure
Start-Service -Path "$root\config-service" -Name "Config Service" -Port 8889
Start-Service -Path "$root\eureka-server" -Name "Discovery Service (Eureka)" -Port 8761
Start-Service -Path "$root\gateway-service" -Name "Gateway Service" -Port 8888

# 2. Business Services
Start-Service -Path "$root\orders-service" -Name "Orders Service" -Port 8082
Start-Service -Path "$root\deliveries-service" -Name "Deliveries Service" -Port 8083
Start-Service -Path "$root\tracking-service" -Name "Tracking Service" -Port 8084

Write-Host "All services are starting..." -ForegroundColor Green
Write-Host "Please wait ~60 seconds for full initialization." -ForegroundColor Yellow
