@echo off
setlocal EnableDelayedExpansion

REM Fever Pitch - One-click local export + SteamOS Devkit push + launch on PC & Steam Deck
set "REPO_ROOT=%~dp0.."
cd /d "%REPO_ROOT%"

set "DECK_IP=192.168.0.17"
set "DECK_USER=deck"
set "GAME_ID=fever_pitch_devkit"
set "APP_ID=5949680"
set "DECK_RUNGAMEID=16180816278670278656"

set "GODOT=%REPO_ROOT%\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
set "BUILD_DIR=%REPO_ROOT%\builds\windows"
set "WIN_SSH=%SystemRoot%\System32\OpenSSH\ssh.exe"
set "DEVKIT_BIN=C:\Program Files (x86)\Steam\steamapps\common\SteamOSDevkitClient\windows-client\cygroot\bin"
set "DEVKIT_RSYNC=%DEVKIT_BIN%\rsync.exe"
set "DEVKIT_KEY=%LOCALAPPDATA%\steamos-devkit\steamos-devkit\devkit_rsa"
set "DEVKIT_KEY_POSIX=/cygdrive/c%DEVKIT_KEY:~2%"
set "DEVKIT_KEY_POSIX=%DEVKIT_KEY_POSIX:\=/%"

if not exist "%GODOT%" (
    echo [ERROR] Godot console binary not found: %GODOT%
    exit /b 1
)
if not exist "%DEVKIT_KEY%" (
    echo [ERROR] Devkit SSH key not found: %DEVKIT_KEY%
    exit /b 1
)

echo [1/5] Closing any running local FeverPitch.exe...
taskkill /IM FeverPitch.exe /F >nul 2>&1

echo [2/5] Exporting Windows Desktop build...
if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if not exist "%REPO_ROOT%\builds\.gdignore" type nul > "%REPO_ROOT%\builds\.gdignore"
"%GODOT%" --headless --path "%REPO_ROOT%" --export-release "Windows Desktop"
if errorlevel 1 (
    echo [ERROR] Godot export failed!
    exit /b 1
)

REM Keep steam_appid.txt right next to FeverPitch.exe so local & Deck both connect to Steam
<nul set /p="%APP_ID%" > "%BUILD_DIR%\steam_appid.txt"

echo [3/5] Stopping any running %GAME_ID% on Steam Deck (%DECK_IP%)...
"%WIN_SSH%" -i "%DEVKIT_KEY%" -o BatchMode=yes -o ConnectTimeout=5 %DECK_USER%@%DECK_IP% "pkill -f FeverPitch.exe || true" >nul 2>&1

echo [4/5] Syncing build to Steam Deck via rsync...
setlocal
set "PATH=%DEVKIT_BIN%;%PATH%"
"%DEVKIT_RSYNC%" -av -z --chmod=Du=rwx,Dgo=rx,Fu=rwx,Fog=rx -e "ssh -i %DEVKIT_KEY_POSIX% -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null" "builds/windows/" "%DECK_USER%@%DECK_IP%:/home/%DECK_USER%/devkit-game/%GAME_ID%/"
set "RSYNC_ERR=%ERRORLEVEL%"
endlocal & set "RSYNC_ERR=%RSYNC_ERR%"
if not "%RSYNC_ERR%"=="0" (
    echo [ERROR] rsync upload to Steam Deck failed!
    exit /b 1
)

echo [5/5] Launching on Steam Deck and PC...
"%WIN_SSH%" -i "%DEVKIT_KEY%" -o BatchMode=yes -o ConnectTimeout=5 %DECK_USER%@%DECK_IP% "echo steam://rungameid/%DECK_RUNGAMEID% > ~/.steam/steam.pipe"
if errorlevel 1 (
    echo [WARN] Failed to trigger launch on Steam Deck.
)
start "" "%BUILD_DIR%\FeverPitch.exe"

echo Done! Both PC and Steam Deck are launching.
endlocal
