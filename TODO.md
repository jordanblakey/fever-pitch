# Fever Pitch — TODO

## P0 — Critical / Bugs

- [ ] **WebGL freeze on Level 6 (itch.io HTML5 build)** — *Effort: M | Value: High*
  - Ignore the `monetization`, `xr`, `Allow attribute`, and `ERR_BLOCKED_BY_CLIENT` warnings (harmless itch.io iframe / ad-blocker noise).
  - Real crash is Emscripten/WebGL2 VAO allocation failure (`_emscripten_glGenVertexArrays`). Eliminated ~300/sec `StyleBoxFlat.new()` churn across `board.gd`, `petri_dish.gd`, and `clipboard_panel.gd` (Flyweight caching); re-test on itch.io WebGL build to confirm resolved (next suspect: `CanvasGroup` in `pause_microscopy.gd`).
  ```text
  index.js:1 Uncaught RangeError: Invalid array length
      at Object.genObject (index.js:1:80127)
      at _emscripten_glGenVertexArrays (index.js:1:107153)
      at 07a1e1fe:0x19188bf
      at 07a1e1fe:0x9ced38
      at 07a1e1fe:0x14f57b9
      at 07a1e1fe:0x12c6f5
      at 07a1e1fe:0x187b01e
      at 07a1e1fe:0x13aea0
      at 07a1e1fe:0x14c3b81
      at 07a1e1fe:0x42e052
  ```

## P1 — Quick Wins & UX

*(All P1 items completed!)*

## P2 — Polish & Design Decisions

- [ ] **Disable temporary debug menu in release builds** — *Effort: XS | Value: High (Before Final Release)*
  - After WebGL QA is done, set `INCLUDE_DEBUG_MENU_IN_RELEASE = false` in `scripts/game_constants.gd`.
- [ ] **Background music loop** — *Effort: M–L | Value: High*
  - Procedural upbeat loop (speeding up in Fever Pitch) routed to the `Music` audio bus so the Pause → Settings toggle is live.
- [ ] **Cover / key art polish + screenshots** — *Effort: M | Value: High*
  - Iterate on [itch_cover.png](store/itch_cover.png) (`630x500`) and grab 3–5 fresh screenshots for `jordanblakey/fever-pitch`.

## P3 — Strategy / Discussion

*(All current discussion items completed!)*

## Done

- [x] **Steam release brainstorm** — discussed Steam viability & positioning; decided to prioritize making cool, gimmick-free games (no forced roguelite layer) and finish polish first.
- [x] **Pause & title screen microscopy overhaul** — added live `CanvasGroup` mipmapped focal-plane bokeh (`shaders/canvas_group_bokeh.gdshader`), smooth dithered cycling horizon glow (`shaders/horizon_glow.gdshader`), balanced `BLEND_MODE_ADD` halos, Stokes–Einstein Langevin Brownian motion, smooth fluid collisions, higher-segment virus curves (`scripts/strains.gd`), and a 3× multiplying Pause colony (`scripts/pause_microscopy.gd`).
- [x] **Capsule-shaped buttons** — created global `assets/ui_theme.tres` (`corner_radius = 999`, `corner_detail = 16`) wired in `project.godot` and updated toggle rows in `scripts/main.gd`.
- [x] **Symmetric rotation pivot & bottle-neck kick fix** — mirrored CCW (top-right) / CW (top-left) 2×2 pivot via `rot_pivot_right`, fixed open-air `last_wall_kick_x` override, and added upward kick into the bottle neck (`row = -1`) from `cap_row == 0` (`scripts/board.gd`).
- [x] **Horizontal lock-delay reset ("spin stall")** — decided to keep Guideline Tetris-style move-reset lock delay (`MAX_LOCK_RESETS = 15` in `scripts/board.gd`).
- [x] **Icon & title screen aura polish** — removed outer border on `assets/icon.png` / `assets/icon.ico`, expanded dark background to a 2px margin, and enlarged the concentric glow circles behind the capsule on both the icon and splash screen (`scripts/splash.gd`, `scenes/splash.tscn`).
- [x] **App icon for Windows executable** — generated crisp capsule `assets/icon.png` (256×256) and multi-size `assets/icon.ico` (16–256px) and wired into `project.godot` + `export_presets.cfg`.
- [x] **Threat detection for combo/chain clears** — `_update_predicted_panic()` now simulates full cascade steps (match → clear → detach surviving halves → settle gravity) so chain-cleared viruses also panic.
- [x] **Put `Continue` at the top of the main menu** — reordered `ContinueButton` above `NewGameButton` in `scenes/splash.tscn` and default-focused `Continue` when a save exists.
- [x] **Flyweight `StyleBoxFlat` caching** — eliminated ~300/sec per-frame `StyleBoxFlat.new()` allocations across `board.gd`, `petri_dish.gd`, and `clipboard_panel.gd`.
- [x] **Gamepad horizontal rapid-input burst** — added Schmitt-trigger hysteresis for `JOY_AXIS_LEFT_X` (`0.62` press / `0.38` release) and `not event.is_echo()` guard in `scripts/board.gd` so deadzone chatter can't bypass DAS/ARR.
- [x] Update README and itch listings.
- [x] **Full Lab Note parity** — expand `MicroFacts` and `MicroIcon` so every one of the 20 pathogens in `Strains.ROSTER` has its own dedicated note and matching silhouette.
- [x] Bring in CI/CD scaffolding from other projects (`.github/workflows/deploy-itch.yml` + `export_presets.cfg`)
- [x] Set up `BUTLER_API_KEY` secret in GitHub repo
- [x] Create `jordanblakey/fever-pitch` project on itch.io and verify live Web + Windows deploy
- [x] Scaffold playable Godot 4.8 MVP (8x16 bottle, match-4, cascades, Fever Meter)
- [x] Interactive main menu / splash screen with seamless spinning capsule, uniform specular ribbon, `FadeOverlay`, New Game, Continue, Exit Game + `user://save.cfg`
- [x] Bundle **Fredoka** (UI) and **Caveat** (handwritten clipboard tips) OFL fonts
- [x] Pause menu with Resume, Settings (`DPITexture` Music/SFX/Ghost/Shake toggles + tabbed Keyboard/Gamepad Controls), debug-only Debug menu (with **Win Current Level** + **Spin Lab** QA suite & clipboard instructions), and Main Menu
- [x] Frosted 5x5 Gaussian blur pause screen with randomized round-themed darkfield microscopy drifting behind it (zero overlap via `CanvasGroup`)
- [x] Full gamepad navigation (`D-Pad`, `Left Stick`, `A`/`B`, `LB`/`RB` tabs) + analog deadzone, DAS, and soft-drop tuning
- [x] Direction-aware rotation wall-kicks, downward overhang tuck, symmetric chimney pivot, wall-return kick, and vertical neck rotation rule
- [x] Procedural menu + gameplay SFX (`MenuSfx` autoload) and staggered top-to-bottom soap-bubble pops with rising pitch
- [x] Chunky rounded pill bottle + two-stage depth-of-field background pill toss + solid-polygon hard-drop light trail + snappy capsule rotation + Tetris lock-delay resets
- [x] **Fever Pitch twist mechanic**: graduated fever speedup, `2x Score` at 50%+, `1x1` Antibody Orb at 100% (deterministic `down -> up -> left -> right` clear, can whiff, no refill on Antibody clear, virus/chain/multi-line gain only)
- [x] Diegetic virus panic prediction (only viruses that would actually clear at the ghost landing spot freak out!)
- [x] 20 animated repeating pattern backgrounds
- [x] 20 real human pathogens with 7 silhouette archetypes, randomized Seething/Hyper/Sleepy body-language personalities, CCW orbiting Petri dish with nickname badges, loud eradication pop, and wooden clipboard Lab Notes with tips
- [x] Generate `630x500` itch.io cover image (`store/itch_cover.png` with `.gdignore`)
