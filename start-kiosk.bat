@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

set "PORT=8080"
set "URL=http://127.0.0.1:%PORT%/index.html"

if not exist "kiosk-server.ps1" (
  echo [ERROR] kiosk-server.ps1 not found next to start-kiosk.bat
  pause
  exit /b 1
)

if not exist "index.html" (
  echo [ERROR] index.html not found. Run from project root.
  pause
  exit /b 1
)

start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0kiosk-server.ps1" -Port %PORT% -Root "%~dp0"

timeout /t 2 /nobreak >nul

set "BROWSER="
set "IS_EDGE=0"

if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
  set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
  set "IS_EDGE=1"
)
if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" (
  set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
  set "IS_EDGE=1"
)
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" (
  set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
  set "IS_EDGE=0"
)
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" (
  set "BROWSER=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
  set "IS_EDGE=0"
)

if not defined BROWSER (
  echo [ERROR] Edge or Chrome not found.
  echo Open manually: %URL%
  pause
  exit /b 1
)

if "%IS_EDGE%"=="1" (
  start "" "%BROWSER%" --kiosk --edge-kiosk-type=fullscreen --disable-pinch --overscroll-history-navigation=0 --no-first-run --no-default-browser-check --user-data-dir="%LOCALAPPDATA%\KamchatGTU-Kiosk" "%URL%"
) else (
  start "" "%BROWSER%" --kiosk --disable-pinch --overscroll-history-navigation=0 --no-first-run --no-default-browser-check --user-data-dir="%LOCALAPPDATA%\KamchatGTU-Kiosk" "%URL%"
)

exit /b 0