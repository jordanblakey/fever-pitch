# Fever Pitch — TODO

## Triage

*(All triage items slotted into P0–P3 below!)*

---

## P0 — Critical

*(No P0 items)*

## P1 — High

*(No P1 items)*

## P2 — Medium

- [ ] **Share hook clips on puzzle/indie Reddit & email small puzzle YouTubers**
  - `todo: [type:chore | joy:1 | impact:P2 | energy:S | time:2h]`
  - Post the 10–15s mechanic clips with 1-click Steam Demo + itch WebGL links (`r/indiegames`, `r/godot`, `r/DestroyMyGame`, puzzle/arcade subs) and email a 3-sentence pitch + 10s GIF to `1k–50k` sub puzzle/roguelike creators.
- [ ] **Post Steam Regular Update: Announce Free Demo Release** — *(after Coming Soon review approves OGG)*
  - `todo: [type:chore | joy:3 | impact:P2 | energy:XS | time:15m]`
  - Once Valve approves `5949680` and provisions the Official Game Group, post the Free Demo announcement on `5949680` (and cross-post to Demo AppID `5949730` if appropriate) using `marketing/steam_exports/event_cover_demo_800x450.png` (`marketing/event_cover_demo_full.jpg` full-res).
- [ ] **Post Steam Regular Update: Announce 7 Per-Mode Leaderboards** — *(after Coming Soon review approves OGG)*
  - `todo: [type:chore | joy:3 | impact:P2 | energy:XS | time:15m]`
  - Post **Steamworks & Per-Mode Leaderboards Are Live!** on `5949680` using `marketing/steam_exports/event_cover_leaderboards_800x450.png` (`marketing/event_cover_leaderboards_full.jpg` full-res).

## P3 — Low

- [ ] **Disable temporary debug menu in release builds** — (Before Final Release)
  - `todo: [type:chore | joy:1 | impact:P3 | energy:XS | time:30m]`
  - After WebGL QA is done, set `INCLUDE_DEBUG_MENU_IN_RELEASE = false` in `scripts/game_constants.gd`.

---

## Done

- [x] **Automated localization screenshot QA (all UI screens & store pages per locale)** — captured `3840×2160` Splash & Online Lobby PNGs + [loc_qa_contact_sheet.png](marketing/loc_qa/loc_qa_contact_sheet.png) across `en`, `zh_CN`, `ja`, and `pt_BR` (zero tofu/clipping; caught & fixed unlocalized Online Lobby subtitle).
  - `todo: [type:chore | joy:2 | impact:P2 | energy:S | time:1h]`
  - Capture automated screenshots of every UI screen/overlay (splash, HUD, pause, round/match over, online lobby/invite) and each localized Steam store page across `en`, `zh-CN`, `ja`, and `pt-BR` so you can flip through and verify no tofu, clipping, or overflow.
- [x] **Localize UI & Steam store page (`zh-CN`, `ja`, `pt-BR` only)** — bundled `MPLUSRounded1c` + `NotoSansSC` CJK fallbacks, added `scripts/loc.gd` (CLI → Steam → OS → `en`), wired UI strings across Splash/Modes/Pause/Online Lobby/Invites/Victory, and saved `schinese`/`japanese`/`brazilian` `Interface` + Short Description + About This Game on Base `5949680`.
  - `todo: [type:feature | joy:1 | impact:P2 | energy:M | time:4h]`
  - Focused 80/20 launch set: **Simplified Chinese (`zh-CN`)**, **Japanese (`ja`)**, and **Brazilian Portuguese (`pt-BR`)** for both in-game UI strings and Steam store page descriptions/tags (Base `5949680` & Demo `5949730`).
  - Reuse Pico Golf's localization pipeline; evaluate `assets/fonts/Fredoka.ttf` for Latin/European glyphs and bundle a CJK fallback font for `zh-CN` / `ja`.
- [x] **Revisit mode unlock pacing (7 modes, 120-round sequential unlock)** — updated `scripts/game_constants.gd` (`_compute_unlocked_modes`) to unlock **2 modes per unique clear** among the first 6 modes (`0→1, 1→3, 2→5, 3+→6`) and unlock **Antibody Resistance** only after clearing all 6 other modes (`6→7`); also updated `scripts/vs_cpu.gd` to restore the joiner's pre-match `GameConstants.run_mode` on `_exit_tree()`.
  - `todo: [type:feature | joy:3 | impact:P3 | energy:S | time:1h]`
- [x] **Revisit mode unlock pacing (7 modes, 120-round sequential unlock)** — updated `scripts/game_constants.gd` (`_compute_unlocked_modes`) to unlock **2 modes per unique clear** among the first 6 modes (`0→1, 1→3, 2→5, 3+→6`) and unlock **Antibody Resistance** only after clearing all 6 other modes (`6→7`); also updated `scripts/vs_cpu.gd` to restore the joiner's pre-match `GameConstants.run_mode` on `_exit_tree()`.
  - `todo: [type:feature | joy:3 | impact:P3 | energy:S | time:1h]`
- [x] **Add Steam Achievements** — wired 13 achievements in `scripts/steam_manager.gd`, `scripts/main.gd`, and `scripts/vs_cpu.gd` (7 mode clears + `ach_clear_all_modes` / **Fever Master** + 3 `vs CPU` wins + `ach_vs_local` / **Couch Rivals** + `ach_vs_friend_online` / **House Call**), skipped on Demo / debug spin lab / autopilot, created all 26 `256x256` unlocked+locked badges on Penpot **`Achievements`**, and **published** all 13 live on Steamworks `5949680` (`Base game` set, `13/100`).
  - `todo: [type:feature | joy:3 | impact:P1 | energy:S | time:3h]`
- [x] **Add Steam Achievements** — wired 13 achievements in `scripts/steam_manager.gd`, `scripts/main.gd`, and `scripts/vs_cpu.gd` (7 mode clears + `ach_clear_all_modes` / **Fever Master** + 3 `vs CPU` wins + `ach_vs_local` / **Couch Rivals** + `ach_vs_friend_online` / **House Call**), skipped on Demo / debug spin lab / autopilot, created all 26 `256x256` unlocked+locked badges on Penpot **`Achievements`**, and **published** all 13 live on Steamworks `5949680` (`Base game` set, `13/100`).
  - `todo: [type:feature | joy:3 | impact:P1 | energy:S | time:3h]`
- [x] **Update Steam store page to highlight Online `vs Friend` multiplayer** — enabled `Multi-player → PvP → Online` on both Base (`5949680`) and Demo (`5949730`), and appended an **Online vs Friend** bullet (private Best-of-5 Steam Friends invites, Steam avatars, synchronized garbage attacks, instant rematches) to Base's **About This Game** description. All changes are saved and live in store beta mode pending Valve's initial Coming Soon review.
  - `todo: [type:chore | joy:4 | impact:P1 | energy:XS | time:30m]`
- [x] **Update Steam store page to highlight Online `vs Friend` multiplayer** — enabled `Multi-player → PvP → Online` on both Base (`5949680`) and Demo (`5949730`), and appended an **Online vs Friend** bullet (private Best-of-5 Steam Friends invites, Steam avatars, synchronized garbage attacks, instant rematches) to Base's **About This Game** description. All changes are saved and live in store beta mode pending Valve's initial Coming Soon review.
  - `todo: [type:chore | joy:4 | impact:P1 | energy:XS | time:30m]`
- [x] **Phase 3 — 2-Client Real Steamworks Friends Test (PC + Steam Deck)** — verified live between `jordanblakey` (PC) and `jordanblakey_p2` (Steam Deck) with real Steam Lobbies, in-game invite modal (circular Steam avatars, no timeout, stale-invite auto-dismiss, 64-bit JSON `INVITE DECLINED`), two-way `"ready"` handshake, full-width `3-2-1-GO!` countdown banner (pause-blocked, slower Round 1), synced hard-drop trails & bubble pop FX/SFX, live gamertags/avatars, Match Over winner crest + `ClearSparkle` / `PauseMicroscopy` overflow + win/lose music, pause attribution, and host-authoritative rematch. Also added one-click local `Sync Deck` workflow (`tools/dev_sync_deck.bat` + `addons/devkit_sync/`).
  - `todo: [type:chore | joy:4 | impact:P3 | energy:M | time:4h]`
- [x] **Phase 2 — Steamworks Online Multiplayer (`SteamMP` Lobbies & P2P)** — added `scripts/steam_multiplayer.gd` autoload (`SteamMP` — Friends-Only lobbies, Steam Overlay invite dialog, `join_requested` handling, reliable/unreliable P2P packets via `sendP2PPacket`/`readP2PPacket`), wired **`vs Online (Steam)`** into the `splash.gd` carousel (Desktop + Steam-only, hidden on touch/WebGL), and synced dual bottles, garbage attacks, round outcomes, and rematch handshake in `scripts/vs_cpu.gd`.
  - `todo: [type:feature | joy:3 | impact:P3 | energy:L | time:1d]`
- [x] **Steam Leaderboards (Zero-UI Steamworks Score Upload)** — added 7 per-mode leaderboards (`score_standard`, `score_cluster_purge`, `score_rising_culture`, `score_tri_capsules`, `score_antibody_overdose`, `score_strain_swap`, `score_antibody_resistance`) in `scripts/steam_manager.gd` using `findOrCreateLeaderboard` + `uploadLeaderboardScore(score, true, PackedInt32Array(), handle)` (KEEP_BEST, descending, numeric). Hooked on single-player full clear (`beat_game`) and `GAME_OVER` in `scripts/main.gd`; silently skips WebGL/offline, Demo builds, debug spin cases, and all multiplayer (`vs CPU` / `vs Player` via `GameConstants.is_vs_cpu` + separate `vs_cpu.gd` scene).
  - `todo: [type:feature | joy:3 | impact:P3 | energy:S | time:2h]`
- [x] **Steam Leaderboards (Zero-UI Steamworks Score Upload)** — added 7 per-mode leaderboards (`score_standard`, `score_cluster_purge`, `score_rising_culture`, `score_tri_capsules`, `score_antibody_overdose`, `score_strain_swap`, `score_antibody_resistance`) in `scripts/steam_manager.gd` using `findOrCreateLeaderboard` + `uploadLeaderboardScore(score, true, PackedInt32Array(), handle)` (KEEP_BEST, descending, numeric). Hooked on single-player full clear (`beat_game`) and `GAME_OVER` in `scripts/main.gd`; silently skips WebGL/offline, Demo builds, debug spin cases, and all multiplayer (`vs CPU` / `vs Player` via `GameConstants.is_vs_cpu` + separate `vs_cpu.gd` scene).
  - `todo: [type:feature | joy:3 | impact:P3 | energy:S | time:2h]`
- [x] **Integrate `GodotSteam` SDK into Desktop builds** — installed **GodotSteam `v4.24-gde`** (`Steamworks SDK 1.65`) in `addons/godotsteam/`, added `scripts/steam_manager.gd` autoload (`SteamManager`, dynamic `Engine.get_singleton("Steam")` so WebGL parses cleanly, excluded `addons/godotsteam/*` from Web export preset), and verified live headless initialization against Steam (`app_id=5949680, user=jordanblakey, owned=true`).
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:3h]`
- [x] **Configure Steam Cloud Saves (Auto-Cloud for `save.cfg` & Demo `save_demo.cfg`)** — published `ufs` on Base (`5949680`, `save.cfg`) and Demo (`5949730`, `save_demo.cfg`) with `WinAppDataRoaming` / `Godot/app_userdata/Fever Pitch` (`[Cross-Platform]`, `10 MB` quota, `10` files, non-recursive, public/non-dev-only) and ticked **Steam Cloud** under Supported Features on both store pages (pending first Valve review).
  - `todo: [type:chore | joy:2 | impact:P3 | energy:XS | time:30m]`
  - Configure Steamworks Auto-Cloud on `5949680` pointing to Godot's `user://save.cfg` path so progress syncs across PCs.
- [x] **Add Wishlist-on-Steam funnel to itch.io page & Demo CTA** — added a bold top-of-description **Wishlist Fever Pitch on Steam** link (`https://store.steampowered.com/app/5949680/`, opens in a new tab) to `https://jordanblakey.itch.io/fever-pitch` and verified it live; created optional banner asset `marketing/itch_wishlist_on_steam_banner.png` (`680×120`); confirmed existing Demo completion CTA in `scenes/victory.tscn` / `scripts/victory.gd`.
  - `todo: [type:chore | joy:2 | impact:P2 | energy:XS | time:30m]`
- [x] **Complete Steamworks Accessibility Features survey**
  - `todo: [type:chore | joy:2 | impact:P3 | energy:XS | time:15m]`
  - Fill out the optional Accessibility Features metadata checklist on `5949680` Store Presence.
- [x] **Set & publish pricing for Base package (`Fever Pitch - 2043102`)** — submitted and set at **`$4.99 USD`** (Demo package `2043199` is `Free`).
  - `todo: [type:chore | joy:2 | impact:P2 | energy:XS | time:15m]`
- [x] **Write & publish Steam Coming Soon store page** — both **Store Presence** and **Build** checklists are complete and submitted to Valve's review queue for **Demo (`5949730`, Jan 12, 2027)** and **Base (`5949680`, Jan 20, 2027)**.
  - `todo: [type:chore | joy:2 | impact:P2 | energy:M | time:2h]`
- [x] **Set Planned Release Date on Base (`5949680`) & Demo (`5949730`)** — set Demo (`5949730`) to **Jan 13, 2027** and Base (`5949680`) to **Jan 20, 2027** (also dropped June 2027 Steam Next Fest since release is ahead of it).
  - `todo: [type:chore | joy:2 | impact:P2 | energy:XS | time:15m]`
- [x] **Export Steam store capsule art, library assets & thumbnail variants** — exported all 21 Steam/Itch/Icon/Achievement assets at `1x` PNG into `marketing/steam_exports/`, upgraded `assets/icon.png` and multi-size `assets/icon.ico`, regenerated all 20 native `1920x1080` screenshots (`tools/capture_screenshots.tscn`, `F9` debug shortcut, removed vestigial `GlowRow`), and uploaded capsules, library assets, icons, and 5+ gameplay screenshots to both Base (`5949680`) and Demo (`5949730`).
  - `todo: [type:chore | joy:3 | impact:P2 | energy:S | time:1h]`
- [x] **Record 20–30s Steam Gameplay Trailer** — built `tools/record_trailer.tscn` and encoded `marketing/fever_pitch_steam_trailer_1080p60.mp4` (`25.0s`, `1920x1080`, `60 fps`, `H.264 High`, `48 kHz` stereo AAC with `Block Blitz (2).m4a` + `store_capsule_main` end card).
  - `todo: [type:chore | joy:3 | impact:P2 | energy:M | time:2h]`
- [x] **Separate Demo & Full Game save data + verify linear 1-mode unlock**
  - `todo: [type:bug | joy:3 | impact:P2 | energy:S | time:1h]`
  - Investigate Demo and Full Game sharing the same `user://save.cfg` (clearing Standard Lvl 5 in Demo unlocked extra modes in the Full Game). Keep Demo unlocking 2 extra modes (capped to Level 5) on Standard Lvl 5 clear, and ensure Full Game uses strict linear **1-mode-per-clear** progression.
- [x] **Recolor `NEW` mode badge from yellow to green**
  - `todo: [type:polish | joy:4 | impact:P2 | energy:XS | time:15m]`
  - `NEW` currently looks too similar to the yellow `CLEARED` badge on the mode selector; switch `NEW` to green for clear visual distinction.
- [x] **Steam Demo Mode (Levels 1–5 cap)**
  - `todo: [type:chore | joy:3 | impact:P3 | energy:M | time:4h]`
  - Added `DEMO_MODE` feature flag (`OS.has_feature("demo")`) capping play to Levels 1–5, unlocking Modes 2–3 (`Cluster Purge`, `Rising Culture`) up to Level 5 after clearing Standard Lvl 5, locking Modes 4–7 as `FULL GAME`, and showing a `"DEMO COMPLETE!"` Steam wishlist epilogue on Victory.
- [x] **Buy Steam Direct AppID & configure Steamworks app/depots** — *(base AppID: **`5949680`** / Depot `5949681`; Demo AppID: **`5949730`**)*
  - `todo: [type:chore | joy:1 | impact:P2 | energy:S | time:1h]`
  - Purchase Steam Direct AppID, set base app name/genre, create Windows depot + Demo AppID, and add `steam_appid.txt` (gitignored or dev-only).
- [x] **Set up SteamPipe upload scripts & publish Steam Demo** — *(Base `5949680` & Demo `5949730` live in Steam via GitHub Actions, `v0.1.12` / `v0.1.12 Demo`)*
  - `todo: [type:chore | joy:2 | impact:P2 | energy:S | time:2h]`
  - Configured SteamPipe `app_build` / `depot_build` scripts and `.github/workflows/deploy-steam-demo.yml` to build & upload both Windows Base and Demo builds on push to `main` with `BuildInfo` run-number versioning.
- [x] **Phase 1.5 — Local Multiplayer vs Human (2 Input Devices)** — added `input_player_id` per-player input routing in `scripts/board.gd` (auto-supporting Keyboard vs Gamepad, Gamepad 1 vs Gamepad 2, and Split-Keyboard `WASD` vs `Arrows`), `vs Player` option in the main menu carousel (`scripts/splash.gd`), and `P1`/`P2` HUD & round/match overlays in `scripts/vs_cpu.gd`.
  - `todo: [type:feature | joy:5 | impact:P1 | energy:M | time:4h]`
- [x] **Phase 1 — Dual-Bottle Split-Screen View & Local Vs CPU (Best of 5)** — implemented `scenes/vs_cpu.tscn`, `scripts/vs_cpu.gd`, and `scripts/cpu_player.gd` with shared-seed dual bottles (`Levels 5/8/11/14/17`), animated garbage freefall (`scripts/board.gd`), consistent Fever meter color ramping (`scripts/game_constants.gd`), `vs CPU` difficulty carousel (`Chill` / `Normal` / `Hyper`), all-mode support (including Cluster Purge flood-fill & Strain Swap color-cycle search), Autopilot + 3x/10x debug tools, and parallel headless benchmark (`tools/sim_cpu.gd`, `tools/cpu_benchmark.md`).
  - `todo: [type:refactor | joy:5 | impact:P1 | energy:L | time:1d]`
- [x] **Unlockable Mode 3: Antibody Resistance (Final Mastery)** — implemented `RunMode.ANTIBODY_RESISTANCE` (`IMPLEMENTED_MODES = 7`, unlocked after clearing Strain Swap) assigning `ARMORED` (survives first clear/Antibody hit to crack armor), `DIVIDING` (mitosis into adjacent empty cells every 7 drops), and `RESISTANT` (Antibody-immune) across the 3 active strains with matching bottle rings/popups and Petri Dish status badges (`scripts/board.gd`, `scripts/petri_dish.gd`, `scripts/game_constants.gd`, `scripts/main.gd`).
  - `todo: [type:feature | joy:5 | impact:P1 | energy:L | time:1d]`
- [x] **Unlockable Mode: Strain Swap (Volatile Halves)** — implemented `RunMode.STRAIN_SWAP` (`IMPLEMENTED_MODES = 6`, unlocked after clearing Antibody Overdose) where rotating a capsule cycles both halves' colors forward (CW) or backward (CCW) through live non-eradicated strains and updates panic prediction (`scripts/board.gd`, `scripts/game_constants.gd`, `scripts/main.gd`).
  - `todo: [type:feature | joy:4 | impact:P1 | energy:M | time:4h]`
- [x] **Unlockable Mode: Tri-Capsules (3-Cell L-Shapes)**
  - `todo: [type:feature | joy:5 | impact:P1 | energy:L | time:1d]`
  - Swap standard 2-cell pills for **3-cell L-shaped capsules** (or mix 1x1 droplets with L-capsules) — same match-4 rules, completely different packing, overhang, and cascade geometry.
- [x] **Unlockable Mode 2: Antibody Overdose (Surgical Purge)** — implemented `RunMode.ANTIBODY_OVERDOSE` (`IMPLEMENTED_MODES = 5`, sequential unlock after clearing Tri-Capsules) with 6 strain colors (`COLORS`/`COLORS_DARK`/`COLORS_LIGHT`/`COLOR_NAMES` in `scripts/game_constants.gd`), denser bottles (`mini(76, 12 + (level - 1) * 3)`), 2x faster Antibody Orb charging including pill-only match charge (`scripts/board.gd`), 6-strain `Strains.roll_roster` (`scripts/strains.gd`), compact 6-strain `PetriDish` orbit (`scripts/petri_dish.gd`), dynamic 6-row `VirusFlipbookDrawer` atlas (`scripts/board.gd`), and mode HUD/overlay copy (`scripts/main.gd`).
  - `todo: [type:feature | joy:5 | impact:P1 | energy:M | time:4h]`
- [x] **Unlockable Mode: Tri-Capsules (3-Cell L-Shapes)** — implemented `RunMode.TRI_CAPSULES` (`IMPLEMENTED_MODES = 4`) in `scripts/game_constants.gd` (`draw_tri_capsule`), `scripts/board.gd` (3-cell L-offsets, 2x2 center rotation, 3-cell lock/cascade/panic simulation/throw/ghost/locked drawing), `scripts/next_preview.gd`, and `scripts/main.gd`.
  - `todo: [type:feature | joy:5 | impact:P1 | energy:L | time:1d]`
- [x] **Unlockable Mode: Rising Culture (Bottom-Up Tide)** — implemented `RunMode.RISING_CULTURE` (`IMPLEMENTED_MODES = 3`) in `scripts/game_constants.gd`, `scripts/board.gd` (pushes a fresh pathogen row with 2-3 gaps up from the bottom every 6 drops, floor surge warning bar, top-row overflow check, `"TIDE RISES!"` popup), and `scripts/main.gd` (live `Tide in N` / `SURGE NEXT!` HUD countdown).
  - `todo: [type:feature | joy:5 | impact:P1 | energy:M | time:4h]`
- [x] **Unlockable Mode 1: Cluster Purge (2x2 / Blob Clears + Mode Selector)** — added `RunMode` persistence (`run_mode`, `unlocked_modes = 2`) in `scripts/game_constants.gd`, Main Menu `ModeButton` + `ModeDescLabel` cycle selector in `scenes/splash.tscn` / `scripts/splash.gd`, 4-connected cluster clearing + denser spawn-safe bottles in `scripts/board.gd`, and `unlocked_modes`-scaled orbiting Golden Antibody Orbs in `scripts/victory.gd`.
  - `todo: [type:feature | joy:5 | impact:P1 | energy:M | time:4h]`
- [x] **Add fullscreen toggle in Settings**
  - `todo: [type:feature | joy:3 | impact:P1 | energy:XS | time:30m]`
  - Added `FullscreenToggle` to `SettingsBox` (`scenes/main.tscn`, `scripts/main.gd`) backed by `DisplayServer.window_set_mode()` and persisted via `GameConstants.fullscreen` in `user://save.cfg`.
- [x] **Implement confetti effect**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **Fix Tracklist scrolling with gamepad & WASD** — deferred `ensure_control_visible()` on focus in `scripts/main.gd`, added `W`/`S` pause-menu vertical focus navigation, and added held Left Stick auto-repeat (`0.34s` delay / `0.14s` repeat) for smooth scrolling across all 20 tracks.
  - `todo: [type:bug | joy:3 | impact:P1 | energy:S | time:2h]`
- [x] **Automated gameplay screenshots (20 shots)** — automated 1280×720 `gl_compatibility` capture runner saving 20 PNG shots (`marketing/shot_01_title_plunge.png` through `marketing/shot_20_victory_screen.png`) across title plunge/settled, levels 1–20, Fever tiers, Antibody ready, Pause colony, Settings, Tracklist, Controls, Stage Clear, Overflow, and Victory.
  - `todo: [type:feature | joy:4 | impact:P2 | energy:M | time:4h]`
- [x] **Background music composition polish** — expanded to 20 distinct pre-rendered tracks (`01`–`20` × 5 Fever stems + 3 looping interstitials) with varied synth patches (`fm_bell`, `fm_organ`, `hollow`, `soft_saw`, `tri`, bandlimited `pulse`/`square`), arpeggio styles (`down`, `updown`, `pedal`, `octave`), sustained/syncopated melodies, custom drum grooves, and bandlimited zero-DC additive synthesis.
  - `todo: [type:polish | joy:4 | impact:P2 | energy:S | time:2h]`
- [x] **Triage polish pass (microscopy, fever meter, music, victory & title polish)** — enforced zero-overlap microscopy spacing with wake-up edge clearance (`scripts/pause_microscopy.gd`, `scripts/splash_viruses.gd`), added a `3px` fill-synced Fever Meter border (`scenes/main.tscn`, `scripts/main.gd`), re-baked all 20 tracks with bandlimited zero-DC additive waveforms (`assets/music/*.ogg`), added a dithered bottom-lit horizon glow (`scripts/pattern_bg.gd`), baked the 8-bit fire loop (`assets/sfx/fire_loop.ogg`) and added a 2-tone level start chime + `Level %d` blink (`scripts/menu_sfx.gd`, `scripts/board.gd`, `scripts/main.gd`), fixed Tracklist gamepad scrolling (`scripts/main.gd`), replaced `LAB CLEARED` stars with glowing antibody orbs (`scenes/splash.tscn`, `scripts/splash.gd`), and added virus pop SFX + fire ambience + antibody orbs to `scripts/victory.gd`.
  - `todo: [type:polish | joy:4 | impact:P2 | energy:S | time:2h]`
- [x] **Title screen hero capsule plunge trail & chiptune fire audio** — animated `HeroTex` plunging in from upper-right with a 5-ghost flame-tinted sprite trail (`scripts/splash.gd`), paired with a stepped LFSR chiptune fire whoosh on entry and a quiet looping chiptune ember crackle while the title screen is open (`scripts/menu_sfx.gd`).
  - `todo: [type:bug | joy:4 | impact:P2 | energy:M | time:4h]`
- [x] **20-track pre-rendered OGG music pipeline** — baked all 20 tracks (`01`–`20` × 5 phase-locked OGG stems + 3 looping interstitials) to `assets/music/*.ogg`, wired on-demand stem streaming in `scripts/music_manager.gd`, expanded `GameConstants.enabled_bgm_tracks` to 20, and added a scrollable Tracklist menu in `scenes/main.tscn`.
  - `todo: [type:feature | joy:4 | impact:P2 | energy:L | time:1d]`
- [x] **Cover-art palette alignment check (`GameConstants.COLORS`)** — evaluated in-game capsule and virus colors alongside the new UI/logo overhaul; coral, cyan, and gold already match the hero artwork cleanly with strong darkfield contrast.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:L | time:1d]`
- [x] **Graphic art direction, UI palette & custom input badges** — paired hovering `assets/hero_flaming_capsule.png` + `assets/logo_title.png` on `scenes/splash.tscn`, wired `assets/logo_compact.png` into `scenes/main.tscn`, switched UI fonts to `Poppins-Medium.ttf` (body/labels) + `Poppins-Bold.ttf` (buttons/headings/HUD values), updated `assets/ui_theme.tres` and `scenes/main.tscn` to the ink-plum / cyan / coral / gold palette with hard graphic shadows (`shadow_size = 0`) and styled `TabContainer`, added procedural vector keycap & gamepad button badges (`scripts/controls_badges.gd`) with locked tab width, centered `FieldNoteHeader`, and gave the bottle wall sheen seamless rounded pill caps (`scripts/board.gd`).
  - `todo: [type:feature | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **Microscopy bokeh, group-level transparency & strain geometry polish** — upgraded `shaders/canvas_group_bokeh.gdshader` to a 21-tap Golden-Angle Vogel disk aperture blur, moved microscopy transparency to the `CanvasGroup` level (`pause_microscopy.gd`, `splash_viruses.gd`), exposed `@export_group("Inner Glow")` Inspector controls, and refined `Flu`, `Berry`, `Bullet`, and `Wheel` silhouettes in `scripts/strains.gd`.
  - `todo: [type:polish | joy:4 | impact:P2 | energy:S | time:2h]`
- [x] **Level 20 victory screen & permanent title-screen badge** — beating Level 20 triggers a celebratory golden `"LAB CLEARED!"` Victory overlay (`PLAY AGAIN` / `MAIN MENU`), persists `progress/cleared_game = true` in `user://save.cfg`, and displays a permanent `"LAB CLEARED  |  20/20"` capsule badge on `scenes/splash.tscn`.
  - `todo: [type:polish | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **FPS hitch at startup** — fixed fake 1s ramp-up in `scripts/debug_fps.gd` by computing instantaneous `float(_frames) / _timer` FPS (skipping cold-boot sample), added a `0.35s` audio preload grace window + trimmed title slices in `scripts/music_manager.gd`, and batched level-start Lanczos flipbook downsampling to 12 cells/frame in `scripts/board.gd` (verified flat green 60 FPS on launch).
  - `todo: [type:bug | joy:4 | impact:P1 | energy:M | time:4h]`
- [x] **Cover / key art polish & press kit** — finalized `marketing/key_art_full.jpeg`, `marketing/itch_cover.png`, isolated logo/capsule/background layers, NES-style instruction manual spread (`marketing/manual_spread_gameplay.jpg` + `manual_page_01_gameplay.html`), and updated `README.md`.
  - `todo: [type:docs | joy:2 | impact:P2 | energy:S | time:2h]`
- [x] **Low FPS on Level 15 when Fever is maxed** — cached `_update_predicted_panic()`, skipped panic simulation when `fever >= 75.0`, and replaced per-frame vector redraws of board viruses with a 2×-supersampled Lanczos 48-frame per-level flipbook pool (verified locked 60 FPS on Level 19 Overflow).
  - `todo: [type:feature | joy:3 | impact:P1 | energy:M | time:4h]`
- [x] **Crisp HiDPI toggle switches** — switched `_make_toggle_texture()` in `scripts/main.gd` to `DPITexture.create_from_string()` (with 2× SVG fallback) so toggles stay razor-sharp at any display scale.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:XS | time:30m]`
- [x] **B button / Esc closes Pause menu** — added `PauseView.MENU` `ui_cancel` handling in `scripts/main.gd` to unpause cleanly.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **Strain-relevant Field Notes + header on clipboard** — expanded `MicroFacts.SCIENCE_NOTES` to 20 dedicated notes aligned 1:1 with `NOTES[0..19]` and added the `FIELD NOTE` section header above `NoteScience` in `scenes/main.tscn`.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Eliminated color stops spawning in new pills** — `_pick_live_color()` in `scripts/board.gd` excludes `eradicated_colors` when rolling new capsules and immediately rerolls any eradicated half waiting in the Next preview.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **WebGL freeze on Level 6 (itch.io HTML5 build)** — resolved by Flyweight `StyleBoxFlat` caching (eliminating ~300/sec allocations) and confirmed fixed in itch.io WebGL QA; also optimized `CanvasGroup` bokeh (9-tap, no mipmaps) for WebGL2 performance.
  - `todo: [type:bug | joy:4 | impact:P0 | energy:M | time:4h]`
- [x] **Immediate held move/drop on capsule fall start** — `_sync_held_input_on_fall_start()` in `scripts/board.gd` responds immediately to held left/right/soft-drop when entering `FALLING`.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Steam release brainstorm** — discussed Steam viability & positioning; decided to prioritize making cool, gimmick-free games (no forced roguelite layer) and finish polish first.
  - `todo: [type:planning | joy:2 | impact:P0 | energy:S | time:2h]`
- [x] **Pause & title screen microscopy overhaul** — added live `CanvasGroup` mipmapped focal-plane bokeh (`shaders/canvas_group_bokeh.gdshader`), smooth dithered cycling horizon glow (`shaders/horizon_glow.gdshader`), balanced `BLEND_MODE_ADD` halos, Stokes–Einstein Langevin Brownian motion, smooth fluid collisions, higher-segment virus curves (`scripts/strains.gd`), and a 3× multiplying Pause colony (`scripts/pause_microscopy.gd`).
  - `todo: [type:feature | joy:4 | impact:P2 | energy:L | time:1d]`
- [x] **Capsule-shaped buttons** — created global `assets/ui_theme.tres` (`corner_radius = 999`, `corner_detail = 16`) wired in `project.godot` and updated toggle rows in `scripts/main.gd`.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:XS | time:30m]`
- [x] **Symmetric rotation pivot & bottle-neck kick fix** — mirrored CCW (top-right) / CW (top-left) 2×2 pivot via `rot_pivot_right`, fixed open-air `last_wall_kick_x` override, and added upward kick into the bottle neck (`row = -1`) from `cap_row == 0` (`scripts/board.gd`).
  - `todo: [type:bug | joy:3 | impact:P1 | energy:S | time:2h]`
- [x] **Horizontal lock-delay reset ("spin stall")** — decided to keep Guideline Tetris-style move-reset lock delay (`MAX_LOCK_RESETS = 15` in `scripts/board.gd`).
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Icon & title screen aura polish** — removed outer border on `assets/icon.png` / `assets/icon.ico`, expanded dark background to a 2px margin, and enlarged the concentric glow circles behind the capsule on both the icon and splash screen (`scripts/splash.gd`, `scenes/splash.tscn`).
  - `todo: [type:polish | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **App icon for Windows executable** — generated crisp capsule `assets/icon.png` (256×256) and multi-size `assets/icon.ico` (16–256px) and wired into `project.godot` + `export_presets.cfg`.
  - `todo: [type:polish | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **Threat detection for combo/chain clears** — `_update_predicted_panic()` now simulates full cascade steps (match → clear → detach surviving halves → settle gravity) so chain-cleared viruses also panic.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Put `Continue` at the top of the main menu** — reordered `ContinueButton` above `NewGameButton` in `scenes/splash.tscn` and default-focused `Continue` when a save exists.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Flyweight `StyleBoxFlat` caching** — eliminated ~300/sec per-frame `StyleBoxFlat.new()` allocations across `board.gd`, `petri_dish.gd`, and `clipboard_panel.gd`.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Gamepad horizontal rapid-input burst** — added Schmitt-trigger hysteresis for `JOY_AXIS_LEFT_X` (`0.62` press / `0.38` release) and `not event.is_echo()` guard in `scripts/board.gd` so deadzone chatter can't bypass DAS/ARR.
  - `todo: [type:chore | joy:2 | impact:P0 | energy:M | time:4h]`
- [x] **Update README and itch listings.**
  - `todo: [type:docs | joy:2 | impact:P2 | energy:S | time:2h]`
- [x] **Full Lab Note parity** — expand `MicroFacts` and `MicroIcon` so every one of the 20 pathogens in `Strains.ROSTER` has its own dedicated note and matching silhouette.
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Bring in CI/CD scaffolding from other projects (`.github/workflows/deploy-itch.yml` + `export_presets.cfg`)**
  - `todo: [type:chore | joy:2 | impact:P2 | energy:M | time:4h]`
- [x] **Set up `BUTLER_API_KEY` secret in GitHub repo**
  - `todo: [type:feature | joy:2 | impact:P2 | energy:S | time:2h]`
- [x] **Create `jordanblakey/fever-pitch` project on itch.io and verify live Web + Windows deploy**
  - `todo: [type:chore | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Scaffold playable Godot 4.8 MVP (8x16 bottle, match-4, cascades, Fever Meter)**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Interactive main menu / splash screen with seamless spinning capsule, uniform specular ribbon, `FadeOverlay`, New Game, Continue, Exit Game + `user://save.cfg`**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Bundle ** — Fredoka** (UI) and **Caveat** (handwritten clipboard tips) OFL fonts**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Pause menu with Resume, Settings (`DPITexture` Music/SFX/Ghost/Shake toggles + tabbed Keyboard/Gamepad Controls), debug-only Debug menu (with ** — Win Current Level** + **Spin Lab** QA suite & clipboard instructions), and Main Menu**
  - `todo: [type:chore | joy:4 | impact:P2 | energy:S | time:2h]`
- [x] **Frosted 5x5 Gaussian blur pause screen with randomized round-themed darkfield microscopy drifting behind it (zero overlap via `CanvasGroup`)**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Full gamepad navigation (`D-Pad`, `Left Stick`, `A`/`B`, `LB`/`RB` tabs) + analog deadzone, DAS, and soft-drop tuning**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Direction-aware rotation wall-kicks, downward overhang tuck, symmetric chimney pivot, wall-return kick, and vertical neck rotation rule**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Procedural menu + gameplay SFX (`MenuSfx` autoload) and staggered top-to-bottom soap-bubble pops with rising pitch**
  - `todo: [type:polish | joy:4 | impact:P2 | energy:S | time:2h]`
- [x] **Chunky rounded pill bottle + two-stage depth-of-field background pill toss + solid-polygon hard-drop light trail + snappy capsule rotation + Tetris lock-delay resets**
  - `todo: [type:feature | joy:4 | impact:P2 | energy:M | time:4h]`
- [x] **Fever Pitch twist mechanic** : graduated fever speedup, `2x Score` at 50%+, `1x1` Antibody Orb at 100% (deterministic `down -> up -> left -> right` clear, can whiff, no refill on Antibody clear, virus/chain/multi-line gain only)
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Diegetic virus panic prediction (only viruses that would actually clear at the ghost landing spot freak out!)**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **20 animated repeating pattern backgrounds**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:S | time:2h]`
- [x] **20 real human pathogens with 7 silhouette archetypes, randomized Seething/Hyper/Sleepy body-language personalities, CCW orbiting Petri dish with nickname badges, loud eradication pop, and wooden clipboard Lab Notes with tips**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
- [x] **Generate `630x500` itch.io cover image (`store/itch_cover.png` with `.gdignore`)**
  - `todo: [type:feature | joy:3 | impact:P2 | energy:M | time:4h]`
