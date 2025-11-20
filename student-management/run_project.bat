@echo off
chcp 65001 >nul 2>&1
setlocal EnableDelayedExpansion

set "ROOT=%~dp0"
set "SCRIPT=%ROOT%run_project.ps1"

echo ==============================================
echo   Student Management System - One Click Run

echo ==============================================
echo.

if not exist "%SCRIPT%" (
    echo ERROR: Could not find run_project.ps1
    echo Make sure you're running this from the student-management folder.
    pause
    exit /b 1
)

echo Starting launcher...
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"

if errorlevel 1 (
    echo.
    echo ERROR: Launcher failed. Check messages above.
    pause
    exit /b 1
)
