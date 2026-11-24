@echo off
REM ===== ProFolio - build script (run on Windows) =====
REM Needs: Python 3.12 (tick "Add to PATH"). Inno Setup 6 is installed automatically through winget if missing.
REM Usage: build.bat          -> windowed app + Setup.exe
REM        build.bat debug    -> console version (shows errors)
cd /d "%~dp0"
call "%~dp0build_app.bat" %1 || goto :err
set TRIED=0
:findiscc
set ISCC=
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if defined ISCC goto :compile
if "%TRIED%"=="1" goto :noinno
set TRIED=1
echo Inno Setup not found - installing it with winget...
winget install --id JRSoftware.InnoSetup -e --silent --accept-package-agreements --accept-source-agreements
goto :findiscc
:noinno
echo.
echo Inno Setup could not be installed automatically.
echo Install it from https://jrsoftware.org/isdl.php then run build.bat again.
echo Meanwhile the portable app is in dist\ProFolio\ProFolio.exe
pause
exit /b 0
:compile
"%ISCC%" profolio.iss || goto :err
echo.
echo DONE: installer\ProFolio-Setup.exe
explorer installer
pause
exit /b 0
:err
echo Build failed.
pause
exit /b 1
