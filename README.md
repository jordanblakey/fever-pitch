# Fever Pitch

A **Dr. Mario-inspired** falling capsule puzzle game built in **Godot 4.8** (`gl_compatibility`).

**Play online / download:** [jordanblakey.itch.io/fever-pitch](https://jordanblakey.itch.io/fever-pitch)

Match 4 or more capsules and viruses of the same color horizontally or vertically to clear the bottle. Virus clears, chains, and multi-line combos drive up the **Fever Meter**—pushing speed higher and unlocking a **1×1 Antibody Orb** at 100%.

## Features

- **Fever Meter & Antibody Orb** — Virus clears, chains, and multi-line combos heat the meter (`2×` score at `≥50%`, graduated drop speedup). Hit `100%` to earn a single-cell Antibody Orb that clears every cell of the color it touches (target priority: `down → up → left → right`)—or whiffs on empty space.
- **Diegetic Virus Panic** — Viruses simulate your active piece landing at the ghost preview and react only when they would actually be cleared.
- **20 Real Pathogens & Live Petri Dish** — A 20-strain roster (SARS-CoV-2, Influenza A, Adenovirus, Rabies, Rotavirus, Measles, and more) across 7 distinct silhouettes and 3 faceless body-language personalities (*Seething*, *Hyper*, *Sleepy*). An orbiting Petri dish tracks active strains and pops each one with a soap bubble when eradicated.
- **3-Tier Lab Note Clipboard** — Each level pairs a featured pathogen note with a general immunology/epidemiology science blurb and a handwritten gameplay tip. Lifts above the blur overlay on **Pause** and **Stage Clear** for easy reading.
- **Crisp Controls & Spin Kicks** — Tetris-style lock-delay resets, direction-aware overhang tucks and wall/chimney kicks, zero-drift open-air rotation, and vertical neck rotation rules.
- **Microscopy Pause & Stage Clear Polish** — WebGL2-safe Gaussian blur overlay with drifting corner specimens of the round's active strains on Pause; thin-film soap-bubble clusters, varied sharp-edged diagonal gleam streaks, and rare blooming sparkles on Stage Clear.
- **Procedural Audio & Animated Backgrounds** — Synthesized Web-safe PCM SFX via autoload (`MenuSfx`) and 20 shuffled animated geometric background patterns.
- **Debug Tools** — Gated behind `OS.is_debug_build()`, including level jumping, Fever toggles, Win Level, and a **Spin Lab** with slow-fall test cases and clipboard QA notes.

## Controls

### Keyboard

| Key | Action |
| --- | --- |
| `←` / `→` or `A` / `D` | Move capsule |
| `↓` or `S` | Soft drop |
| `Space` | Hard drop |
| `↑` / `X` / `W` | Rotate clockwise |
| `Z` | Rotate counter-clockwise |
| `P` / `Esc` | Pause / Resume |

### Gamepad

| Input | Action |
| --- | --- |
| `D-Pad` / `Left Stick` | Move capsule |
| `D-Pad Down` / `Stick Down` | Soft drop |
| `D-Pad Up` / `Y` | Hard drop |
| `A` / `RB` | Rotate clockwise |
| `B` / `X` / `LB` | Rotate counter-clockwise |
| `Start` | Pause / Resume |

## Running Locally

1. Open [Godot 4.8](https://godotengine.org/download/).
2. Import `project.godot`.
3. Press **Play** (`F5`).

Headless smoke test (from the project root):

```bash
godot --headless --path . "res://scenes/main.tscn" --quit-after 3
```

## Builds & Deployment

Pushes to `main` (ignoring `README.md` and `TODO.md`) trigger [`.github/workflows/deploy-itch.yml`](.github/workflows/deploy-itch.yml), which:

1. Installs and caches **Godot 4.8-stable** and export templates.
2. Runs a headless import and startup check.
3. Exports **Web** (`html5`) and **Windows Desktop** (`windows`) release builds.
4. Pushes both builds to itch.io (`jordanblakey/fever-pitch`) via `butler` when the `BUTLER_API_KEY` repository secret is configured.

## Project Structure

- `project.godot` — Godot 4.8 config, fonts (`Fredoka`, `Caveat`), autoload (`MenuSfx`), and input map
- `export_presets.cfg` — Web and Windows Desktop export presets
- `scenes/splash.tscn` & `scripts/splash.gd` — Title screen with rotating hero capsule and menu
- `scenes/main.tscn` & `scripts/main.gd` — Main game layout, HUD, clipboard reparenting, pause/settings/controls/debug overlays
- `scripts/board.gd` — Core game loop, matching, cascades, Fever Meter, Antibody Orb, spin kicks, panic prediction, and procedural bottle/pill rendering
- `scripts/game_constants.gd` — Grid dimensions, palette, timings, save persistence (`user://save.cfg`), and shared capsule rendering helpers
- `scripts/strains.gd` — 20-pathogen roster, 7 silhouette archetypes, and body-language motion helpers
- `scripts/micro_facts.gd` — 1:1 pathogen Lab Notes, general science blurbs, gameplay tips, and rotating Stage Clear titles
- `scripts/micro_icon.gd` — Animated miniature strain icon for the clipboard
- `scripts/clipboard_panel.gd` — Procedural walnut clipboard and binder-clip styling
- `scripts/petri_dish.gd` — Orbiting glass Petri dish tracking active/cleared strains
- `scripts/next_preview.gd` — Upcoming capsule / Antibody Orb preview widget
- `scripts/pattern_bg.gd` — 20 shuffled animated geometric background patterns
- `scripts/pause_microscopy.gd` — `CanvasGroup`-flattened darkfield microscopy pause drifters and collisions
- `scripts/clear_sparkle.gd` — Stage Clear thin-film bubble clusters, varied sharp diagonal gleams, and blooming cardinal sparkles
- `scripts/menu_sfx.gd` — Autoloaded procedural PCM SFX synthesizer and gamepad input registration
- `shaders/pause_blur.gdshader` — WebGL2-safe 5×5 Gaussian screen blur shader
