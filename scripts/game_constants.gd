class_name GameConstants
extends RefCounted

## Classic Dr. Mario bottle dimensions.
const COLS: int = 8
const ROWS: int = 16
const CELL_SIZE: float = 38.0

## Capsule spawn position (top-middle bottle neck).
const SPAWN_COL: int = 3
const SPAWN_ROW: int = 0

## Temporarily include the Debug / Spin Lab pause menu in release builds for QA.
const INCLUDE_DEBUG_MENU_IN_RELEASE: bool = true


static func is_debug_menu_enabled() -> bool:
	return OS.is_debug_build() or INCLUDE_DEBUG_MENU_IN_RELEASE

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
const DAS_DELAY: float = 0.17
const ARR_INTERVAL: float = 0.042
const SOFT_DROP_INTERVAL: float = 0.056
const CLEAR_DURATION: float = 0.28
const CASCADE_INTERVAL: float = 0.11
const LOCK_DELAY: float = 0.38
const MAX_LOCK_RESETS: int = 15

## Scoring.
const VIRUS_BASE_SCORE: int = 100
const MATCH_CELL_BONUS: int = 25

## Computes fall interval (seconds per row) based on level.
static func get_fall_interval(level: int) -> float:
	return maxf(0.20, 0.72 - float(level - 1) * 0.028)

enum RunMode {
	STANDARD = 0,
	CLUSTER_PURGE = 1,
	RISING_CULTURE = 2,
	TRI_CAPSULES = 3,
	STRAIN_SWAP = 4,
	ANTIBODY_OVERDOSE = 5,
	ANTIBODY_RESISTANCE = 6,
}

const TOTAL_MODES: int = 7
const IMPLEMENTED_MODES: int = 3

## Computes virus count for a given level.
static func get_virus_count(level: int) -> int:
	var base: int = 4 + (level - 1) * 3
	if run_mode == RunMode.CLUSTER_PURGE:
		return mini(72, base + 6)
	if run_mode == RunMode.RISING_CULTURE:
		return mini(42, 4 + (level - 1) * 2)
	return mini(64, base)


static func get_mode_name(mode: int) -> String:
	match mode:
		RunMode.CLUSTER_PURGE:
			return "Cluster Purge"
		RunMode.RISING_CULTURE:
			return "Rising Culture"
		RunMode.TRI_CAPSULES:
			return "Tri-Capsules"
		RunMode.STRAIN_SWAP:
			return "Strain Swap"
		RunMode.ANTIBODY_OVERDOSE:
			return "Antibody Overdose"
		RunMode.ANTIBODY_RESISTANCE:
			return "Antibody Resistance"
		_:
			return "Standard"


static func get_mode_desc(mode: int) -> String:
	match mode:
		RunMode.CLUSTER_PURGE:
			return "4+ connected clusters; denser bottles"
		RunMode.RISING_CULTURE:
			return "Pathogens rise from below every 10 drops"
		RunMode.TRI_CAPSULES:
			return "3-cell L-shaped capsules"
		RunMode.STRAIN_SWAP:
			return "Rotating swaps capsule colors"
		RunMode.ANTIBODY_OVERDOSE:
			return "6 strains; fast Antibody charges"
		RunMode.ANTIBODY_RESISTANCE:
			return "Armored & dividing pathogens"
		_:
			return "Classic 4-in-a-row clears"

## Lightweight save state & scene-handoff flags.
const MAX_LEVEL: int = 20
const SAVE_PATH: String = "user://save.cfg"
static var pending_start_level: int = 0
static var pending_start_score: int = 0
static var cleared_game: bool = false
static var cleared_modes_mask: int = 0
static var just_unlocked_mode: int = -1
static var run_mode: int = RunMode.STANDARD
static var saved_run_mode: int = RunMode.STANDARD
static var unlocked_modes: int = 3
static var last_victory_score: int = 0
static var last_victory_best: int = 0
static var microscopy_inner_glow: float = 0.4
static var microscopy_glow_size: float = 0.2
static var microscopy_glow_spread: float = 1.5
static var microscopy_glow_tint: Color = Color(1.0, 1.0, 1.0, 0.0) # a=0 uses strain light color; a>0 mixes toward tint
static var show_ghost: bool = true
static var screen_shake: bool = true
static var music_enabled: bool = true
static var sfx_enabled: bool = true
static var high_graphics: bool = true
static var fullscreen: bool = false
static var touch_detected: bool = false
static var debug_force_mobile: bool = false
static var _mobile_web_checked: bool = false
static var _mobile_web_cached: bool = false
static var enabled_bgm_tracks: Array[bool] = [
	true, true, true, true, true,
	true, true, true, true, true,
	true, true, true, true, true,
	true, true, true, true, true,
]

static func is_mobile_web() -> bool:
	if _mobile_web_checked:
		return _mobile_web_cached
	_mobile_web_checked = true
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		_mobile_web_cached = true
		return true
	if OS.has_feature("web"):
		if DisplayServer.is_touchscreen_available():
			_mobile_web_cached = true
			return true
		if Engine.has_singleton("JavaScriptBridge"):
			var res: Variant = JavaScriptBridge.eval("(window.matchMedia && window.matchMedia('(pointer: coarse)').matches && navigator.maxTouchPoints > 0) || /Mobi|Android|iPhone|iPad|iPod/i.test(navigator.userAgent)")
			_mobile_web_cached = bool(res)
			return _mobile_web_cached
	_mobile_web_cached = false
	return false


static func should_show_touch_controls() -> bool:
	return debug_force_mobile or touch_detected or is_mobile_web()


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func load_save() -> Dictionary:
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(SAVE_PATH)
	if err != OK:
		high_graphics = not is_mobile_web()
		return {"level": 1, "high_score": 0, "run_score": 0, "active_run": false, "cleared_game": false}
	show_ghost = bool(cfg.get_value("settings", "show_ghost", true))
	screen_shake = bool(cfg.get_value("settings", "screen_shake", true))
	music_enabled = bool(cfg.get_value("settings", "music_enabled", true))
	sfx_enabled = bool(cfg.get_value("settings", "sfx_enabled", true))
	high_graphics = bool(cfg.get_value("settings", "high_graphics", not is_mobile_web()))
	fullscreen = bool(cfg.get_value("settings", "fullscreen", false))
	apply_fullscreen()
	cleared_game = bool(cfg.get_value("progress", "cleared_game", false))
	cleared_modes_mask = int(cfg.get_value("progress", "cleared_modes_mask", 0))
	if cleared_game and cleared_modes_mask == 0:
		cleared_modes_mask = 1
	cleared_game = (cleared_modes_mask != 0)
	unlocked_modes = clampi(int(cfg.get_value("progress", "unlocked_modes", 3)), 1, IMPLEMENTED_MODES)
	var fallback_mode: int = int(cfg.get_value("settings", "run_mode", RunMode.STANDARD))
	saved_run_mode = clampi(int(cfg.get_value("progress", "saved_run_mode", fallback_mode)), 0, unlocked_modes - 1)
	run_mode = saved_run_mode
	var saved_tracks: Variant = cfg.get_value("settings", "enabled_bgm_tracks", [])
	if saved_tracks is Array and saved_tracks.size() == 5:
		for i in range(5):
			enabled_bgm_tracks[i] = bool(saved_tracks[i])
	var lvl: int = maxi(1, int(cfg.get_value("progress", "level", 1)))
	var rscore: int = maxi(0, int(cfg.get_value("progress", "run_score", 0)))
	var active_run: bool = bool(cfg.get_value("progress", "active_run", lvl > 1 or rscore > 0))
	return {
		"level": lvl,
		"high_score": maxi(0, int(cfg.get_value("progress", "high_score", 0))),
		"run_score": rscore,
		"active_run": active_run,
		"cleared_game": cleared_game,
	}

static func save_progress(level: int, high_score: int, run_score: int = -1) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "active_run", true)
	cfg.set_value("progress", "level", maxi(1, level))
	cfg.set_value("progress", "high_score", maxi(0, high_score))
	if run_score >= 0:
		cfg.set_value("progress", "run_score", run_score)
	saved_run_mode = run_mode
	cfg.set_value("progress", "saved_run_mode", saved_run_mode)
	cfg.set_value("progress", "cleared_game", cleared_game)
	cfg.set_value("progress", "unlocked_modes", unlocked_modes)
	cfg.set_value("settings", "run_mode", run_mode)
	cfg.save(SAVE_PATH)


static func clear_active_run(high_score: int) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "active_run", false)
	cfg.set_value("progress", "level", 1)
	cfg.set_value("progress", "run_score", 0)
	cfg.set_value("progress", "high_score", maxi(0, high_score))
	cfg.set_value("progress", "cleared_game", cleared_game)
	cfg.set_value("progress", "unlocked_modes", unlocked_modes)
	cfg.save(SAVE_PATH)

static func mark_game_cleared() -> void:
	cleared_modes_mask = cleared_modes_mask | (1 << run_mode)
	cleared_game = true
	just_unlocked_mode = -1
	if run_mode + 1 >= unlocked_modes and unlocked_modes < IMPLEMENTED_MODES:
		just_unlocked_mode = unlocked_modes
		unlocked_modes = mini(IMPLEMENTED_MODES, run_mode + 2)
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "cleared_game", true)
	cfg.set_value("progress", "cleared_modes_mask", cleared_modes_mask)
	cfg.set_value("progress", "unlocked_modes", unlocked_modes)
	cfg.save(SAVE_PATH)


static func clear_game_cleared() -> void:
	cleared_game = false
	cleared_modes_mask = 0
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "cleared_game", false)
	cfg.set_value("progress", "cleared_modes_mask", 0)
	cfg.save(SAVE_PATH)


static func lock_all_modes() -> void:
	unlocked_modes = 1
	cleared_game = false
	cleared_modes_mask = 0
	just_unlocked_mode = -1
	run_mode = RunMode.STANDARD
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "unlocked_modes", 1)
	cfg.set_value("progress", "cleared_game", false)
	cfg.set_value("progress", "cleared_modes_mask", 0)
	cfg.set_value("settings", "run_mode", RunMode.STANDARD)
	cfg.save(SAVE_PATH)


static func is_mode_cleared(mode: int) -> bool:
	return (cleared_modes_mask & (1 << mode)) != 0


static func get_cleared_modes_count() -> int:
	var count: int = 0
	for m in range(TOTAL_MODES):
		if is_mode_cleared(m):
			count += 1
	return count

static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("settings", "show_ghost", show_ghost)
	cfg.set_value("settings", "screen_shake", screen_shake)
	cfg.set_value("settings", "music_enabled", music_enabled)
	cfg.set_value("settings", "sfx_enabled", sfx_enabled)
	cfg.set_value("settings", "high_graphics", high_graphics)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.set_value("settings", "run_mode", run_mode)
	cfg.set_value("settings", "enabled_bgm_tracks", enabled_bgm_tracks)
	cfg.save(SAVE_PATH)


static func apply_fullscreen() -> void:
	if OS.has_feature("headless"):
		return
	var cur_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if fullscreen:
		if cur_mode != DisplayServer.WINDOW_MODE_FULLSCREEN and cur_mode != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		# Only exit fullscreen if currently fullscreen; avoid un-maximizing or shrinking a windowed startup.
		if cur_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or cur_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var win_size: Vector2i = DisplayServer.window_get_size()
			if win_size.x < 640 or win_size.y < 360:
				DisplayServer.window_set_size(Vector2i(1280, 720))


## Shared seamless glossy capsule renderer (used by Splash, NextPreview, and Board).
static func _draw_half_capsule(canvas: CanvasItem, end_pt: Vector2, mid_pt: Vector2, r: float, color: Color, segs: int = 16) -> void:
	var axis: Vector2 = mid_pt - end_pt
	if axis.length_squared() < 0.0001:
		canvas.draw_circle(end_pt, r, color)
		return
	var dir: Vector2 = axis.normalized()
	var n := Vector2(-dir.y, dir.x)
	var ang: float = dir.angle()
	var poly := PackedVector2Array()
	poly.append(mid_pt + n * r)
	poly.append(mid_pt - n * r)
	for i in range(segs + 1):
		var a: float = ang - PI * 0.5 - float(i) * (PI / float(segs))
		poly.append(end_pt + Vector2(cos(a), sin(a)) * r)
	canvas.draw_colored_polygon(poly, color)


static func draw_capsule(
	canvas: CanvasItem,
	p0: Vector2,
	p1: Vector2,
	color_a: int,
	color_b: int,
	r: float,
	alpha: float = 1.0
) -> void:
	var c: Vector2 = (p0 + p1) * 0.5
	var ca: Color = COLORS[clampi(color_a, 0, 2)]
	var cb: Color = COLORS[clampi(color_b, 0, 2)]
	var da: Color = COLORS_DARK[clampi(color_a, 0, 2)]
	var db: Color = COLORS_DARK[clampi(color_b, 0, 2)]
	ca.a = alpha
	cb.a = alpha
	da.a = alpha
	db.a = alpha

	# 1. Seamless outer dark silhouette halves (pure polygons — zero draw_line feather blur).
	_draw_half_capsule(canvas, p0, c, r, da)
	_draw_half_capsule(canvas, p1, c, r, db)

	# 2. Inner glossy color halves on top.
	var inner_r: float = r * 0.84
	_draw_half_capsule(canvas, p0, c, inner_r, ca)
	_draw_half_capsule(canvas, p1, c, inner_r, cb)

	# 3. Single translucent rounded-capsule specular polygon (uniform alpha, no endcap overlap).
	var scale: float = r / 24.0
	var spec_a: Vector2 = p0 + Vector2(-7.0, -8.0) * scale
	var spec_b: Vector2 = p1 + Vector2(-6.0, -8.0) * scale
	var spec_r: float = maxf(1.4, 3.0 * scale)
	var diff: Vector2 = spec_b - spec_a
	if diff.length_squared() < 0.001:
		canvas.draw_circle(spec_a, spec_r, Color(1.0, 1.0, 1.0, 0.42 * alpha))
		return
	var s_dir: Vector2 = diff.normalized()
	var s_ang: float = s_dir.angle()
	var spec_poly := PackedVector2Array()
	var arc_steps: int = 8
	for i in range(arc_steps + 1):
		var a: float = s_ang - PI * 0.5 + float(i) * (PI / float(arc_steps))
		spec_poly.append(spec_b + Vector2(cos(a), sin(a)) * spec_r)
	for i in range(arc_steps + 1):
		var a: float = s_ang + PI * 0.5 + float(i) * (PI / float(arc_steps))
		spec_poly.append(spec_a + Vector2(cos(a), sin(a)) * spec_r)
	canvas.draw_colored_polygon(spec_poly, Color(1.0, 1.0, 1.0, 0.42 * alpha))


static func draw_antibody_orb(
	canvas: CanvasItem,
	center: Vector2,
	r: float,
	alpha: float = 1.0,
	anim_t: float = 0.0
) -> void:
	var pulse: float = 0.5 + 0.5 * sin(anim_t * 10.0)
	var gold := Color(1.0, 0.88, 0.36, alpha)
	var pearl := Color(0.98, 0.99, 1.0, alpha)
	var glow := Color(1.0, 0.92, 0.48, (0.28 + 0.24 * pulse) * alpha)
	canvas.draw_circle(center, r * 1.28, glow)
	canvas.draw_circle(center, r, gold)
	canvas.draw_circle(center, r * 0.82, pearl)
	# Crisp Y-shaped antibody emblem centered inside the orb.
	var stem_col := Color(0.95, 0.62, 0.08, alpha)
	canvas.draw_line(center + Vector2(0.0, r * 0.42), center, stem_col, 2.6, true)
	canvas.draw_line(center, center + Vector2(-r * 0.38, -r * 0.38), stem_col, 2.6, true)
	canvas.draw_line(center, center + Vector2(r * 0.38, -r * 0.38), stem_col, 2.6, true)


static func draw_soap_pop(
	canvas: CanvasItem,
	pos: Vector2,
	t: float,
	start_r: float,
	end_r: float,
	col: Color,
	light: Color,
	droplets: int = 6,
	angle_offset: float = 0.0
) -> void:
	var inv: float = 1.0 - t
	var r: float = lerpf(start_r, end_r, 1.0 - pow(inv, 2.0))
	var ring_col: Color = light.lerp(Color.WHITE, 0.35)
	ring_col.a = 0.85 * inv
	canvas.draw_arc(pos, r, 0.0, TAU, 28, ring_col, maxf(1.2, 4.2 * inv), true)

	if t < 0.45:
		var fill_col: Color = col
		fill_col.a = 0.24 * (1.0 - t / 0.45)
		canvas.draw_circle(pos, r * 0.96, fill_col)

	if t < 0.65:
		var hi_col := Color(1.0, 1.0, 1.0, 0.72 * (1.0 - t / 0.65))
		canvas.draw_arc(pos, r * 0.72, PI * 1.12, PI * 1.48, 8, hi_col, maxf(1.0, 2.6 * inv), true)

	var tick_col: Color = light
	tick_col.a = 0.78 * inv
	for i in range(droplets):
		var a: float = angle_offset + float(i) * (TAU / float(droplets))
		var dir := Vector2(cos(a), sin(a))
		var d_inner: float = r + 2.0 + t * 4.0
		var d_outer: float = d_inner + 4.5 * inv
		canvas.draw_line(pos + dir * d_inner, pos + dir * d_outer, tick_col, maxf(1.2, 2.4 * inv), true)


static func draw_single_pill(
	canvas: CanvasItem,
	center: Vector2,
	color_idx: int,
	r: float,
	alpha: float = 1.0
) -> void:
	var c: Color = COLORS[clampi(color_idx, 0, 2)]
	var d: Color = COLORS_DARK[clampi(color_idx, 0, 2)]
	c.a = alpha
	d.a = alpha
	canvas.draw_circle(center, r, d, true, -1.0, true)
	canvas.draw_circle(center, r * 0.84, c, true, -1.0, true)
	var scale: float = r / 24.0
	canvas.draw_circle(center + Vector2(-6.5, -7.5) * scale, maxf(1.5, 3.2 * scale), Color(1.0, 1.0, 1.0, 0.42 * alpha), true, -1.0, true)


static func create_manual_overlay(parent: Control, on_close: Callable) -> Dictionary:
	var scrim := ColorRect.new()
	scrim.name = "ManualOverlay"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.03, 0.08, 0.90)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.visible = false
	parent.add_child(scrim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_right", 44)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 22)
	scrim.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var tex_rect := TextureRect.new()
	tex_rect.texture = load("res://assets/manual_spread_gameplay.jpg")
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(tex_rect)

	var back_btn := Button.new()
	back_btn.name = "ManualBackButton"
	back_btn.custom_minimum_size = Vector2(200, 44)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.text = "Back"
	back_btn.pressed.connect(on_close)
	vbox.add_child(back_btn)

	return {"overlay": scrim, "back_btn": back_btn}
