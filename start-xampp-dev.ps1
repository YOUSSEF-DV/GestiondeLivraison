# PowerShell Script to Start GestiondeLivraison with XAMPP
# =========================================================

$ErrorActionPreference = "Stop"
$root = Get-Location

# --- 1. Environment Check ---
Write-Host "`n=== Checking Environment ===" -ForegroundColor Cyan

# Check for Maven
$mvnGlobal = Get-Command mvn -ErrorAction SilentlyContinue
$mvnLocal = "$root\.maven\apache-maven-3.9.6\bin\mvn.cmd"
$mvn = $null

if (Test-Path $mvnLocal) {
    $mvn = $mvnLocal
    Write-Host "Using local Maven: $mvn" -ForegroundColor Green
}
elseif ($mvnGlobal) {
    $mvn = "mvn"
    Write-Host "Using global Maven." -ForegroundColor Green
}
else {
    Write-Error "Maven not found! Please ensure Maven is installed or the local .maven folder exists."
}

# Check for Node.js
$nodeAvailable = $false
if (Get-Command node -ErrorAction SilentlyContinue) {
    Write-Host "Node.js found." -ForegroundColor Green
    $nodeAvailable = $true
}
else {
    Write-Warning "Node.js not found! Frontend will be SKIPPED. Please install Node.js to use the UI."
}

# --- 2. Startup Functions ---

function Start-JavaService {
    param (
        [string]$Path,
        [string]$Name,
        [int]$Port,
        [string]$Color
    )
    if (-not (Test-Path $Path)) {
        Write-Warning "Service path not found: $Path"
        return
    }
    
    Write-Host "Starting $Name on port $Port..." -ForegroundColor $Color
    
    # Environment fix for JDK detection
    $jdkPath = "C:\Program Files\ojdkbuild\java-17-openjdk-17.0.3.0.6-1"
    $envCommand = ""
    if (Test-Path $jdkPath) {
        $envCommand = "`$env:JAVA_HOME='$jdkPath'; `$env:Path='$jdkPath\bin;' + `$env:Path; "
    }

    # Start in a new window, keep it open (-NoExit)
    # The command string now sets JAVA_HOME and Path before running Maven
    $fullCommand = "cd '$Path'; $envCommand & '$mvn' clean spring-boot:run"
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $fullCommand
}

function Start-Frontend {
    param (
        [string]$Path
    )
    if (-not (Test-Path $Path)) {
        Write-Warning "Frontend path not found: $Path"
        return
    }
    
    Write-Host "Starting Frontend..." -ForegroundColor Magenta
    # Install dependencies if node_modules missing, then run dev
    $cmd = "cd '$Path'; if (-not (Test-Path 'node_modules')) { write-host 'Installing dependencies...'; npm install }; npm run dev"
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $cmd
}

# --- 3. Execution Sequence ---

Write-Host "`n=== Step 1: Starting Eureka (Discovery) ===" -ForegroundColor Cyan
Start-JavaService -Path "$root\eureka-server" -Name "Discovery Service (Eureka)" -Port 8761 -Color "Cyan"
Write-Host "Waiting 15 seconds for Eureka to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

Write-Host "`n=== Step 2: Starting Config Service ===" -ForegroundColor Cyan
Start-JavaService -Path "$root\config-service" -Name "Config Service" -Port 8889 -Color "Cyan"
Write-Host "Waiting 20 seconds for Config Service to register and load repository..." -ForegroundColor Yellow
Start-Sleep -Seconds 20

Write-Host "`n=== Step 3: Starting Business Services ===" -ForegroundColor Cyan
# Start these in parallel (or sequential with small delays)
Start-JavaService -Path "$root\orders-service" -Name "Orders Service" -Port 8082 -Color "Green"
Start-JavaService -Path "$root\deliveries-service" -Name "Deliveries Service" -Port 8083 -Color "Green"
Start-JavaService -Path "$root\tracking-service" -Name "Tracking Service" -Port 8084 -Color "Green"
Write-Host "Waiting 30 seconds for business services to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

Write-Host "`n=== Step 4: Starting Gateway Service ===" -ForegroundColor Cyan
Start-JavaService -Path "$root\gateway-service" -Name "Gateway Service" -Port 8888 -Color "Cyan"
Write-Host "Waiting 10 seconds for Gateway..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host "`n=== Step 5: Starting Frontend ===" -ForegroundColor Cyan
if ($nodeAvailable) {
    Start-Frontend -Path "$root\frontend"
}
else {
    Write-Warning "Skipping Frontend (Node.js not found)."
}

Write-Host "`n=== All Start Commands Issued ===" -ForegroundColor Green
Write-Host "Please check the opened terminal windows for logs."
Write-Host "Ensure XAMPP (Apache & MySQL) is running!" -ForegroundColor Red
Write-Host "Access URLs:"
if ($nodeAvailable) {
    Write-Host "- Frontend: http://localhost:5173"
}
else {
    Write-Host "- Frontend: (Unavailable - Install Node.js)"
}
Write-Host "- Gateway:  http://localhost:8888"
Write-Host "- Eureka:   http://localhost:8761"
