@echo off
REM Right-click -> Run as administrator. Trusts the local test certificate, then installs ProFolio like a Store app.
cd /d "%~dp0"
net session >nul 2>&1
if errorlevel 1 (
  echo Please right-click this file and choose "Run as administrator".
  pause
  exit /b 1
)
if not exist ProFolio.msix (
  echo ProFolio.msix not found - run build_msix.bat first.
  pause
  exit /b 1
)
certutil -addstore TrustedPeople ProFolio-dev.cer
powershell -NoProfile -Command "Add-AppxPackage -Path '%~dp0ProFolio.msix'"
echo.
echo Installed. Press the Windows key and type ProFolio.
pause
