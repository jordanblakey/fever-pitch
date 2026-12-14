# Fever Pitch — Agent Guidelines

## Font & Glyph Support (Godot Default Fallback Font)
- This project currently uses Godot 4.8's built-in fallback font (`ThemeDB.fallback_font`) without a custom bundled font.
- **Unsupported glyphs (render as tofu / missing-glyph boxes in HTML5/Web exports):**
  - Unicode arrow symbols: `←` (`U+2190`), `→` (`U+2192`), `↓` (`U+2193`), `↑` (`U+2191`)
- **Rule:** Stick to plain ASCII in all UI labels, HUD text, overlays, and canvas `draw_string()` calls (e.g., use `Left` / `Right` / `Down` / `Up`, `|`, `-`, `x`) unless/until a custom font containing the needed Unicode ranges is bundled in the project.

## Build & Deployment Notes
- Engine: **Godot 4.8-stable** (`gl_compatibility` renderer).
- Local engine binary lives in `Godot_v4.8-stable_win64.exe/` (gitignored).
- CI/CD: `.github/workflows/deploy-itch.yml` exports **Web** and **Windows Desktop** builds on pushes to `main` and pushes to `jordanblakey/fever-pitch` via `butler`.
- Always run a headless check after script/scene changes before committing:
  `Godot_v4.8-stable_win64_console.exe --headless --path . --quit`
