@echo off
setlocal

echo ===================================================
echo   Primal Puzzle Game - Microsoft Edge Web Launcher
echo ===================================================

:: Navigate to the app directory regardless of where this script was launched from
cd /d "%~dp0app"
if not exist "pubspec.yaml" (
    echo [ERROR] Could not locate Primal app directory.
    echo Expected pubspec.yaml in: %~dp0app
    pause
    exit /b 1
)

echo.
echo [*] Launching Primal on Microsoft Edge...
echo.
flutter run -d edge

if %errorlevel% neq 0 (
    echo.
    echo [!] Process exited with code %errorlevel%.
    pause
)
