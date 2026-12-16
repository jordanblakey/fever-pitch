# Fever Pitch — TODO

## Triage
Given what you now know about the  game and its visual style and gameplay and theme, create 10 better cover art comps for itch.io. store in a top level marketing folder.
See if there's a way to headlessly create screenshots of the game in different states, highlighting different mechanics and visual features. Create 20 screenshots, store in a top level marketing folder
Toggle switches are pixelated - need to make them scale properly.

## P0 — Critical / Bugs

*(All P0 items completed!)*

## P1 — Quick Wins & UX

- [ ] **Low FPS on Level 15 when Fever is maxed** — *Effort: S–M | Value: High*
  - Prime suspects:
    1. `_update_predicted_panic()` runs a full multi-step cascade simulation **every frame** inside `board.gd:_draw()` (line 1255) instead of caching on `(cap_col, cap_row, cap_rot, grid_rev)`.
    2. All ~46 viruses switch to panicked `emote == 1` when `fever >= 75.0` (extra motion/flare) while drawing higher-segment curves in `scripts/strains.gd` (48-seg Flu ovoid, 32-seg Corona arc, 36-seg Star ring) every frame.
    3. Profile on WebGL2 + Desktop with Debug menu (`Level 15` + `Max Fever`).

## P2 — Polish & Design Decisions

- [ ] **Disable temporary debug menu in release builds** — *Effort: XS | Value: High (Before Final Release)*
  - After WebGL QA is done, set `INCLUDE_DEBUG_MENU_IN_RELEASE = false` in `scripts/game_constants.gd`.
- [ ] **Background music composition polish** — *Effort: M–L | Value: High*
  - Placeholder system is live (`scripts/music_manager.gd`): 5-stem locked-pitch Fever layering (`0% / 25% / 50% / 75% / 100%`), Tracklist submenu, ambient title soundscape, and *"So Clean"* clear interstitial.
  - Direction for real melodies: favorites are **Night Shift (2)**, **Petri Party (4)**, and **Fever Dream (5)**. Lean cooler/moodier rather than overly sweet; break away from repetitive arpeggios and walking-upward chord progressions.
- [ ] **Cover / key art polish + screenshots** — *Effort: M | Value: High*
  - Iterate on [itch_cover.png](store/itch_cover.png) (`630x500`) and grab 3–5 fresh screenshots for `jordanblakey/fever-pitch`.
- [ ] **Eliminated color stops spawning in new pills** — *Effort: S | Value: Medium (Design Decision / Playtest)*
  - When all viruses of a color are eradicated, stop spawning that color in new capsules (check `eradicated_colors` in `board.gd`). Evaluate pros/cons and playtest late-game balance.
- [ ] **Strain-relevant general notes + section header on clipboard** — *Effort: S | Value: Medium*
  - Make `MicroFacts.get_science_for_level()` align with the level's featured strain where possible, and add a small subheader to contrast with `LAB NOTE` (e.g., `FIELD NOTE`, `CASE NOTE`, `CHART NOTE`, `BIO BRIEF`).

## P3 — Strategy / Discussion

*(All current discussion items completed!)*

## Done

- [x] **WebGL freeze on Level 6 (itch.io HTML5 build)** — resolved by Flyweight `StyleBoxFlat` caching (eliminating ~300/sec allocations) and confirmed fixed in itch.io WebGL QA; also optimized `CanvasGroup` bokeh (9-tap, no mipmaps) for WebGL2 performance.
- [x] **Immediate held move/drop on capsule fall start** — `_sync_held_input_on_fall_start()` in `scripts/board.gd` responds immediately to held left/right/soft-drop when entering `FALLING`.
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
