# Fever Pitch

![Fever Pitch Key Art](marketing/key_art_full.jpeg)

A **Dr. Mario-inspired** falling capsule puzzle game built in **Godot 4.8** (`gl_compatibility`).

**Play online / download:** [jordanblakey.itch.io/fever-pitch](https://jordanblakey.itch.io/fever-pitch)

Match 4 or more capsules and viruses of the same color horizontally or vertically to clear the bottle. Virus clears, chains, and multi-line combos drive up the **Fever Meter**—layering in faster rhythmic music stems, pushing drop speed higher, and unlocking a **1×1 Antibody Orb** at 100%.

## How to Play

![Fever Pitch Instruction Manual — Pages 4 & 5](marketing/manual_spread_gameplay.jpg)

*(Interactive HTML/SVG manual mockup: [`marketing/manual_page_01_gameplay.html`](marketing/manual_page_01_gameplay.html).)*

## Game Modes

- **Standard** — Classic 4-in-a-row clears across 20 escalating levels.
- **Cluster Purge** — Any 4+ orthogonally connected cluster clears, with denser bottles.
- **Rising Culture** — Fresh pathogen rows rise from the bottom every 10 drops.
- **Tri-Capsules** — 3-cell L-shaped capsules with 2-color arms.
- **Antibody Overdose** — 6 active pathogen strains, denser bottles, and 2× faster Antibody Orb charges.
- **Strain Swap** — Rotating a capsule cycles its colors through active strains.
- **Antibody Resistance** — Final mastery mode where strains carry `ARMOR` (2-hit shield), `DIVIDE` (periodic mitosis), and `IMMUNE` (Antibody-proof) modifiers shown on both the bottle and Petri dish.

## Features

- **Per-Mode Progress & Best Scores** — Unlockable mode progression, `NEW` / `CLEARED` status badges, `Continue` card, and per-mode high-score tracking (`user://save.cfg`).
- **vs CPU (Best of 5)** — Split-screen dual-bottle battles across escalating rounds (`Levels 5 / 8 / 11 / 14 / 17`) in any unlocked mode against `Chill`, `Normal`, or `Hyper` AI, with garbage-drop freefall attacks and Fever meter parity.

- **Fever Meter & Antibody Orb** — Virus clears, chains, and multi-line combos heat the meter (`2×` score at `≥50%`, graduated drop speedup, level-scaled Fever gain). Hit `100%` to earn a single-cell Antibody Orb that clears every cell of the color it touches (target priority: `down → up → left → right`)—or whiffs on empty space.
- **Eliminated-Color Purge** — Once all viruses of a color are eradicated, leftover pills of that color are cleared from the bottle and new capsules stop spawning that color so you never get stuck in an unsolvable board.
- **Diegetic Virus Panic** — Viruses simulate your active piece landing at the ghost preview and react only when they would actually be cleared.
- **20 Real Pathogens & Live Cryo-EM Animation** — A 20-strain roster (SARS-CoV-2, Influenza A, Adenovirus, Rabies, Rotavirus, Measles, and more) across 7 flat-lit cryo-EM silhouettes with rounded capsule segments, living appendage/internal animations, and 3 faceless body-language personalities (*Seething*, *Hyper*, *Sleepy*). Baked per level into a 2×-supersampled Lanczos 48-frame flipbook pool for locked **60 FPS** on Desktop and WebGL2.
- **Live Petri Dish** — An orbiting glass Petri dish tracks active strains and pops each one with a soap bubble when eradicated.
- **3-Tier Lab Note Clipboard** — Each level pairs a featured pathogen note with a strain-matched **FIELD NOTE** section and a subtly tilted (`-2.5°`) handwritten gameplay tip. Lifts above the blur overlay on **Pause** and **Stage Clear** for easy reading.
- **Crisp Controls & Spin Kicks** — Pre-charged spawn DAS, responsive ARR and soft drop with tactile actuation pop SFX, Tetris-style lock-delay resets, symmetric 2×2 rotation pivot, direction-aware overhang tucks and wall/chimney kicks, and upward rotation kicks on any stack/surface and into the bottle neck.
- **Darkfield Microscopy Title, Pause & Overflow** — Live parallax microscopy title screen with bokeh and additive glow halos; Pause and Game Over feature a smooth 9-tap separable Gaussian frosted blur with focus breathing behind razor-sharp drifting specimens of the round's active strains (plus rapid overflow bottle fill and swarm of remaining strains on Game Over). Stage Clear adds thin-film soap-bubble clusters, diagonal gleams, and blooming sparkles.
- **20 Pre-Rendered 5-Stem Tracks & Audio** — 20 distinct `94 BPM` tracks (`assets/music/*.ogg`) with locked-pitch rhythmic Fever layering (`0%` → `100%`), ambient title ember loop, Stage Clear fanfare & *"So Clean"* interstitial, *"Oh no!"* overflow jingle & evolving 42s overflow theme, `Tracklist` submenu, and persistent music pause/resume.
- **Debug Tools** — Includes level jumping, 5-step Fever toggles (`0% / 25% / 50% / 75% / 100%`), Win Level, Game Over trigger, FPS counter with sparkline (`DebugFps`), and a **Spin Lab** with slow-fall test cases (gated by `GameConstants.is_debug_menu_enabled()`; currently enabled in release builds for QA).

## Controls

### Keyboard

| Key | Action |
| --- | --- |
| `Left` / `Right` or `A` / `D` | Move capsule |
| `Down` or `S` | Soft drop |
| `Space` | Hard drop |
| `Up` / `X` / `W` | Rotate clockwise |
| `Z` | Rotate counter-clockwise |
| `P` / `Esc` | Pause / Resume (or Back in submenus) |

### Gamepad

| Input | Action |
| --- | --- |
| `D-Pad` / `Left Stick` | Move capsule |
| `D-Pad Down` / `Stick Down` | Soft drop |
| `D-Pad Up` / `Y` | Hard drop |
| `A` / `RB` | Rotate clockwise |
| `B` / `X` / `LB` | Rotate counter-clockwise (`B` closes menus) |
| `Start` | Pause / Resume |

## Running Locally

1. Open [Godot 4.8](https://godotengine.org/download/).
2. Import `project.godot`.
3. Press **Play** (`F5`).

Headless smoke test (from the project root):

```bash
godot --headless --path . "res://scenes/splash.tscn" --quit-after 3
godot --headless --path . "res://scenes/main.tscn" --quit-after 3
```

## Builds & Deployment

Pushes to `main` (ignoring `README.md` and `TODO.md`) trigger [`.github/workflows/deploy-itch.yml`](.github/workflows/deploy-itch.yml), which:

1. Installs and caches **Godot 4.8-stable** and export templates.
2. Runs a headless import and startup check.
3. Exports **Web** (`html5`) and **Windows Desktop** (`windows`) release builds.
4. Pushes both builds to itch.io (`jordanblakey/fever-pitch`) via `butler` when the `BUTLER_API_KEY` repository secret is configured.

## Project Structure

- `project.godot` — Godot 4.8 config, global capsule UI theme, fonts (`Fredoka`, `Caveat`), autoloads (`MenuSfx`, `MusicManager`, `DebugFps`), and input map
- `export_presets.cfg` — Web and Windows Desktop export presets
- `assets/ui_theme.tres` — Global rounded capsule button/UI theme
- `scenes/splash.tscn` & `scripts/splash.gd` — Title screen with rotating hero capsule and menu
- `scripts/splash_viruses.gd` — Live parallax darkfield microscopy specimens on the title screen
- `scenes/main.tscn` & `scripts/main.gd` — Main game layout, HUD, clipboard reparenting, separable frosted blur + focus breathing, pause/settings/tracklist/controls/debug overlays
- `scenes/vs_cpu.tscn` & `scripts/vs_cpu.gd` — Split-screen Best-of-5 vs CPU match scene, dual HUDs, pause/debug overlays, and directional round/match results
- `scripts/cpu_player.gd` — Heuristic CPU opponent AI (`Chill`, `Normal`, `Hyper` with 2-ply lookahead, Cluster Purge flood-fill, and Strain Swap color-cycle search)
- `tools/sim_cpu.tscn`, `tools/sim_cpu.gd`, & `tools/cpu_benchmark.md` — Parallel headless CPU simulation runner and BO5/multi-mode baseline benchmarks
- `scenes/victory.tscn` & `scripts/victory.gd` — Level 20 Lab Cleared celebration, run summary card, and mode unlock notice
- `scripts/board.gd` — Core game loop, matching, cascades, eliminated-color purge, Fever Meter, Antibody Orb, pre-charged DAS/ARR, spin kicks, panic prediction, overflow fill, and per-level 48-frame virus flipbook baker
- `scripts/game_constants.gd` — Grid dimensions, palette, timings, level curves, save persistence (`user://save.cfg`), and shared capsule rendering helpers
- `scripts/strains.gd` — 20-pathogen roster, 7 flat-lit cryo-EM silhouettes with seamless appendage/internal animations, rounded capsule segment helpers, and body-language motion
- `scripts/micro_facts.gd` — 20 pathogen Lab Notes, strain-matched Field Notes, gameplay tips, and rotating Stage Clear titles
- `scripts/micro_icon.gd` — Animated miniature strain icon for the clipboard
- `scripts/clipboard_panel.gd` — Procedural walnut clipboard and binder-clip styling
- `scripts/petri_dish.gd` — Orbiting glass Petri dish tracking active/cleared strains
- `scripts/next_preview.gd` — Upcoming capsule / Antibody Orb preview widget
- `scripts/pattern_bg.gd` — 20 shuffled animated geometric background patterns (with continuous per-row sine waves and high-segment curves)
- `scripts/pause_microscopy.gd` — Sharp foreground darkfield microscopy drifters, Brownian motion, fluid collisions, and additive glow halos on Pause and Game Over
- `scripts/clear_sparkle.gd` — Stage Clear thin-film bubble clusters, varied sharp diagonal gleams, and blooming cardinal sparkles
- `scripts/music_manager.gd` — Autoloaded time-sliced procedural PCM music engine (5 `94 BPM` 5-stem tracks, title ambient loop, clear/overflow interstitials)
- `scripts/menu_sfx.gd` — Autoloaded procedural PCM SFX synthesizer, fanfare/overflow jingles, and gamepad input registration
- `scripts/debug_fps.gd` — Autoloaded debug-only capsule FPS counter with sparkline
- `shaders/pause_blur.gdshader` — 9-tap separable Gaussian frosted blur shader with breathing focus radius
- `shaders/canvas_group_bokeh.gdshader` — Radial bokeh shader used on the title screen microscopy specimens
- `shaders/horizon_glow.gdshader` — Atmospheric horizon glow shader for the title screen
