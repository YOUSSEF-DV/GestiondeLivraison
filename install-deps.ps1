# PowerShell Script to Install All Dependencies (v4 - Final Fix)
# =============================================================

$ErrorActionPreference = "Continue"
$root = Get-Location

# --- 1. Fix JAVA_HOME and JDK detection ---
Write-Host "--- Configuring Java Environment ---" -ForegroundColor Cyan
$jdkPath = "C:\Program Files\ojdkbuild\java-17-openjdk-17.0.3.0.6-1"

if (Test-Path $jdkPath) {
    Write-Host "Found JDK at: $jdkPath" -ForegroundColor Green
    $env:JAVA_HOME = $jdkPath
    $env:Path = "$jdkPath\bin;" + $env:Path
    Write-Host "JAVA_HOME set to $env:JAVA_HOME" -ForegroundColor Gray
}
else {
    Write-Warning "JDK path $jdkPath not found. Maven might fail if JAVA_HOME is not set."
}

# --- 2. Prerequisites Check (Java & Node) ---

function Install-Prerequisite {
    param(
        [string]$Name,
        [string]$Id,
        [string]$CheckCommand
    )
    Write-Host "`n--- Checking $Name ---" -ForegroundColor Cyan
    if (Get-Command $CheckCommand -ErrorAction SilentlyContinue) {
        Write-Host "$Name is already installed and detected." -ForegroundColor Green
        return $true
    }
    
    Write-Warning "$Name not found. Attempting install via Winget..."
    try {
        winget install -e --id $Id --source winget --accept-package-agreements --accept-source-agreements
        
        # Fresh environment variables
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        if (Get-Command $CheckCommand -ErrorAction SilentlyContinue) {
            Write-Host "$Name installation verified!" -ForegroundColor Green
            return $true
        }
    }
    catch {
        Write-Warning "Auto-install failed for $Name. Manual install recommended."
    }
    return $false
}

$jdkReady = Install-Prerequisite -Name "Java JDK" -Id "Microsoft.OpenJDK.17" -CheckCommand "javac"
$nodeReady = Install-Prerequisite -Name "Node.js" -Id "OpenJS.NodeJS" -CheckCommand "node"

# --- 3. Maven Configuration ---
$mvnLocal = "$root\.maven\apache-maven-3.9.6\bin\mvn.cmd"
$mvn = if (Test-Path $mvnLocal) { $mvnLocal } else { "mvn" }
Write-Host "`nUsing Maven: $mvn" -ForegroundColor Green

# --- 4. Backend Dependencies ---
$services = @("config-service", "eureka-server", "gateway-service", "orders-service", "deliveries-service", "tracking-service")

Write-Host "`n=== Starting Backend Installation ===" -ForegroundColor Cyan
foreach ($service in $services) {
    Write-Host "`n>>> Processing $service <<<" -ForegroundColor Cyan
    if (Test-Path "$root\$service") {
        Push-Location "$root\$service"
        # Run clean install
        Start-Process -FilePath $mvn -ArgumentList "clean", "install", "-DskipTests" -Wait -NoNewWindow
        Pop-Location
    }
}

# --- 5. Frontend Dependencies ---
Write-Host "`n=== Starting Frontend Installation ===" -ForegroundColor Magenta
if (Test-Path "$root\frontend") {
    Push-Location "$root\frontend"
    if (Get-Command npm -ErrorAction SilentlyContinue) {
        npm install
    }
    else {
        Write-Warning "npm not found. Skipping frontend modules."
    }
    Pop-Location
}

Write-Host "`n=== All Steps Processed ===" -ForegroundColor Green
Write-Host "If you installed something new, restart your terminal."
Write-Host "Now run: powershell -ExecutionPolicy Bypass -File .\start-xampp-dev.ps1"
