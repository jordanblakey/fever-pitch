# SteamPipe Demo Upload Setup

Ready-to-use SteamPipe scaffolding for **Fever Pitch** (`builds/windows/FeverPitch.exe`).

- **Base AppID:** `5949680` (`depot_build_base_win.vdf` / Depot `5949681` `"Fever Pitch Content"`)
- **Demo AppID:** `5949730` (`depot_build_demo_win.vdf` / Depot `5949731` `"Fever Pitch Demo Content"`).

## Before First Demo Upload

1. **Create the Demo AppID & Windows Depot** in Steamworks (under base AppID **`5949680`**).
2. **Replace placeholders** in:
   - `tools/steampipe/app_build_demo.vdf` (`REPLACE_WITH_DEMO_APP_ID`, `REPLACE_WITH_DEMO_WIN_DEPOT_ID`)
   - `tools/steampipe/depot_build_demo_win.vdf` (`REPLACE_WITH_DEMO_WIN_DEPOT_ID`)
3. **Implement `DEMO_MODE`** (P3 TODO) so the exported build caps play to Levels 1–5 and links to the main Store Page.
4. **Configure GitHub Secrets** for `.github/workflows/deploy-steam-demo.yml`:
   - `STEAM_USERNAME` — Steamworks build account username
   - `STEAM_CONFIG_VDF` — base64-encoded `config.vdf` (recommended for Steam Guard), **or** `STEAM_PASSWORD`

## Manual Local Upload

```powershell
# 1. Export Windows release build (with embedded PCK)
.\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe --headless --path . --export-release "Windows Desktop"

# 2. Upload via steamcmd
steamcmd +login <STEAM_USERNAME> +run_app_build "$PWD\tools\steampipe\app_build_demo.vdf" +quit
```
