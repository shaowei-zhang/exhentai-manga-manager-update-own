@echo off
setlocal
cd /d "%~dp0"

if not exist "node_modules\electron\dist\electron.exe" (
  echo [ERROR] Electron runtime not found. Please run: npm.cmd install
  pause
  exit /b 1
)

echo Checking dev server on port 5374...
powershell -NoProfile -Command "try { (Invoke-WebRequest -Uri 'http://localhost:5374/' -UseBasicParsing -TimeoutSec 1) | Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
  echo Starting Vite dev server...
  start "Vite Dev Server" /min cmd /c "node node_modules\vite\bin\vite.js"
)

echo Waiting for dev server...
powershell -NoProfile -Command "$ok=$false; for($i=0;$i -lt 60;$i++){ try { (Invoke-WebRequest -Uri 'http://localhost:5374/' -UseBasicParsing -TimeoutSec 1) | Out-Null; $ok=$true; break } catch { Start-Sleep -Milliseconds 500 } }; if (-not $ok) { exit 1 }"
if errorlevel 1 (
  echo [ERROR] Dev server failed to start. Please make sure Node.js is installed.
  pause
  exit /b 1
)

echo Starting exhentai-manga-manager...
start "" "node_modules\electron\dist\electron.exe" .
exit /b 0
