@echo off
REM Builds the program itself into dist\ProFolio (used by build.bat and build_msix.bat)
REM Installs Python 3.12 automatically (winget) if it is missing.
cd /d "%~dp0"
set MODE=--windowed
if /i "%1"=="debug" set MODE=--console
set TRIED=0
:findpy
set PYCMD=
py -3.12 --version >nul 2>&1 && set "PYCMD=py -3.12"
if defined PYCMD goto :havepy
if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" set PYCMD="%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if defined PYCMD goto :havepy
if exist "%ProgramFiles%\Python312\python.exe" set PYCMD="%ProgramFiles%\Python312\python.exe"
if defined PYCMD goto :havepy
if "%TRIED%"=="1" goto :nopy
set TRIED=1
echo Python 3.12 was not found - installing it with winget (this can take a few minutes)...
winget install --id Python.Python.3.12 -e --silent --accept-package-agreements --accept-source-agreements
goto :findpy
:nopy
echo.
echo Could not install Python automatically.
echo Download Python 3.12 from https://www.python.org/downloads/release/python-3120/
echo (Windows installer 64-bit), install it, then run this file again.
exit /b 1
:havepy
echo Using Python: %PYCMD%
%PYCMD% --version
if exist ".venv\Scripts\activate.bat" rmdir /s /q .venv
%PYCMD% -m venv .venv || exit /b 1
call .venv\Scripts\activate.bat
python -m pip install --upgrade pip
pip install -r requirements.txt || exit /b 1
pyinstaller --noconfirm %MODE% --name ProFolio --icon profolio.ico --add-data "profolio.ico;." --add-data "profolio.png;." --collect-all pymupdf --hidden-import fluent_icons profolio.py || exit /b 1
if not exist "dist\ProFolio\ProFolio.exe" exit /b 1
exit /b 0
