param(
    [int]$BackendPort = 5000,
    [int]$FrontendPort = 5173
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendPath = Join-Path $root 'backend'
$frontendPath = Join-Path $root 'frontend'
$venvPath = Join-Path $backendPath 'venv'
$dbSqlPath = Join-Path $root 'database.sql'

# Resolve MySQL executable (PATH or common XAMPP location)
$mysqlExe = 'mysql'
$possibleMysql = @(
    'C:\xampp\mysql\bin\mysql.exe',
    'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe',
    'C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe'
)
foreach ($p in $possibleMysql) {
    if (Test-Path $p) { $mysqlExe = $p; break }
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Student Management System Launcher" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check MySQL
Write-Host "[1/5] Checking MySQL..." -ForegroundColor Yellow
$mysqlRunning = $false
try {
    $portCheck = Test-NetConnection -ComputerName localhost -Port 3306 -WarningAction SilentlyContinue -InformationLevel Quiet
    if ($portCheck) {
        Write-Host "  ✓ MySQL is running on port 3306" -ForegroundColor Green
        $mysqlRunning = $true
    } else {
        Write-Host "  ✗ MySQL port 3306 is not open" -ForegroundColor Red
    }
} catch {
    Write-Host "  ✗ Could not check MySQL port" -ForegroundColor Red
}

if (-not $mysqlRunning) {
    Write-Host "  → Attempting to start MySQL via XAMPP..." -ForegroundColor Yellow
    
    # Try common XAMPP paths
    $xamppPaths = @(
        "C:\xampp\xampp_start.exe",
        "C:\xampp\mysql_start.bat",
        "C:\Program Files\xampp\xampp_start.exe",
        "$env:ProgramFiles(x86)\xampp\xampp_start.exe"
    )
    
    $xamppFound = $false
    foreach ($path in $xamppPaths) {
        if (Test-Path $path) {
            Write-Host "  → Found XAMPP at: $path" -ForegroundColor Gray
            try {
                Start-Process -FilePath $path -WindowStyle Minimized -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 3
                $xamppFound = $true
                break
            } catch {
                Write-Host "  → Could not start XAMPP automatically" -ForegroundColor Yellow
            }
        }
    }
    
    if (-not $xamppFound) {
        Write-Host "  ⚠ Please start MySQL manually from XAMPP Control Panel" -ForegroundColor Yellow
        Write-Host "  → Waiting 5 seconds for you to start it..." -ForegroundColor Yellow
        Start-Sleep -Seconds 5
        
        # Re-check
        try {
            $portCheck = Test-NetConnection -ComputerName localhost -Port 3306 -WarningAction SilentlyContinue -InformationLevel Quiet
            if ($portCheck) {
                Write-Host "  ✓ MySQL is now running!" -ForegroundColor Green
                $mysqlRunning = $true
            }
        } catch {}
    }
}

if (-not $mysqlRunning) {
    Write-Host ""
    Write-Host "  ❌ MySQL is not running. Please start it manually and try again." -ForegroundColor Red
    Write-Host "  → Open XAMPP Control Panel → Click 'Start' next to MySQL" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# Step 2: Setup Python environment
Write-Host ""
Write-Host "[2/5] Setting up Python environment..." -ForegroundColor Yellow
if (-not (Test-Path $venvPath)) {
    Write-Host "  → Creating virtual environment..." -ForegroundColor Gray
    Push-Location $backendPath
    python -m venv venv
    Pop-Location
    Write-Host "  ✓ Virtual environment created" -ForegroundColor Green
} else {
    Write-Host "  ✓ Virtual environment exists" -ForegroundColor Green
}

Write-Host "  → Installing/updating dependencies..." -ForegroundColor Gray
& "$venvPath\Scripts\python.exe" -m pip install --quiet --upgrade pip 2>&1 | Out-Null
& "$venvPath\Scripts\python.exe" -m pip install --quiet -r (Join-Path $backendPath 'requirements.txt') 2>&1 | Out-Null
Write-Host "  ✓ Dependencies installed" -ForegroundColor Green

# Step 3: Check/Create database
Write-Host ""
Write-Host "[3/5] Checking database..." -ForegroundColor Yellow

# Read .env file
$envFile = Join-Path $backendPath '.env'
$dbUser = "root"
$dbPass = ""
$dbName = "student_db"

if (Test-Path $envFile) {
    $envContent = Get-Content $envFile
    foreach ($line in $envContent) {
        if ($line -match "^DB_USER=(.+)$") { $dbUser = $matches[1] }
        if ($line -match "^DB_PASSWORD=(.+)$") { $dbPass = $matches[1] }
        if ($line -match "^DB_NAME=(.+)$") { $dbName = $matches[1] }
    }
}

# Try to check database
$dbExists = $false
try {
    if ($dbPass) {
        & $mysqlExe @('-u', $dbUser, "-p$dbPass", '-e', "USE $dbName;") 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $dbExists = $true
        }
    } else {
        & $mysqlExe @('-u', $dbUser, '-e', "USE $dbName;") 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $dbExists = $true
        }
    }
} catch {
    # mysql command might not be in PATH
}

if ($dbExists) {
    Write-Host "  ✓ Database '$dbName' exists" -ForegroundColor Green
} else {
    Write-Host "  → Database '$dbName' not found. Creating it..." -ForegroundColor Yellow
    if (Test-Path $dbSqlPath) {
        try {
            if ($dbPass) {
                Get-Content $dbSqlPath | & $mysqlExe @('-u', $dbUser, "-p$dbPass") 2>&1 | Out-Null
            } else {
                Get-Content $dbSqlPath | & $mysqlExe @('-u', $dbUser) 2>&1 | Out-Null
            }
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  ✓ Database created successfully!" -ForegroundColor Green
            } else {
                Write-Host "  ⚠ Could not create database automatically" -ForegroundColor Yellow
                Write-Host "  → Please run database.sql manually in phpMyAdmin" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "  ⚠ Could not create database (mysql command not in PATH)" -ForegroundColor Yellow
            Write-Host "  → Please run database.sql manually in phpMyAdmin" -ForegroundColor Yellow
        }
    }
}

# Step 4: Start Backend
Write-Host ""
Write-Host "[4/5] Starting Flask API (port $BackendPort)..." -ForegroundColor Yellow
try {
    $backendArgs = @('app.py')
    $backendProcess = Start-Process -FilePath "$venvPath\Scripts\python.exe" -ArgumentList $backendArgs -WorkingDirectory $backendPath -WindowStyle Normal -PassThru
    Start-Sleep -Seconds 2
    Write-Host "  ✓ Backend started (PID: $($backendProcess.Id))" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Failed to start backend: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Step 5: Start Frontend
Write-Host ""
Write-Host "[5/5] Starting frontend server (port $FrontendPort)..." -ForegroundColor Yellow
try {
    $frontendArgs = @('-m','http.server', "$FrontendPort")
    $frontendProcess = Start-Process -FilePath "python" -ArgumentList $frontendArgs -WorkingDirectory $frontendPath -WindowStyle Normal -PassThru
    Start-Sleep -Seconds 1
    Write-Host "  ✓ Frontend started (PID: $($frontendProcess.Id))" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Failed to start frontend: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Success!
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  ✓ All services started successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Backend API:  http://localhost:$BackendPort" -ForegroundColor Cyan
Write-Host "  Frontend:     http://localhost:$FrontendPort" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Opening browser in 3 seconds..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Open browser
try {
    Start-Process "http://localhost:$FrontendPort"
} catch {
    Write-Host "  → Please open http://localhost:$FrontendPort manually" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "  Keep the two PowerShell windows open while using the app." -ForegroundColor Gray
Write-Host "  Press Enter here to close this launcher window..." -ForegroundColor Yellow
[void][System.Console]::ReadLine()
