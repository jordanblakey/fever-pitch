# Fever Pitch — TODO

## Pending
- [ ] **Background music loop** — procedural upbeat loop (speeding up in Fever Pitch) routed to the `Music` audio bus so the Settings toggle is live.
- [ ] **itch.io store polish** — upload cover image (630x500) and 3-5 screenshots on `jordanblakey/fever-pitch`.
- [ ] **Security hygiene** — rotate/regenerate `BUTLER_API_KEY` on itch.io and update the GitHub repo secret (since the earlier key was visible in a screenshot).
- [ ] **Custom splash screen & font** — replace placeholder splash art and optionally bundle a font if non-ASCII glyphs are ever wanted.
- [ ] **Fever Pitch twist mechanic** — consider a max-fever bonus/power-up (e.g., golden/soap-bomb pill or friendly phage helper!).
- [ ] **Full Lab Note parity** — expand `MicroFacts` and `MicroIcon` so every one of the 20 pathogens in `Strains.ROSTER` has its own dedicated note and matching silhouette.
- [ ] **Clean up unused `restart` action** — remove the leftover `restart` input action from `project.godot` when next editing project settings.

## Done
- [x] Bring in CI/CD scaffolding from other projects (`.github/workflows/deploy-itch.yml` + `export_presets.cfg`)
- [x] Set up `BUTLER_API_KEY` secret in GitHub repo
- [x] Create `jordanblakey/fever-pitch` project on itch.io and verify live Web + Windows deploy
- [x] Scaffold playable Godot 4.8 MVP (8x16 bottle, match-4, cascades, Fever Meter)
- [x] Interactive main menu / splash screen with New Game, Continue, Exit Game + `user://save.cfg`
- [x] Pause menu with Resume, Settings (crisp `DPITexture` Music/SFX/Ghost/Shake toggles + tabbed Keyboard/Gamepad Controls), debug-only Debug menu (compact flex rows + gamepad-friendly level picker), and Main Menu
- [x] Full gamepad navigation (`D-Pad`, `Left Stick`, `A`/`B`, `LB`/`RB` tabs) + analog deadzone & DAS/soft-drop tuning
- [x] Procedural menu + gameplay SFX (`MenuSfx` autoload) and staggered top-to-bottom soap-bubble pops
- [x] Chunky rounded pill bottle + two-stage depth-of-field background pill toss + solid hard-drop light trail + snappy capsule rotation + Tetris lock-delay resets
- [x] 20 animated repeating pattern backgrounds
- [x] 20 real human pathogens with 7 silhouette archetypes, randomized Seething/Hyper/Sleepy body-language personalities, CCW orbiting Petri dish with nickname badges, and wooden clipboard Lab Notes
