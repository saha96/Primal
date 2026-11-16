@echo off
setlocal

echo ===================================================
echo   Primal Puzzle Game - Windows Desktop Launcher
echo ===================================================

cd /d "%~dp0app"
if not exist "pubspec.yaml" (
    echo [ERROR] Could not locate Primal app directory.
    echo Expected pubspec.yaml in: %~dp0app
    pause
    exit /b 1
)

net session >nul 2>&1
if %errorlevel% equ 0 (
    goto :RUN_FLUTTER
)

reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" /v AllowDevelopmentWithoutDevLicense 2>nul | find "0x1" >nul
if %errorlevel% neq 0 (
    echo.
    echo ===================================================================
    echo  [!] WINDOWS DEVELOPER MODE REQUIRED
    echo ===================================================================
    echo.
    echo  Flutter requires Developer Mode on Windows to link native audio plugins.
    echo.
    echo  To enable it in 5 seconds:
    echo    1. Windows Settings is opening now...
    echo    2. Switch the "Developer Mode" toggle to ON.
    echo    3. Run run_windows.bat again!
    echo.
    echo  Alternative 1: Right-click run_windows.bat and select "Run as administrator".
    echo  Alternative 2: Run run_web.bat to test in Microsoft Edge browser.
    echo.
    start ms-settings:developers
    pause
    exit /b 1
)

:RUN_FLUTTER
echo.
echo [*] Launching Primal on Windows Desktop...
echo.
flutter run -d windows

if %errorlevel% neq 0 (
    echo.
    echo [!] Process exited with code %errorlevel%.
    pause
)
