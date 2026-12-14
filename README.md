# Fever Pitch

A **Dr. Mario-inspired** falling capsule puzzle game built in **Godot 4.8**.

Match 4 or more capsules and viruses of the same color horizontally or vertically to clear the bottle. Chains and virus clears build your **Fever Meter**—push it into Fever Pitch to turn up the heat and speed up the drop!

## Controls

| Key | Action |
| --- | --- |
| `←` / `→` or `A` / `D` | Move capsule |
| `↓` or `S` | Soft drop |
| `Space` | Hard drop |
| `↑` / `X` / `W` | Rotate clockwise |
| `Z` | Rotate counter-clockwise |
| `P` / `Esc` | Pause |
| `R` | Restart level |

## Running Locally

1. Open [Godot 4.8](https://godotengine.org/download/).
2. Import `project.godot`.
3. Press **Play** (`F5`).

## Builds & Deployment

Pushes to `main` trigger [`.github/workflows/deploy-itch.yml`](.github/workflows/deploy-itch.yml), which:
1. Installs and caches **Godot 4.8-stable** and export templates.
2. Runs a headless import and startup check.
3. Exports **Web** (`html5`) and **Windows Desktop** (`windows`) release builds.
4. Pushes both builds to itch.io (`jordanblakey/fever-pitch`) via `butler` when the `BUTLER_API_KEY` repository secret is configured.

## Project Structure

- `project.godot` — Godot 4.8 project configuration and input map
- `scenes/main.tscn` — Main game scene, HUD, and overlays
- `scripts/game_constants.gd` — Grid dimensions, palette, timings, and scaling
- `scripts/board.gd` — Core game loop, matching, cascades, Fever Meter, and procedural rendering
- `scripts/next_preview.gd` — Upcoming capsule preview widget
- `scripts/main.gd` — HUD and overlay wiring
- `export_presets.cfg` — Web and Windows Desktop export presets
