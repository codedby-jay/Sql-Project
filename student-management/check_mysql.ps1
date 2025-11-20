Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MySQL Connection Checker" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if MySQL port is open
Write-Host "Checking MySQL port 3306..." -ForegroundColor Yellow
$portCheck = Test-NetConnection -ComputerName localhost -Port 3306 -WarningAction SilentlyContinue

if ($portCheck.TcpTestSucceeded) {
    Write-Host "✓ MySQL port 3306 is OPEN" -ForegroundColor Green
} else {
    Write-Host "✗ MySQL port 3306 is CLOSED" -ForegroundColor Red
    Write-Host "  → Start MySQL from XAMPP Control Panel" -ForegroundColor Yellow
    exit 1
}

# Try to connect and check database
Write-Host ""
Write-Host "Checking database connection..." -ForegroundColor Yellow

$envFile = Join-Path $PSScriptRoot "backend\.env"
if (Test-Path $envFile) {
    $envContent = Get-Content $envFile
    $dbUser = ($envContent | Where-Object { $_ -match "^DB_USER=" }) -replace "DB_USER=", ""
    $dbPass = ($envContent | Where-Object { $_ -match "^DB_PASSWORD=" }) -replace "DB_PASSWORD=", ""
    $dbName = ($envContent | Where-Object { $_ -match "^DB_NAME=" }) -replace "DB_NAME=", ""
    
    if ([string]::IsNullOrWhiteSpace($dbUser)) { $dbUser = "root" }
    if ([string]::IsNullOrWhiteSpace($dbName)) { $dbName = "student_db" }
    
    Write-Host "  User: $dbUser" -ForegroundColor Gray
    Write-Host "  Database: $dbName" -ForegroundColor Gray
    
    # Try to check if database exists
    try {
        $result = & mysql -u $dbUser -p"$dbPass" -e "USE $dbName; SHOW TABLES;" 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Database '$dbName' exists" -ForegroundColor Green
            $tables = & mysql -u $dbUser -p"$dbPass" -e "USE $dbName; SHOW TABLES;" 2>&1 | Select-Object -Skip 1
            if ($tables -match "students") {
                Write-Host "✓ Table 'students' exists" -ForegroundColor Green
                $count = & mysql -u $dbUser -p"$dbPass" -e "USE $dbName; SELECT COUNT(*) FROM students;" 2>&1 | Select-Object -Last 1
                Write-Host "  → Found $count student records" -ForegroundColor Gray
            } else {
                Write-Host "✗ Table 'students' NOT found" -ForegroundColor Red
                Write-Host "  → Run database.sql to create it" -ForegroundColor Yellow
            }
        } else {
            Write-Host "✗ Cannot connect to database '$dbName'" -ForegroundColor Red
            Write-Host "  → Run database.sql to create it" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "⚠ Could not verify database (mysql command not in PATH)" -ForegroundColor Yellow
        Write-Host "  → Check manually using phpMyAdmin" -ForegroundColor Yellow
    }
} else {
    Write-Host "⚠ .env file not found" -ForegroundColor Yellow
    Write-Host "  → Using default: root / student_db" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "If all checks pass, you can run run_project.bat" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
