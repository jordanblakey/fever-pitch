# Fever Pitch — TODO

## Pending
- [ ] **Background music loop** — procedural upbeat loop (speeding up in Fever Pitch) routed to the `Music` audio bus so the Settings toggle is live.
- [ ] **itch.io store polish** — upload [itch_cover.png](store/itch_cover.png) (630x500) and 3-5 screenshots on `jordanblakey/fever-pitch`.
- [ ] **Security hygiene** — rotate/regenerate `BUTLER_API_KEY` on itch.io and update the GitHub repo secret (since the earlier key was visible in a screenshot).
- [ ] **Full Lab Note parity** — expand `MicroFacts` and `MicroIcon` so every one of the 20 pathogens in `Strains.ROSTER` has its own dedicated note and matching silhouette.
- [ ] **Clean up unused `restart` action** — dead `restart={...}` entry left in `project.godot` after we removed the manual `R` shortcut ("maneuver of shame"); harmless, easy to delete anytime.

## Done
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
