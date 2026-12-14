class_name GameConstants
extends RefCounted

## Classic Dr. Mario bottle dimensions.
const COLS: int = 8
const ROWS: int = 16
const CELL_SIZE: float = 38.0

## Capsule spawn position (top-middle bottle neck).
const SPAWN_COL: int = 3
const SPAWN_ROW: int = 0

## Cell kinds.
enum CellKind {
	EMPTY = 0,
	VIRUS = 1,
	HALF = 2,
	SINGLE = 3,
}

## Game states.
enum State {
	READY,
	THROWING,
	FALLING,
	CLEARING,
	CASCADING,
	PAUSED,
	STAGE_CLEAR,
	GAME_OVER,
}

## Palette for the 3 core colors: Coral Red, Sunny Amber, Mint Cyan.
const COLORS: Array[Color] = [
	Color(0.98, 0.30, 0.42, 1.0), # Red / Coral
	Color(1.00, 0.78, 0.20, 1.0), # Yellow / Amber
	Color(0.18, 0.85, 0.78, 1.0), # Blue / Mint Cyan
]

const COLORS_DARK: Array[Color] = [
	Color(0.62, 0.11, 0.22, 1.0),
	Color(0.68, 0.44, 0.04, 1.0),
	Color(0.06, 0.48, 0.48, 1.0),
]

const COLORS_LIGHT: Array[Color] = [
	Color(1.00, 0.68, 0.74, 1.0),
	Color(1.00, 0.93, 0.62, 1.0),
	Color(0.65, 0.98, 0.95, 1.0),
]

const COLOR_NAMES: Array[String] = ["Red", "Yellow", "Cyan"]

## Timing constants (seconds).
const DAS_DELAY: float = 0.21
const ARR_INTERVAL: float = 0.055
const SOFT_DROP_INTERVAL: float = 0.045
const CLEAR_DURATION: float = 0.28
const CASCADE_INTERVAL: float = 0.11
const LOCK_DELAY: float = 0.38
const MAX_LOCK_RESETS: int = 15

## Scoring.
const VIRUS_BASE_SCORE: int = 100
const MATCH_CELL_BONUS: int = 25

## Computes fall interval (seconds per row) based on level.
static func get_fall_interval(level: int) -> float:
	return maxf(0.11, 0.72 - float(level - 1) * 0.045)

## Computes virus count for a given level.
static func get_virus_count(level: int) -> int:
	return mini(84, 4 + (level - 1) * 4)

## Lightweight save state & scene-handoff flags.
const SAVE_PATH: String = "user://save.cfg"
static var pending_start_level: int = 0
static var show_ghost: bool = true
static var screen_shake: bool = true
static var music_enabled: bool = true
static var sfx_enabled: bool = true

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func load_save() -> Dictionary:
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(SAVE_PATH)
	if err != OK:
		return {"level": 1, "high_score": 0}
	show_ghost = bool(cfg.get_value("settings", "show_ghost", true))
	screen_shake = bool(cfg.get_value("settings", "screen_shake", true))
	music_enabled = bool(cfg.get_value("settings", "music_enabled", true))
	sfx_enabled = bool(cfg.get_value("settings", "sfx_enabled", true))
	return {
		"level": maxi(1, int(cfg.get_value("progress", "level", 1))),
		"high_score": maxi(0, int(cfg.get_value("progress", "high_score", 0))),
	}

static func save_progress(level: int, high_score: int) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "level", maxi(1, level))
	cfg.set_value("progress", "high_score", maxi(0, high_score))
	cfg.save(SAVE_PATH)

static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("settings", "show_ghost", show_ghost)
	cfg.set_value("settings", "screen_shake", screen_shake)
	cfg.set_value("settings", "music_enabled", music_enabled)
	cfg.set_value("settings", "sfx_enabled", sfx_enabled)
	cfg.save(SAVE_PATH)
