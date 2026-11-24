@echo off
REM Builds the program first if needed, then packs ProFolio.msix
cd /d "%~dp0"
if not exist "dist\ProFolio\ProFolio.exe" call "%~dp0build_app.bat"
if not exist "dist\ProFolio\ProFolio.exe" goto :err
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_msix.ps1" %*
pause
exit /b 0
:err
echo.
echo The program build failed - see the messages above (send me the last lines).
pause
exit /b 1
