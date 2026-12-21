class_name Board
extends Control

## Emitted when score, level, viruses left, chain, or fever change.
signal stats_changed(score: int, level: int, viruses_left: int, fever: float, chain: int)
## Emitted when the upcoming capsule changes.
signal next_capsule_changed(color_a: int, color_b: int, color_c: int)
## Emitted when the game state transitions.
signal state_changed(new_state: GameConstants.State)
## Emitted when the 3 randomized virus strains for the level are rolled.
signal strains_changed(strains: Array[Dictionary])
## Emitted once when all viruses of a color are wiped from the bottle.
signal strain_eradicated(color_idx: int)
## Emitted when a cleared strain resurfaces on a rising tide.
signal strain_resurrected(color_idx: int)
## Emitted when the next capsule switches to/from an Antibody Pill.
signal next_antibody_changed(is_antibody: bool)
## Emitted whenever a level is initialized so the HUD can flash the level banner.
signal level_started(level: int)
## Emitted in VS mode when a 2+ combo/cascade/Antibody clear sends garbage to the opponent.
signal attack_sent(amount: int)
## Emitted when pending incoming garbage count changes.
signal garbage_changed(pending: int)

@export var accept_local_input: bool = true
@export var is_versus_board: bool = false
@export var input_player_id: int = 0 # 0 = default (SP/vs CPU), 1 = P1 (local 2P), 2 = P2 (local 2P)
var pending_garbage: int = 0
var _garbage_cascading: bool = false
var _cpu_soft_drop: bool = false
var capsule_rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Board grid indexed as grid[row][col].
## Each cell is a Dictionary: {kind, color, pair_id}.
var grid: Array = []
var next_pair_id: int = 1

var state: GameConstants.State = GameConstants.State.READY
var level: int = 1
var score: int = 0
var level_start_score: int = 0
const RISING_DROP_INTERVAL: int = 10
var drops_until_rise: int = RISING_DROP_INTERVAL
const DIVIDE_DROP_INTERVAL: int = 7
var drops_until_divide: int = DIVIDE_DROP_INTERVAL
var _rising_first_throw: bool = true
var chain_count: int = 0
var fever: float = 0.0 # 0.0 to 100.0
var viruses_left: int = 0
var active_strains: Array[Dictionary] = []
var eradicated_colors: Array[bool] = [false, false, false]
var debug_slow_fall: bool = false
var debug_spin_case: String = ""

## Active falling capsule.
var cap_col: int = GameConstants.SPAWN_COL
var cap_row: int = GameConstants.SPAWN_ROW
var cap_rot: int = 0 # 0=right(A-B), 1=down(A top, B bottom), 2=left(B-A), 3=up(B top, A bottom)
var visual_rot_angle: float = 0.0
var cap_color_a: int = 0
var cap_color_b: int = 1
var cap_color_c: int = 2
var cap_is_antibody: bool = false

## Next capsule colors.
var next_color_a: int = 0
var next_color_b: int = 1
var next_color_c: int = 2
var next_is_antibody: bool = false
var antibody_clearing: bool = false

## Throw animation state.
const THROW_DURATION: float = 0.62
var throw_timer: float = 0.0
var throw_from: Vector2 = Vector2.ZERO
var throw_apex: Vector2 = Vector2.ZERO
var throw_to: Vector2 = Vector2.ZERO
var pre_pause_state: GameConstants.State = GameConstants.State.FALLING

## Timers.
var fall_timer: float = 0.0
var lock_timer: float = 0.0
var lock_resets: int = 0
var lowest_cap_row: int = 0
var last_wall_kick_x: int = 0
var rot_pivot_right: bool = false
var state_timer: float = 0.0
var overflow_fill_timer: float = 0.0
var overflow_redraw_timer: float = 0.0
var overflow_filled: bool = false
var anim_time: float = 0.0

## Horizontal repeat (DAS/ARR).
const STICK_PRESS_THRESHOLD: float = 0.62
const STICK_RELEASE_THRESHOLD: float = 0.38
var move_dir: int = 0
var _stick_move_dir: int = 0
var das_timer: float = 0.0
var arr_timer: float = 0.0

## Active clear list & visual effects.
var clearing_cells: Array[Vector2i] = []
var last_match_lines: int = 0
var predicted_panic_cells: Dictionary = {}
var _panic_dirty: bool = true
var _panic_state: int = -1
var _panic_col: int = -999
var _panic_row: int = -999
var _panic_rot: int = -1
var _panic_antibody: bool = false
var _panic_pair_id: int = -1
var _panic_color_a: int = -1
var _panic_color_b: int = -1
var _panic_viruses_left: int = -1
var particles: Array[Dictionary] = []
var delayed_pops: Array[Dictionary] = []
var popups: Array[Dictionary] = []
var action_lines: Array[Dictionary] = []
var shake_strength: float = 0.0

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Layout cache.
const PADDING: float = 28.0
const NECK_HEIGHT: float = 34.0
var _bottle_glow_style: StyleBoxFlat
var _bottle_body_style: StyleBoxFlat

## Pre-baked per-level virus flipbook atlas (3 active strains x 48 frames in one persistent 864x864 SubViewport).
## Uses hardware MSAA + direct GPU draw_texture_rect_region() with zero glReadPixels stalls or CPU Lanczos resizes.
const VIRUS_ATLAS_BAKE_CELL: int = 96
const VIRUS_ATLAS_FRAMES: int = 48
const VIRUS_ATLAS_COLS: int = 12
const VIRUS_ATLAS_ROWS_PER_COLOR: int = 4
const VIRUS_ATLAS_DRAW_R: float = 27.0
var _virus_flipbook_ready: bool = false
var _virus_flipbook_sig: String = ""
var _virus_bake_vp: SubViewport = null
var _virus_bake_drawer: VirusFlipbookDrawer = null
var _virus_atlas_tex: ViewportTexture = null

class VirusFlipbookDrawer extends Node2D:
	var strains: Array[Dictionary] = []
	func _draw() -> void:
		for c_idx in range(strains.size()):
			var s: Dictionary = strains[c_idx]
			var shape: int = int(s["shape"])
			var variant: int = int(s.get("variant", 0))
			var col: Color = GameConstants.COLORS[c_idx]
			var dark: Color = GameConstants.COLORS_DARK[c_idx]
			var light: Color = GameConstants.COLORS_LIGHT[c_idx]
			var base_row: int = c_idx * VIRUS_ATLAS_ROWS_PER_COLOR
			for f in range(VIRUS_ATLAS_FRAMES):
				var phase: float = float(f) * (TAU / float(VIRUS_ATLAS_FRAMES))
				var flare: float = 1.0 + sin(phase) * 0.05
				var gx: int = f % VIRUS_ATLAS_COLS
				var gy: int = base_row + int(f / VIRUS_ATLAS_COLS)
				var cx: float = (float(gx) + 0.5) * float(VIRUS_ATLAS_BAKE_CELL)
				var cy: float = (float(gy) + 0.5) * float(VIRUS_ATLAS_BAKE_CELL)
				Strains.draw_shape(self, Vector2(cx, cy), VIRUS_ATLAS_DRAW_R, col, dark, light, shape, phase, flare, 0, true, variant)

func _ready() -> void:
	_bottle_glow_style = StyleBoxFlat.new()
	_bottle_glow_style.set_corner_radius_all(34)
	_bottle_body_style = StyleBoxFlat.new()
	_bottle_body_style.bg_color = Color(0.11, 0.09, 0.20, 0.96)
	_bottle_body_style.set_corner_radius_all(26)
	rng.randomize()
	var total_w: float = GameConstants.COLS * GameConstants.CELL_SIZE + PADDING * 2.0
	var total_h: float = GameConstants.ROWS * GameConstants.CELL_SIZE + PADDING * 2.0 + NECK_HEIGHT
	custom_minimum_size = Vector2(total_w, total_h)
	size = custom_minimum_size
	_init_empty_grid()
	_roll_next_capsule()
	_set_state(GameConstants.State.READY)
	queue_redraw()


func start_new_game(start_level: int = 1, keep_strains: bool = false, starting_score: int = 0) -> void:
	debug_slow_fall = false
	debug_spin_case = ""
	pending_garbage = 0
	_garbage_cascading = false
	_cpu_soft_drop = false
	level = clampi(start_level, 1, 20)
	level_start_score = maxi(0, starting_score)
	score = level_start_score
	fever = 0.0
	chain_count = 0
	particles.clear()
	delayed_pops.clear()
	popups.clear()
	action_lines.clear()
	clearing_cells.clear()
	_setup_level(level, keep_strains)


func start_versus_round(target_level: int, match_seed: int, starting_score: int = 0) -> void:
	is_versus_board = true
	pending_garbage = 0
	_garbage_cascading = false
	_cpu_soft_drop = false
	move_dir = 0
	_stick_move_dir = 0
	das_timer = 0.0
	arr_timer = 0.0
	rng.seed = match_seed
	capsule_rng.seed = match_seed + 1013
	garbage_changed.emit(0)
	start_new_game(target_level, false, starting_score)


func start_next_level() -> void:
	debug_slow_fall = false
	debug_spin_case = ""
	level_start_score = score
	level = mini(20, level + 1)
	chain_count = 0
	clearing_cells.clear()
	_setup_level(level, false)


func toggle_pause() -> void:
	if state == GameConstants.State.PAUSED:
		_set_state(pre_pause_state)
	elif state == GameConstants.State.THROWING or state == GameConstants.State.FALLING or state == GameConstants.State.CLEARING or state == GameConstants.State.CASCADING:
		pre_pause_state = state
		_set_state(GameConstants.State.PAUSED)


func _setup_level(target_level: int, keep_strains: bool = false) -> void:
	_init_empty_grid()
	next_pair_id = 1
	fever = 0.0
	eradicated_colors.resize(GameConstants.get_active_color_count())
	eradicated_colors.fill(false)
	cap_is_antibody = false
	next_is_antibody = false
	antibody_clearing = false
	drops_until_rise = RISING_DROP_INTERVAL
	drops_until_divide = DIVIDE_DROP_INTERVAL
	_rising_first_throw = true
	next_antibody_changed.emit(false)
	if not keep_strains or active_strains.is_empty():
		var note: Dictionary = MicroFacts.get_note_for_level(target_level)
		var featured_idx: int = int(note.get("strain", -1))
		active_strains = Strains.roll_roster(rng, featured_idx, GameConstants.get_active_color_count())
		if GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE and active_strains.size() >= 3:
			var statuses: Array[int] = [1, 2, 3]
			for si in range(statuses.size() - 1, 0, -1):
				var sj: int = rng.randi_range(0, si)
				var stmp: int = statuses[si]
				statuses[si] = statuses[sj]
				statuses[sj] = stmp
			for ci in range(3):
				active_strains[ci]["status"] = statuses[ci]
	strains_changed.emit(active_strains)
	_generate_viruses(target_level)
	_roll_next_capsule()
	_spawn_capsule()
	_emit_stats()
	if not is_versus_board or accept_local_input:
		MenuSfx.play_level_start()
	level_started.emit(target_level)
	queue_redraw()


func _init_empty_grid() -> void:
	grid.clear()
	for r in range(GameConstants.ROWS):
		var row: Array = []
		for c in range(GameConstants.COLS):
			row.append(_make_empty_cell())
		grid.append(row)


func _make_empty_cell() -> Dictionary:
	return {
		"kind": GameConstants.CellKind.EMPTY,
		"color": -1,
		"pair_id": 0,
	}


func _generate_viruses(target_level: int) -> void:
	var target_count: int = GameConstants.get_virus_count(target_level)
	var num_colors: int = GameConstants.get_active_color_count()
	# Keep top rows clear; viruses sit lower on early levels and climb gradually.
	var max_height: int = mini(11, 7 + int((target_level - 1) / 4.0))
	if GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_OVERDOSE or GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP or GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE:
		max_height = mini(10, 6 + int((target_level - 1) / 4.0))
	elif GameConstants.run_mode == GameConstants.RunMode.RISING_CULTURE or GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		max_height = mini(8, 5 + int((target_level - 1) / 5.0))
	var min_row: int = GameConstants.ROWS - max_height
	var placed: int = 0
	var attempts: int = 0

	while placed < target_count and attempts < target_count * 40:
		attempts += 1
		var r: int = rng.randi_range(min_row, GameConstants.ROWS - 1)
		var c: int = rng.randi_range(0, GameConstants.COLS - 1)
		if grid[r][c]["kind"] != GameConstants.CellKind.EMPTY:
			continue

		var color: int = placed % num_colors
		if _would_create_run(r, c, color, 3):
			# Try the other active colors before skipping this spot.
			var found: bool = false
			for offset in range(1, num_colors):
				var alt: int = (color + offset) % num_colors
				if not _would_create_run(r, c, alt, 3):
					color = alt
					found = true
					break
			if not found:
				continue

		var v_status: int = _get_strain_status(color) if GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE else 0
		grid[r][c] = {
			"kind": GameConstants.CellKind.VIRUS,
			"color": color,
			"pair_id": 0,
			"status": v_status,
			"armor": 1 if v_status == 1 else 0,
		}
		placed += 1

	viruses_left = placed


func _push_rising_row() -> bool:
	for c in range(GameConstants.COLS):
		if grid[0][c]["kind"] != GameConstants.CellKind.EMPTY:
			_set_state(GameConstants.State.GAME_OVER)
			return false

	for r in range(1, GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			grid[r - 1][c] = grid[r][c]

	var bottom_r: int = GameConstants.ROWS - 1
	var cols_order: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
	for i in range(cols_order.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = cols_order[i]
		cols_order[i] = cols_order[j]
		cols_order[j] = tmp
	var gap_count: int = rng.randi_range(4, 5)
	var gap_set: Dictionary = {}
	for gi in range(gap_count):
		gap_set[cols_order[gi]] = true

	var live_colors: Array[int] = []
	for ci in range(GameConstants.get_active_color_count()):
		if ci < eradicated_colors.size() and not eradicated_colors[ci]:
			live_colors.append(ci)
	if live_colors.is_empty():
		return true

	for c in range(GameConstants.COLS):
		if gap_set.has(c):
			grid[bottom_r][c] = _make_empty_cell()
			continue
		var start_idx: int = rng.randi_range(0, live_colors.size() - 1)
		var chosen: int = -1
		for offset in range(live_colors.size()):
			var candidate: int = live_colors[(start_idx + offset) % live_colors.size()]
			if not _would_create_run(bottom_r, c, candidate, 3):
				chosen = candidate
				break
		if chosen < 0:
			grid[bottom_r][c] = _make_empty_cell()
			continue
		grid[bottom_r][c] = {
			"kind": GameConstants.CellKind.VIRUS,
			"color": chosen,
			"pair_id": 0,
		}
		viruses_left += 1

	_panic_dirty = true
	MenuSfx.play_lock()
	shake_strength = maxf(shake_strength, 4.5)
	var o: Vector2 = _board_origin()
	popups.append({
		"pos": o + Vector2(GameConstants.COLS * GameConstants.CELL_SIZE * 0.5, (GameConstants.ROWS - 1) * GameConstants.CELL_SIZE),
		"text": "TIDE RISES!",
		"life": 0.95,
		"max_life": 0.95,
		"color": Color(1.0, 0.52, 0.46),
	})
	_emit_stats()
	queue_redraw()
	return true


func _would_create_run(r: int, c: int, color: int, run_len: int) -> bool:
	if GameConstants.run_mode == GameConstants.RunMode.CLUSTER_PURGE:
		# Prevent pre-matched or near-matched 4-connected clusters on spawn.
		var visited: Dictionary = {Vector2i(c, r): true}
		var queue: Array[Vector2i] = [Vector2i(c, r)]
		var head: int = 0
		while head < queue.size():
			var cur: Vector2i = queue[head]
			head += 1
			for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nb: Vector2i = cur + dir
				if _is_inside(nb.x, nb.y) and not visited.has(nb) and grid[nb.y][nb.x]["color"] == color:
					visited[nb] = true
					queue.append(nb)
					if visited.size() >= run_len:
						return true
		return false

	# Horizontal check
	var count_h: int = 1
	var cc: int = c - 1
	while cc >= 0 and grid[r][cc]["color"] == color:
		count_h += 1
		cc -= 1
	cc = c + 1
	while cc < GameConstants.COLS and grid[r][cc]["color"] == color:
		count_h += 1
		cc += 1
	if count_h >= run_len:
		return true

	# Vertical check
	var count_v: int = 1
	var rr: int = r - 1
	while rr >= 0 and grid[rr][c]["color"] == color:
		count_v += 1
		rr -= 1
	rr = r + 1
	while rr < GameConstants.ROWS and grid[rr][c]["color"] == color:
		count_v += 1
		rr += 1
	return count_v >= run_len


func _pick_live_color(use_rng: RandomNumberGenerator = null) -> int:
	var r_src: RandomNumberGenerator = use_rng if use_rng != null else rng
	var num_colors: int = GameConstants.get_active_color_count()
	var live: Array[int] = []
	for c in range(num_colors):
		if c < eradicated_colors.size() and not eradicated_colors[c]:
			live.append(c)
	if live.is_empty():
		return r_src.randi_range(0, num_colors - 1)
	return live[r_src.randi_range(0, live.size() - 1)]


func _roll_next_capsule() -> void:
	var r_src: RandomNumberGenerator = capsule_rng if is_versus_board else rng
	next_color_a = _pick_live_color(r_src)
	next_color_b = _pick_live_color(r_src)
	if GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		if r_src.randi_range(0, 1) == 0:
			next_color_c = next_color_b
		else:
			next_color_c = next_color_b
			next_color_b = next_color_a
	else:
		next_color_c = _pick_live_color(r_src)
	next_capsule_changed.emit(next_color_a, next_color_b, next_color_c)
	next_antibody_changed.emit(next_is_antibody)


func _get_strain_status(color_idx: int) -> int:
	if color_idx >= 0 and color_idx < active_strains.size():
		return int(active_strains[color_idx].get("status", 0))
	return 0


func _trigger_dividing_mitosis() -> void:
	var candidates: Array[Dictionary] = []
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for r in range(2, GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] != GameConstants.CellKind.VIRUS:
				continue
			var col: int = int(cell["color"])
			if _get_strain_status(col) != 2:
				continue
			var empty_nbs: Array[Vector2i] = []
			for d in dirs:
				var nb: Vector2i = Vector2i(c, r) + d
				if nb.x >= 0 and nb.x < GameConstants.COLS and nb.y >= 2 and nb.y < GameConstants.ROWS:
					if grid[nb.y][nb.x]["kind"] == GameConstants.CellKind.EMPTY:
						empty_nbs.append(nb)
			if not empty_nbs.is_empty():
				candidates.append({"color": col, "nbs": empty_nbs})
	if candidates.is_empty():
		return
	var pick: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	var nbs: Array = pick["nbs"]
	var target: Vector2i = nbs[rng.randi_range(0, nbs.size() - 1)]
	var v_col: int = int(pick["color"])
	grid[target.y][target.x] = {
		"kind": GameConstants.CellKind.VIRUS,
		"color": v_col,
		"pair_id": 0,
		"status": 2,
		"armor": 0,
	}
	viruses_left += 1
	_panic_dirty = true
	MenuSfx.play_lock()
	popups.append({
		"pos": _cell_center(target.x, target.y),
		"text": "MITOSIS!",
		"life": 0.95,
		"max_life": 0.95,
		"color": Color(0.55, 0.98, 0.58),
	})
	_emit_stats()


func receive_garbage(amount: int) -> void:
	if amount <= 0:
		return
	pending_garbage = mini(8, pending_garbage + amount)
	garbage_changed.emit(pending_garbage)


func _apply_pending_garbage() -> bool:
	if pending_garbage <= 0:
		return true
	var drop_count: int = mini(pending_garbage, 4)
	pending_garbage -= drop_count
	garbage_changed.emit(pending_garbage)
	var cols_order: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
	for i in range(cols_order.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = cols_order[i]
		cols_order[i] = cols_order[j]
		cols_order[j] = tmp
	var overflowed: bool = false
	for i in range(drop_count):
		var col: int = cols_order[i]
		if grid[0][col]["kind"] != GameConstants.CellKind.EMPTY:
			overflowed = true
			continue
		var g_col: int = _pick_live_color()
		grid[0][col] = {
			"kind": GameConstants.CellKind.SINGLE,
			"color": g_col,
			"pair_id": 0,
		}
	popups.append({
		"pos": _board_origin() + Vector2(GameConstants.COLS * GameConstants.CELL_SIZE * 0.5, GameConstants.ROWS * GameConstants.CELL_SIZE * 0.16),
		"text": "GARBAGE x%d!" % drop_count,
		"life": 0.9,
		"max_life": 0.9,
		"color": Color(1.0, 0.45, 0.52),
	})
	_panic_dirty = true
	if overflowed:
		MenuSfx.play_lock()
		shake_strength = maxf(shake_strength, 4.0)
		_set_state(GameConstants.State.GAME_OVER)
		return false
	_garbage_cascading = true
	state_timer = 0.0
	_set_state(GameConstants.State.CASCADING)
	return false


func _spawn_capsule() -> void:
	if is_versus_board and pending_garbage > 0:
		if not _apply_pending_garbage():
			return
	if GameConstants.run_mode == GameConstants.RunMode.RISING_CULTURE:
		if _rising_first_throw:
			_rising_first_throw = false
		else:
			drops_until_rise -= 1
			if drops_until_rise <= 0:
				drops_until_rise = RISING_DROP_INTERVAL
				if not _push_rising_row():
					return
			_emit_stats()
	elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE:
		if _rising_first_throw:
			_rising_first_throw = false
		else:
			drops_until_divide -= 1
			if drops_until_divide <= 0:
				drops_until_divide = DIVIDE_DROP_INTERVAL
				_trigger_dividing_mitosis()

	cap_color_a = next_color_a
	cap_color_b = next_color_b
	cap_color_c = next_color_c
	cap_is_antibody = next_is_antibody
	next_is_antibody = false
	cap_col = GameConstants.SPAWN_COL
	cap_row = GameConstants.SPAWN_ROW
	cap_rot = 0
	visual_rot_angle = 0.0
	fall_timer = 0.0
	lock_timer = 0.0
	lock_resets = 0
	lowest_cap_row = cap_row
	last_wall_kick_x = 0
	rot_pivot_right = false
	chain_count = 0
	_roll_next_capsule()

	if not _can_place(cap_col, cap_row, cap_rot):
		_set_state(GameConstants.State.GAME_OVER)
		return

	# Stage 1: launch high off the top of the screen from the lower-right behind the UI.
	# Stage 2: drop straight down into the center of the bottle neck (never clipping through the rim).
	var p0: Vector2 = _cell_center(cap_col, cap_row)
	var p1: Vector2 = p0
	if not cap_is_antibody:
		p1 = _cell_center(cap_col + 1, cap_row + 1) if GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES else _cell_center(cap_col + 1, cap_row)
	throw_to = (p0 + p1) * 0.5
	var vp_size: Vector2 = get_viewport_rect().size
	var board_global: Vector2 = global_position
	var local_start: Vector2 = Vector2(vp_size.x - 36.0, vp_size.y - 24.0)
	var local_apex: Vector2 = Vector2((board_global + throw_to).x, -120.0)
	throw_from = local_start - board_global
	throw_apex = local_apex - board_global
	throw_timer = 0.0
	_set_state(GameConstants.State.THROWING)


func _get_capsule_offsets(rot: int) -> Array[Vector2i]:
	if GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		match rot % 4:
			0:
				return [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]
			1:
				return [Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1)]
			2:
				return [Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0)]
			3:
				return [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]
	match rot % 4:
		0:
			return [Vector2i(0, 0), Vector2i(1, 0)]
		1:
			return [Vector2i(0, 0), Vector2i(0, 1)]
		2:
			return [Vector2i(1, 0), Vector2i(0, 0)]
		3:
			return [Vector2i(0, 1), Vector2i(0, 0)]
	return [Vector2i(0, 0), Vector2i(1, 0)]


func _get_capsule_cells(col: int, row: int, rot: int) -> Array[Vector2i]:
	if cap_is_antibody:
		return [Vector2i(col, row)]
	var offsets: Array[Vector2i] = _get_capsule_offsets(rot)
	var out: Array[Vector2i] = []
	for off in offsets:
		out.append(Vector2i(col + off.x, row + off.y))
	return out


func _is_inside(col: int, row: int) -> bool:
	return col >= 0 and col < GameConstants.COLS and row >= 0 and row < GameConstants.ROWS


func _is_neck_cell(col: int, row: int) -> bool:
	return row == -1 and (col == GameConstants.SPAWN_COL or col == GameConstants.SPAWN_COL + 1)


func _can_place(col: int, row: int, rot: int) -> bool:
	var cells: Array[Vector2i] = _get_capsule_cells(col, row, rot)
	for cell in cells:
		if _is_neck_cell(cell.x, cell.y):
			continue
		if not _is_inside(cell.x, cell.y):
			return false
		if grid[cell.y][cell.x]["kind"] != GameConstants.CellKind.EMPTY:
			return false
	return true


func _process(delta: float) -> void:
	anim_time += delta
	_update_fx(delta)

	if state == GameConstants.State.PAUSED:
		return

	# Gentle fever cooling outside active clears.
	if fever > 0.0 and state == GameConstants.State.FALLING:
		fever = maxf(0.0, fever - delta * 1.2)
		_emit_stats()

	match state:
		GameConstants.State.GAME_OVER:
			_process_overflow_fill(delta)
		GameConstants.State.THROWING:
			throw_timer += delta
			if throw_timer >= THROW_DURATION:
				_set_state(GameConstants.State.FALLING)
		GameConstants.State.FALLING:
			_process_falling(delta)
			var target_angle: float = float(cap_rot) * (PI * 0.5)
			var diff: float = wrapf(target_angle - visual_rot_angle, -PI, PI)
			visual_rot_angle += diff * clampf(delta * 34.0, 0.0, 1.0)
			if absf(diff) < 0.01:
				visual_rot_angle = target_angle
		GameConstants.State.CLEARING:
			state_timer += delta
			if state_timer >= GameConstants.CLEAR_DURATION:
				_finish_clear()
		GameConstants.State.CASCADING:
			state_timer += delta
			var cascade_step: float = 0.045 if _garbage_cascading else GameConstants.CASCADE_INTERVAL
			if state_timer >= cascade_step:
				state_timer = 0.0
				_step_cascade()

	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not accept_local_input:
		return
	if event.is_action_pressed("pause"):
		if is_versus_board:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()
		return

	# Always process horizontal releases & stick returns even outside FALLING so a
	# key/stick released during THROWING/CLEARING/CASCADING/PAUSED never gets stuck.
	if event is InputEventJoypadMotion:
		var jm: InputEventJoypadMotion = event as InputEventJoypadMotion
		if input_player_id != 0 and jm.device != _get_player_joypad_id():
			return
		if jm.axis == JOY_AXIS_LEFT_X:
			var ax: float = jm.axis_value
			var next_stick: int = _stick_move_dir
			if ax <= -STICK_PRESS_THRESHOLD:
				next_stick = -1
			elif ax >= STICK_PRESS_THRESHOLD:
				next_stick = 1
			elif _stick_move_dir == -1 and ax > -STICK_RELEASE_THRESHOLD:
				next_stick = 0
			elif _stick_move_dir == 1 and ax < STICK_RELEASE_THRESHOLD:
				next_stick = 0
			if next_stick != _stick_move_dir:
				_stick_move_dir = next_stick
				if state == GameConstants.State.FALLING:
					if _stick_move_dir != 0:
						_set_move_dir(_stick_move_dir)
					elif move_dir != 0:
						move_dir = 0
						das_timer = 0.0
						arr_timer = 0.0
				elif _stick_move_dir == 0:
					move_dir = 0
					das_timer = 0.0
					arr_timer = 0.0
			get_viewport().set_input_as_handled()
			return

	if _is_player_event(event, "move_left", false) and move_dir == -1:
		move_dir = _stick_move_dir if _stick_move_dir != 0 else (1 if _is_player_action_held("move_right") else 0)
		das_timer = 0.0
		arr_timer = 0.0
	elif _is_player_event(event, "move_right", false) and move_dir == 1:
		move_dir = _stick_move_dir if _stick_move_dir != 0 else (-1 if _is_player_action_held("move_left") else 0)
		das_timer = 0.0
		arr_timer = 0.0

	if state != GameConstants.State.FALLING:
		return

	if _is_player_event(event, "move_left", true) and not event.is_echo():
		_set_move_dir(-1)
		get_viewport().set_input_as_handled()
	elif _is_player_event(event, "move_right", true) and not event.is_echo():
		_set_move_dir(1)
		get_viewport().set_input_as_handled()
	elif _is_player_event(event, "rotate_cw", true):
		_try_rotate(1)
		get_viewport().set_input_as_handled()
	elif _is_player_event(event, "rotate_ccw", true):
		_try_rotate(-1)
		get_viewport().set_input_as_handled()
	elif _is_player_event(event, "hard_drop", true):
		_hard_drop()
		get_viewport().set_input_as_handled()


func _get_player_joypad_id() -> int:
	var pads: Array[int] = Input.get_connected_joypads()
	if input_player_id == 1:
		return pads[0] if pads.size() >= 1 else -1
	elif input_player_id == 2:
		return pads[1] if pads.size() >= 2 else -1
	return -1


func _player_keys_for(action: String) -> Array[int]:
	var pads: Array[int] = Input.get_connected_joypads()
	if input_player_id == 1:
		if pads.size() == 1:
			return []
		match action:
			"move_left": return [KEY_A]
			"move_right": return [KEY_D]
			"soft_drop": return [KEY_S]
			"rotate_cw": return [KEY_W, KEY_E]
			"rotate_ccw": return [KEY_Q]
			"hard_drop": return [KEY_SPACE, KEY_F]
	elif input_player_id == 2:
		if pads.size() == 1:
			match action:
				"move_left": return [KEY_A, KEY_LEFT]
				"move_right": return [KEY_D, KEY_RIGHT]
				"soft_drop": return [KEY_S, KEY_DOWN]
				"rotate_cw": return [KEY_W, KEY_E, KEY_UP, KEY_X]
				"rotate_ccw": return [KEY_Q, KEY_Z, KEY_SLASH, KEY_SHIFT]
				"hard_drop": return [KEY_SPACE, KEY_F, KEY_ENTER, KEY_KP_ENTER]
		match action:
			"move_left": return [KEY_LEFT]
			"move_right": return [KEY_RIGHT]
			"soft_drop": return [KEY_DOWN]
			"rotate_cw": return [KEY_UP]
			"rotate_ccw": return [KEY_SLASH, KEY_SHIFT]
			"hard_drop": return [KEY_ENTER, KEY_KP_ENTER]
	return []


func _player_joy_buttons_for(action: String) -> Array[int]:
	match action:
		"move_left": return [JOY_BUTTON_DPAD_LEFT]
		"move_right": return [JOY_BUTTON_DPAD_RIGHT]
		"soft_drop": return [JOY_BUTTON_DPAD_DOWN]
		"hard_drop": return [JOY_BUTTON_DPAD_UP, JOY_BUTTON_Y]
		"rotate_cw": return [JOY_BUTTON_A, JOY_BUTTON_RIGHT_SHOULDER]
		"rotate_ccw": return [JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_LEFT_SHOULDER]
	return []


func _is_player_action_held(action: String) -> bool:
	if input_player_id == 0:
		return Input.is_action_pressed(action)
	for k in _player_keys_for(action):
		if Input.is_key_pressed(k):
			return true
	var pad_id: int = _get_player_joypad_id()
	if pad_id >= 0:
		for jb in _player_joy_buttons_for(action):
			if Input.is_joy_button_pressed(pad_id, jb):
				return true
		if action == "soft_drop" and Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_Y) > 0.55:
			return true
	return false


func _is_player_event(event: InputEvent, action: String, want_pressed: bool) -> bool:
	if input_player_id == 0:
		return event.is_action_pressed(action) if want_pressed else event.is_action_released(action)
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed != want_pressed:
			return false
		return ek.keycode in _player_keys_for(action)
	if event is InputEventJoypadButton:
		var ej: InputEventJoypadButton = event as InputEventJoypadButton
		if ej.pressed != want_pressed or ej.device != _get_player_joypad_id():
			return false
		return ej.button_index in _player_joy_buttons_for(action)
	return false


func _set_move_dir(dir: int) -> void:
	if move_dir != dir:
		move_dir = dir
		das_timer = 0.0
		arr_timer = 0.0
		if dir != 0:
			_try_move(dir, 0)


func _process_falling(delta: float) -> void:
	if accept_local_input:
		# Sanity check against currently held input so a dropped release event (e.g. window
		# focus loss or state transition) can never leave move_dir stuck at ARR speed.
		if move_dir == -1 and not _is_player_action_held("move_left") and _stick_move_dir != -1:
			move_dir = 0
			das_timer = 0.0
			arr_timer = 0.0
		elif move_dir == 1 and not _is_player_action_held("move_right") and _stick_move_dir != 1:
			move_dir = 0
			das_timer = 0.0
			arr_timer = 0.0

		# Handle horizontal hold (DAS/ARR).
		if move_dir != 0:
			das_timer += delta
			if das_timer >= GameConstants.DAS_DELAY:
				arr_timer += delta
				while arr_timer >= GameConstants.ARR_INTERVAL:
					arr_timer -= GameConstants.ARR_INTERVAL
					if not _try_move(move_dir, 0):
						break

	# Gravity / soft drop.
	var soft: bool = _is_player_action_held("soft_drop") if accept_local_input else _cpu_soft_drop
	var interval: float = GameConstants.SOFT_DROP_INTERVAL if soft else (1.8 if debug_slow_fall else GameConstants.get_fall_interval(level))
	# Graduated fever speedup: ramps smoothly from 1.0x at 0% up to ~1.92x speed at 100%!
	if not soft and not debug_slow_fall and fever > 0.0:
		var speed_factor: float = lerpf(1.0, 0.52, pow(fever / 100.0, 1.3))
		interval *= speed_factor

	if _can_place(cap_col, cap_row + 1, cap_rot):
		lock_timer = 0.0
		fall_timer += delta
		if fall_timer >= interval:
			fall_timer = 0.0
			cap_row += 1
			last_wall_kick_x = 0
			if cap_row > lowest_cap_row:
				lowest_cap_row = cap_row
				lock_resets = 0
			if soft:
				score += 1
				MenuSfx.play_move()
				_emit_stats()
	else:
		lock_timer += delta
		if lock_timer >= (0.06 if soft else GameConstants.LOCK_DELAY):
			_lock_capsule()


func _reset_lock_delay() -> void:
	if not _can_place(cap_col, cap_row + 1, cap_rot) and lock_resets < GameConstants.MAX_LOCK_RESETS:
		lock_timer = 0.0
		lock_resets += 1


func _try_move(dx: int, dy: int) -> bool:
	if _can_place(cap_col + dx, cap_row + dy, cap_rot):
		cap_col += dx
		cap_row += dy
		if dx != 0:
			last_wall_kick_x = 0
			MenuSfx.play_move()
			_reset_lock_delay()
		return true
	return false


func _try_rotate(dir: int) -> void:
	if cap_is_antibody:
		return
	var new_rot: int = (cap_rot + dir + 4) % 4
	var going_horiz: bool = (new_rot == 0 or new_rot == 2)
	var going_vert: bool = not going_horiz
	var kicks: Array[Vector2i] = []

	# Back-to-back rotation off a wall/pillar: prefer returning flush to the wall.
	if last_wall_kick_x != 0 and going_vert:
		kicks.append(Vector2i(-last_wall_kick_x, 0))

	if going_horiz:
		# Return cleanly to the same 2x2 box: if vertical was anchored on the right
		# column (CW), extend LEFT; if anchored on the left column (CCW), extend RIGHT.
		if rot_pivot_right:
			kicks.append_array([
				Vector2i(-1, 0),
				Vector2i(0, 0),
				Vector2i(-1, 1),
				Vector2i(0, 1),
			])
		else:
			kicks.append_array([
				Vector2i(0, 0),
				Vector2i(-1, 0),
				Vector2i(0, 1),
				Vector2i(-1, 1),
			])
	else:
		# Horizontal -> Vertical: mirror CCW (right column) and CW (left column),
		# with downward tuck on the preferred column before falling back to the other.
		if dir < 0:
			kicks.append_array([
				Vector2i(1, 0),
				Vector2i(1, 1),
				Vector2i(0, 0),
				Vector2i(0, 1),
			])
		else:
			kicks.append_array([
				Vector2i(0, 0),
				Vector2i(0, 1),
				Vector2i(1, 0),
				Vector2i(1, 1),
			])

	# Allow upward kick when resting on the floor, on a stack/surface, or under the bottle neck.
	var on_floor: bool = (cap_row >= GameConstants.ROWS - 1)
	if on_floor:
		kicks.append(Vector2i(0, -1))
	elif going_vert:
		# Horizontal -> Vertical: kick up 1 cell (into row -1 neck if at row 0, or onto the surface above).
		if dir < 0:
			kicks.append(Vector2i(1, -1))
			kicks.append(Vector2i(0, -1))
		else:
			kicks.append(Vector2i(0, -1))
			kicks.append(Vector2i(1, -1))
	elif going_horiz:
		# Also allow upward kick on a normal flat shelf if not tightly pinched between two walls.
		var left_wall: bool = not _is_inside(cap_col - 1, cap_row) or grid[cap_row][cap_col - 1]["kind"] != GameConstants.CellKind.EMPTY
		var right_wall: bool = not _is_inside(cap_col + 1, cap_row) or grid[cap_row][cap_col + 1]["kind"] != GameConstants.CellKind.EMPTY
		if not (left_wall and right_wall):
			kicks.append(Vector2i(0, -1))

	for kick in kicks:
		if _can_place(cap_col + kick.x, cap_row + kick.y, new_rot):
			cap_col += kick.x
			cap_row += kick.y
			cap_rot = new_rot
			rot_pivot_right = (kick.x > 0) if going_vert else false
			var forced_wall_kick: bool = (kick.x != kicks[0].x)
			last_wall_kick_x = kick.x if (going_horiz and forced_wall_kick) else 0
			if GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP:
				_cycle_capsule_colors(dir)
				_panic_dirty = true
			MenuSfx.play_rotate()
			_reset_lock_delay()
			return


func _cycle_capsule_colors(dir: int) -> void:
	var live: Array[int] = []
	for c in range(GameConstants.get_active_color_count()):
		if c < eradicated_colors.size() and not eradicated_colors[c]:
			live.append(c)
	if live.size() <= 1:
		return
	var step: int = 1 if dir > 0 else -1
	var idx_a: int = live.find(cap_color_a)
	if idx_a >= 0:
		cap_color_a = live[(idx_a + step + live.size()) % live.size()]
	var idx_b: int = live.find(cap_color_b)
	if idx_b >= 0:
		cap_color_b = live[(idx_b + step + live.size()) % live.size()]


func _hard_drop() -> void:
	var start_row: int = cap_row
	var dropped: int = 0
	while _can_place(cap_col, cap_row + 1, cap_rot):
		cap_row += 1
		dropped += 1
	if dropped > 0:
		score += dropped * 2
		shake_strength = maxf(shake_strength, 3.0)
		_spawn_drop_action_lines(start_row, cap_row)
	MenuSfx.play_hard_drop()
	_lock_capsule(true)


func _spawn_drop_action_lines(start_row: int, end_row: int) -> void:
	var start_cells: Array[Vector2i] = _get_capsule_cells(cap_col, start_row, cap_rot)
	var end_cells: Array[Vector2i] = _get_capsule_cells(cap_col, end_row, cap_rot)
	var colors: Array[int] = [cap_color_a, cap_color_b, cap_color_c]
	for i in range(start_cells.size()):
		var p_top: Vector2 = _cell_center(start_cells[i].x, start_cells[i].y)
		var p_bot: Vector2 = _cell_center(end_cells[i].x, end_cells[i].y)
		var col: Color = Color(1.0, 0.92, 0.55) if cap_is_antibody else GameConstants.COLORS_LIGHT[colors[i]]
		action_lines.append({
			"x": p_top.x,
			"y_top": p_top.y,
			"y_bot": p_bot.y,
			"width": GameConstants.CELL_SIZE * 0.78,
			"alpha": 0.42,
			"color": col,
			"life": 0.09,
			"max_life": 0.09,
		})


func _get_ghost_row() -> int:
	var r: int = cap_row
	while _can_place(cap_col, r + 1, cap_rot):
		r += 1
	return r


func _lock_capsule(from_hard_drop: bool = false) -> void:
	var cells: Array[Vector2i] = _get_capsule_cells(cap_col, cap_row, cap_rot)
	if cap_is_antibody:
		cap_is_antibody = false
		if not from_hard_drop:
			MenuSfx.play_lock()
		_trigger_antibody(cells)
		return

	var pid: int = next_pair_id
	next_pair_id += 1
	var overflowed_neck: bool = false

	var colors: Array[int] = [cap_color_a, cap_color_b, cap_color_c]
	for i in range(cells.size()):
		var pos: Vector2i = cells[i]
		if pos.y < 0:
			overflowed_neck = true
			continue
		var c_idx: int = colors[i]
		grid[pos.y][pos.x] = {
			"kind": GameConstants.CellKind.HALF,
			"color": c_idx,
			"pair_id": pid,
		}

	if not from_hard_drop:
		MenuSfx.play_lock()
	_emit_stats()

	if overflowed_neck:
		var matched: Array[Vector2i] = _find_matches()
		if matched.is_empty():
			# Locked sticking into the bottle neck with no clear -> instant Game Over!
			_set_state(GameConstants.State.GAME_OVER)
			return
		chain_count += 1
		clearing_cells = matched
		state_timer = 0.0
		_set_state(GameConstants.State.CLEARING)
		MenuSfx.play_match(chain_count)
		shake_strength = maxf(shake_strength, 4.0 + float(chain_count) * 1.8)
		return

	_check_matches_or_spawn()


func _get_antibody_target_color(cells: Array[Vector2i]) -> int:
	# Deterministic priority: vertical (down, then up), then left, then right.
	var dirs: Array[Vector2i] = [
		Vector2i(0, 1),
		Vector2i(0, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
	]
	for pos in cells:
		for d in dirs:
			var np: Vector2i = pos + d
			if _is_inside(np.x, np.y):
				var nc: int = int(grid[np.y][np.x]["color"])
				if nc >= 0 and nc < GameConstants.COLORS.size():
					return nc
	return -1


func _trigger_antibody(cells: Array[Vector2i]) -> void:
	var target_color: int = _get_antibody_target_color(cells)

	# Pop the antibody orb itself.
	for pos in cells:
		_spawn_pop_particles(_cell_center(pos.x, pos.y), maxi(0, target_color), true)

	fever = 0.0
	if target_color < 0:
		# Whiffed! Touched no color, so it fizzles harmlessly.
		MenuSfx.play_back()
		popups.append({
			"pos": _cell_center(cells[0].x, cells[0].y),
			"text": "WHIFF!",
			"life": 0.95,
			"max_life": 0.95,
			"color": Color(0.82, 0.86, 0.96),
		})
		_emit_stats()
		_spawn_capsule()
		return

	# Collect EVERY cell of target_color across the entire bottle!
	var targets: Array[Vector2i] = []
	var is_immune_strain: bool = (GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE and _get_strain_status(target_color) == 3)
	var skipped_immune: bool = false
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["color"] == target_color:
				if is_immune_strain and cell["kind"] == GameConstants.CellKind.VIRUS:
					skipped_immune = true
					continue
				targets.append(Vector2i(c, r))

	if skipped_immune:
		popups.append({
			"pos": _cell_center(cells[0].x, cells[0].y),
			"text": "IMMUNE!",
			"life": 1.05,
			"max_life": 1.05,
			"color": Color(1.0, 0.52, 0.88),
		})

	if targets.is_empty():
		MenuSfx.play_back()
		_emit_stats()
		_spawn_capsule()
		return

	chain_count += 1
	antibody_clearing = true
	clearing_cells = targets
	state_timer = 0.0
	_set_state(GameConstants.State.CLEARING)
	shake_strength = maxf(shake_strength, 9.0)
	MenuSfx.play_antibody_ready()
	popups.append({
		"pos": _board_origin() + Vector2(GameConstants.COLS * GameConstants.CELL_SIZE * 0.5, GameConstants.ROWS * GameConstants.CELL_SIZE * 0.38),
		"text": "ANTIBODY CLEAR!",
		"life": 1.15,
		"max_life": 1.15,
		"color": Color(1.0, 0.94, 0.52),
	})
	_emit_stats()


func _count_viruses_by_color() -> Array[int]:
	var num_colors: int = GameConstants.get_active_color_count()
	var counts: Array[int] = []
	counts.resize(num_colors)
	counts.fill(0)
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.VIRUS:
				var col: int = int(cell["color"])
				if col >= 0 and col < num_colors:
					counts[col] += 1
	return counts


func _check_eradicated_strains() -> void:
	var counts: Array[int] = _count_viruses_by_color()
	for c in range(GameConstants.get_active_color_count()):
		if c < eradicated_colors.size() and counts[c] == 0 and not eradicated_colors[c]:
			eradicated_colors[c] = true
			_clear_color_pills_from_board(c)
			if not next_is_antibody and (next_color_a == c or next_color_b == c or next_color_c == c):
				if next_color_a == c:
					next_color_a = _pick_live_color()
				if next_color_b == c:
					next_color_b = _pick_live_color()
				if next_color_c == c:
					next_color_c = _pick_live_color()
				next_capsule_changed.emit(next_color_a, next_color_b, next_color_c)
			strain_eradicated.emit(c)
			MenuSfx.play_strain_eradicated()
			shake_strength = maxf(shake_strength, 10.0)


func _clear_color_pills_from_board(color_idx: int) -> void:
	var detached_pairs: Dictionary = {}
	for r in range(GameConstants.ROWS):
		for col in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][col]
			var kind: int = int(cell["kind"])
			if (kind == GameConstants.CellKind.HALF or kind == GameConstants.CellKind.SINGLE) and int(cell["color"]) == color_idx:
				if kind == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
					detached_pairs[int(cell["pair_id"])] = true
				grid[r][col] = _make_empty_cell()
				_spawn_pop_particles(_cell_center(col, r), color_idx, false)
	if not detached_pairs.is_empty():
		for r in range(GameConstants.ROWS):
			for col in range(GameConstants.COLS):
				var cell: Dictionary = grid[r][col]
				if cell["kind"] == GameConstants.CellKind.HALF and detached_pairs.has(int(cell["pair_id"])):
					grid[r][col] = {"kind": GameConstants.CellKind.SINGLE, "color": cell["color"], "pair_id": 0}


func _check_matches_or_spawn() -> void:
	var matched: Array[Vector2i] = _find_matches()
	if matched.size() > 0:
		chain_count += 1
		clearing_cells = matched
		state_timer = 0.0
		_set_state(GameConstants.State.CLEARING)
		MenuSfx.play_match(chain_count)
		shake_strength = maxf(shake_strength, 4.0 + float(chain_count) * 1.8)
	else:
		if viruses_left <= 0:
			_set_state(GameConstants.State.STAGE_CLEAR)
		else:
			_spawn_capsule()


func _find_matches() -> Array[Vector2i]:
	var marked: Dictionary = {}
	var lines_found: int = 0

	if GameConstants.run_mode == GameConstants.RunMode.CLUSTER_PURGE:
		var visited: Dictionary = {}
		for r in range(GameConstants.ROWS):
			for c in range(GameConstants.COLS):
				var start := Vector2i(c, r)
				if visited.has(start):
					continue
				var color: int = grid[r][c]["color"]
				if color < 0:
					continue
				visited[start] = true
				var cluster: Array[Vector2i] = [start]
				var head: int = 0
				while head < cluster.size():
					var cur: Vector2i = cluster[head]
					head += 1
					for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var nb: Vector2i = cur + dir
						if _is_inside(nb.x, nb.y) and not visited.has(nb) and grid[nb.y][nb.x]["color"] == color:
							visited[nb] = true
							cluster.append(nb)
				if cluster.size() >= 4:
					lines_found += 1
					for pos in cluster:
						marked[pos] = true
		last_match_lines = lines_found
		var cluster_result: Array[Vector2i] = []
		for pos in marked.keys():
			cluster_result.append(pos)
		return cluster_result

	# Horizontal runs of 4+.
	for r in range(GameConstants.ROWS):
		var c: int = 0
		while c < GameConstants.COLS:
			var color: int = grid[r][c]["color"]
			if color < 0:
				c += 1
				continue
			var end_c: int = c + 1
			while end_c < GameConstants.COLS and grid[r][end_c]["color"] == color:
				end_c += 1
			if end_c - c >= 4:
				lines_found += 1
				for k in range(c, end_c):
					marked[Vector2i(k, r)] = true
			c = end_c

	# Vertical runs of 4+.
	for c in range(GameConstants.COLS):
		var r: int = 0
		while r < GameConstants.ROWS:
			var color: int = grid[r][c]["color"]
			if color < 0:
				r += 1
				continue
			var end_r: int = r + 1
			while end_r < GameConstants.ROWS and grid[end_r][c]["color"] == color:
				end_r += 1
			if end_r - r >= 4:
				lines_found += 1
				for k in range(r, end_r):
					marked[Vector2i(c, k)] = true
			r = end_r

	last_match_lines = lines_found
	var result: Array[Vector2i] = []
	for pos in marked.keys():
		result.append(pos)
	return result


func _finish_clear() -> void:
	var cleared_viruses: int = 0
	var cleared_pair_ids: Dictionary = {}
	var popup_center: Vector2 = Vector2.ZERO

	# Sort matched cells top-to-bottom, left-to-right for staggered bubble pops!
	var sorted_cells: Array[Vector2i] = clearing_cells.duplicate()
	sorted_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y != b.y:
			return a.y < b.y
		return a.x < b.x
	)

	var pop_idx: int = 0
	for pos in sorted_cells:
		var cell: Dictionary = grid[pos.y][pos.x]
		var color: int = cell["color"]
		var is_virus: bool = (cell["kind"] == GameConstants.CellKind.VIRUS)
		var world_p: Vector2 = _cell_center(pos.x, pos.y)
		if is_virus and int(cell.get("armor", 0)) > 0:
			cell["armor"] = 0
			_panic_dirty = true
			_spawn_pop_particles(world_p, color, false)
			MenuSfx.play_lock()
			popups.append({
				"pos": world_p,
				"text": "CRACKED!",
				"life": 0.85,
				"max_life": 0.85,
				"color": Color(0.84, 0.92, 1.0),
			})
			continue
		if is_virus:
			cleared_viruses += 1
		if cell["pair_id"] > 0:
			cleared_pair_ids[cell["pair_id"]] = true
		popup_center += world_p
		if pop_idx == 0:
			_spawn_pop_particles(world_p, color, is_virus)
			MenuSfx.play_bubble_pop(pop_idx, is_virus)
		else:
			delayed_pops.append({
				"delay": float(pop_idx) * 0.048,
				"pos": world_p,
				"color": color,
				"is_virus": is_virus,
				"step": pop_idx,
			})
		pop_idx += 1
		grid[pos.y][pos.x] = _make_empty_cell()

	# Break surviving halves of cleared pairs into standalone singles.
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.HALF and cleared_pair_ids.has(cell["pair_id"]):
				cell["kind"] = GameConstants.CellKind.SINGLE
				cell["pair_id"] = 0

	var fever_mult: int = 2 if fever >= 50.0 else 1
	var chain_mult: int = int(pow(2.0, float(chain_count - 1)))
	var points: int = clearing_cells.size() * GameConstants.MATCH_CELL_BONUS * chain_mult * fever_mult
	if cleared_viruses > 0:
		points += cleared_viruses * GameConstants.VIRUS_BASE_SCORE * chain_mult * fever_mult
		viruses_left = maxi(0, viruses_left - cleared_viruses)
		MenuSfx.play_virus_pop()

	var was_antibody_clear: bool = antibody_clearing
	var attack_lines: int = last_match_lines
	score += points
	if antibody_clearing:
		# Antibody clears never refill the Fever Meter — reset cleanly to 0!
		antibody_clearing = false
		fever = 0.0
	else:
		var fever_gain: float = 0.0
		if cleared_viruses > 0:
			fever_gain += float(cleared_viruses) * 10.5
		elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_OVERDOSE:
			# In 6-strain Antibody Overdose, even pill-only matches contribute toward an Antibody Orb.
			fever_gain += 18.0
		if chain_count >= 2:
			fever_gain += float(chain_count - 1) * 13.5
		if last_match_lines >= 2:
			fever_gain += float(last_match_lines - 1) * 12.0
		last_match_lines = 0
		if fever_gain > 0.0:
			# Scale Fever gain down gently with level's starting virus count so early levels
			# keep their crisp feel while late levels don't hand out 3-4 Antibody Orbs effortlessly.
			var start_viruses: float = float(GameConstants.get_virus_count(level))
			var fever_scale: float = clampf(sqrt(16.0 / maxf(start_viruses, 1.0)), 0.58, 1.0)
			if GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_OVERDOSE:
				fever_gain *= 2.0
				fever_scale = clampf(sqrt(20.0 / maxf(start_viruses, 1.0)), 0.72, 1.0)
			elif GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP:
				fever_gain *= 1.25
				fever_scale = clampf(sqrt(20.0 / maxf(start_viruses, 1.0)), 0.72, 1.0)
			fever_gain *= fever_scale
			var prev_fever: float = fever
			fever = minf(100.0, fever + fever_gain)
			if prev_fever < 100.0 and fever >= 100.0 and not next_is_antibody and not cap_is_antibody:
				next_is_antibody = true
				next_antibody_changed.emit(true)
				MenuSfx.play_antibody_ready()
				popups.append({
					"pos": _board_origin() + Vector2(GameConstants.COLS * GameConstants.CELL_SIZE * 0.5, GameConstants.ROWS * GameConstants.CELL_SIZE * 0.28),
					"text": "ANTIBODY NEXT!",
					"life": 1.15,
					"max_life": 1.15,
					"color": Color(1.0, 0.94, 0.52),
				})

	if is_versus_board and clearing_cells.size() > 0:
		var attack: int = 0
		if chain_count >= 2:
			attack += chain_count
		if attack_lines >= 2:
			attack += attack_lines - 1
		if was_antibody_clear:
			attack += clampi(int(clearing_cells.size() / 4), 2, 4)
		if attack > 0:
			attack_sent.emit(attack)
			popups.append({
				"pos": _board_origin() + Vector2(GameConstants.COLS * GameConstants.CELL_SIZE * 0.5, GameConstants.ROWS * GameConstants.CELL_SIZE * 0.20),
				"text": "ATTACK x%d!" % attack,
				"life": 0.95,
				"max_life": 0.95,
				"color": Color(0.45, 0.95, 1.0),
			})

	_check_eradicated_strains()

	if clearing_cells.size() > 0:
		popup_center /= float(clearing_cells.size())
		var label_text: String = "+%d" % points
		if chain_count > 1:
			label_text = "x%d CHAIN! +%d" % [chain_mult, points]
		popups.append({
			"pos": popup_center,
			"text": label_text,
			"life": 0.95,
			"max_life": 0.95,
			"color": Color(1.0, 0.95, 0.65) if chain_count > 1 else Color.WHITE,
		})

	clearing_cells.clear()
	_emit_stats()

	if viruses_left <= 0:
		_set_state(GameConstants.State.STAGE_CLEAR)
		return

	state_timer = 0.0
	_set_state(GameConstants.State.CASCADING)


func _step_cascade() -> void:
	# Group connected halves by pair_id.
	var pair_cells: Dictionary = {}
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.HALF and cell["pair_id"] > 0:
				var pid: int = cell["pair_id"]
				if not pair_cells.has(pid):
					pair_cells[pid] = []
				pair_cells[pid].append(Vector2i(c, r))

	var moved_any: bool = false
	var processed_pairs: Dictionary = {}

	# Process bottom-up so falling pieces clear space for pieces above them.
	for r in range(GameConstants.ROWS - 2, -1, -1):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.SINGLE:
				if grid[r + 1][c]["kind"] == GameConstants.CellKind.EMPTY:
					grid[r + 1][c] = cell
					grid[r][c] = _make_empty_cell()
					moved_any = true
			elif cell["kind"] == GameConstants.CellKind.HALF and cell["pair_id"] > 0:
				var pid: int = cell["pair_id"]
				if processed_pairs.has(pid):
					continue
				processed_pairs[pid] = true
				var members: Array = pair_cells.get(pid, [])
				if _can_pair_fall(members, pid):
					# Sort bottom-first so vertical pairs don't overwrite themselves.
					members.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y > b.y)
					for m in members:
						grid[m.y + 1][m.x] = grid[m.y][m.x]
						grid[m.y][m.x] = _make_empty_cell()
					moved_any = true

	if not moved_any:
		if _garbage_cascading:
			_garbage_cascading = false
			MenuSfx.play_lock()
			shake_strength = maxf(shake_strength, 4.0)
		_check_matches_or_spawn()


func _can_pair_fall(members: Array, pid: int) -> bool:
	if members.is_empty():
		return false
	for m in members:
		var nr: int = m.y + 1
		if nr >= GameConstants.ROWS:
			return false
		var below: Dictionary = grid[nr][m.x]
		if below["kind"] != GameConstants.CellKind.EMPTY and below["pair_id"] != pid:
			return false
	return true


func _spawn_pop_particles(center: Vector2, color_idx: int, is_virus: bool) -> void:
	var base_color: Color = GameConstants.COLORS[clampi(color_idx, 0, GameConstants.COLORS.size() - 1)]
	var light_color: Color = GameConstants.COLORS_LIGHT[clampi(color_idx, 0, GameConstants.COLORS_LIGHT.size() - 1)]
	var dur: float = 0.28 if is_virus else 0.20
	particles.append({
		"pos": center,
		"color": base_color,
		"light": light_color,
		"life": dur,
		"max_life": dur,
		"r_start": GameConstants.CELL_SIZE * 0.24,
		"r_end": GameConstants.CELL_SIZE * (0.76 if is_virus else 0.56),
		"droplets": 6 if is_virus else 4,
		"angle_offset": rng.randf_range(0.0, TAU),
	})


func _update_fx(delta: float) -> void:
	if shake_strength > 0.0:
		shake_strength = maxf(0.0, shake_strength - delta * 22.0)

	var alive_particles: Array[Dictionary] = []
	for p in particles:
		p["life"] -= delta
		if p["life"] > 0.0:
			alive_particles.append(p)
	particles = alive_particles

	var pending_pops: Array[Dictionary] = []
	for dp in delayed_pops:
		dp["delay"] -= delta
		if dp["delay"] <= 0.0:
			_spawn_pop_particles(dp["pos"], int(dp["color"]), bool(dp["is_virus"]))
			MenuSfx.play_bubble_pop(int(dp["step"]), bool(dp["is_virus"]))
		else:
			pending_pops.append(dp)
	delayed_pops = pending_pops

	var alive_popups: Array[Dictionary] = []
	for pop in popups:
		pop["life"] -= delta
		if pop["life"] > 0.0:
			pop["pos"].y -= 42.0 * delta
			alive_popups.append(pop)
	popups = alive_popups

	var alive_lines: Array[Dictionary] = []
	for line in action_lines:
		line["life"] -= delta
		if line["life"] > 0.0:
			alive_lines.append(line)
	action_lines = alive_lines


func _process_overflow_fill(delta: float) -> void:
	overflow_fill_timer += delta
	if overflow_fill_timer < 0.032:
		return
	overflow_fill_timer = 0.0
	for r in range(GameConstants.ROWS - 1, -1, -1):
		var empty_cols: Array[int] = []
		for c in range(GameConstants.COLS):
			if grid[r][c]["kind"] == GameConstants.CellKind.EMPTY:
				empty_cols.append(c)
		if not empty_cols.is_empty():
			var c_pick: int = empty_cols[rng.randi_range(0, empty_cols.size() - 1)]
			var col_pick: int = _pick_live_color()
			grid[r][c_pick] = {
				"kind": GameConstants.CellKind.VIRUS,
				"color": col_pick,
				"pair_id": 0,
			}
			_spawn_pop_particles(_cell_center(c_pick, r), col_pick, false)
			overflow_filled = false
			return
	overflow_filled = true


func _set_state(new_state: GameConstants.State) -> void:
	var prev_state: GameConstants.State = state
	if new_state != GameConstants.State.FALLING:
		move_dir = 0
		das_timer = 0.0
		arr_timer = 0.0
	if new_state == GameConstants.State.GAME_OVER:
		overflow_fill_timer = 0.0
		overflow_redraw_timer = 0.0
		overflow_filled = false
	_panic_dirty = true
	state = new_state
	if new_state == GameConstants.State.FALLING and prev_state != GameConstants.State.PAUSED:
		_sync_held_input_on_fall_start()
	if new_state == GameConstants.State.STAGE_CLEAR:
		MenuSfx.play_stage_clear()
	elif new_state == GameConstants.State.GAME_OVER:
		MenuSfx.play_game_over()
	state_changed.emit(new_state)


func _sync_held_input_on_fall_start() -> void:
	if not accept_local_input:
		return
	var held_dir: int = _stick_move_dir
	if held_dir == 0:
		var left: bool = _is_player_action_held("move_left")
		var right: bool = _is_player_action_held("move_right")
		if left and not right:
			held_dir = -1
		elif right and not left:
			held_dir = 1
	if held_dir != 0:
		_set_move_dir(held_dir)
		# Pre-charge DAS when entering the bottle already holding a direction so the
		# player skips the initial tap delay and can reach the far wall before row 1.
		das_timer = GameConstants.DAS_DELAY
		arr_timer = 0.0
	if _is_player_action_held("soft_drop"):
		fall_timer = GameConstants.SOFT_DROP_INTERVAL


func _emit_stats() -> void:
	stats_changed.emit(score, level, viruses_left, fever, chain_count)


## Debug helpers (invoked only when OS.is_debug_build() is true).
func debug_clear_all_viruses() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			if grid[r][c]["kind"] == GameConstants.CellKind.VIRUS:
				grid[r][c] = _make_empty_cell()
	viruses_left = 0
	clearing_cells.clear()
	_emit_stats()
	_set_state(GameConstants.State.STAGE_CLEAR)
	queue_redraw()


func debug_max_fever() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	fever = 100.0
	if not next_is_antibody and not cap_is_antibody:
		next_is_antibody = true
		next_antibody_changed.emit(true)
		MenuSfx.play_antibody_ready()
	_emit_stats()
	queue_redraw()


func debug_zero_fever() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	fever = 0.0
	_emit_stats()
	queue_redraw()


func debug_set_fever(pct: float) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	fever = clampf(pct, 0.0, 100.0)
	if fever >= 100.0 and not next_is_antibody and not cap_is_antibody:
		next_is_antibody = true
		next_antibody_changed.emit(true)
		MenuSfx.play_antibody_ready()
	_emit_stats()
	queue_redraw()


func debug_trigger_game_over() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	_set_state(GameConstants.State.GAME_OVER)
	queue_redraw()


func debug_skip_to_next_level() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	start_next_level()


## Deterministic slow-motion test setups for manual spinning & kick verification (debug only).
func debug_load_spin_case(case_id: String) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	_init_empty_grid()
	next_pair_id = 1
	fever = 0.0
	eradicated_colors.resize(GameConstants.get_active_color_count())
	eradicated_colors.fill(false)
	clearing_cells.clear()
	delayed_pops.clear()
	particles.clear()
	popups.clear()
	action_lines.clear()
	debug_slow_fall = true
	debug_spin_case = case_id
	cap_is_antibody = false
	next_is_antibody = false
	antibody_clearing = false
	drops_until_rise = RISING_DROP_INTERVAL
	drops_until_divide = DIVIDE_DROP_INTERVAL
	_rising_first_throw = true
	next_antibody_changed.emit(false)
	cap_rot = 0
	visual_rot_angle = 0.0
	cap_color_a = 0
	cap_color_b = 2
	fall_timer = 0.0
	lock_timer = 0.0
	lock_resets = 0
	chain_count = 0

	var put_single := func(c: int, r: int, col: int) -> void:
		if _is_inside(c, r):
			grid[r][c] = {"kind": GameConstants.CellKind.SINGLE, "color": col, "pair_id": 0}
	var put_virus := func(c: int, r: int, col: int) -> void:
		if _is_inside(c, r):
			grid[r][c] = {"kind": GameConstants.CellKind.VIRUS, "color": col, "pair_id": 0}

	match case_id:
		"overhang":
			# Alternating checker shelf (never self-matches 4-in-a-row!) right above capsule.
			for c in range(2, 6):
				put_single.call(c, 8, 1 if c % 2 == 0 else 2)
			put_virus.call(1, 14, 0)
			put_virus.call(6, 14, 2)
			cap_col = 3
			cap_row = 9
		"walls":
			# Alternating-color pillars flanking a wide gap (never self-matches!).
			for r in range(8, 16):
				put_single.call(2, r, 1 if r % 2 == 0 else 2)
				put_single.call(6, r, 1 if r % 2 == 0 else 0)
			put_virus.call(1, 15, 0)
			cap_col = 5
			cap_row = 10
		"chimney":
			# Tight 1-wide vertical chute in col 4 (alternating colors, never self-matches!).
			for r in range(7, 16):
				put_single.call(3, r, 1 if r % 2 == 0 else 0)
				put_single.call(5, r, 1 if r % 2 == 0 else 2)
			put_virus.call(4, 15, 2)
			cap_col = 3
			cap_row = 5
		"floor":
			# Open bottom floor at row 15 -> horizontal-to-vertical kicks UP (0, -1).
			put_virus.call(0, 15, 1)
			put_virus.call(7, 15, 2)
			cap_col = 3
			cap_row = 15
		"neck":
			# High stack right under bottle neck -> rotate vertical into row -1 (3 reds primed to clear!).
			for r in range(4, 16):
				put_single.call(2, r, 1 if r % 2 == 0 else 2)
				put_single.call(5, r, 1 if r % 2 == 0 else 2)
			put_single.call(3, 3, 0)
			put_single.call(3, 2, 0)
			put_virus.call(3, 1, 0)
			put_single.call(4, 1, 2)
			put_single.call(4, 2, 1)
			cap_col = 3
			cap_row = 0
		"antibody":
			# 1x1 Antibody Orb poised over a 3-color cross (down=Red, left=Yellow, right=Cyan).
			put_virus.call(3, 12, 0)
			put_virus.call(2, 11, 1)
			put_virus.call(4, 11, 2)
			put_virus.call(6, 14, 0)
			put_virus.call(6, 13, 1)
			put_virus.call(6, 12, 2)
			cap_is_antibody = true
			cap_col = 3
			cap_row = 9

	viruses_left = 0
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			if grid[r][c]["kind"] == GameConstants.CellKind.VIRUS:
				viruses_left += 1
	lowest_cap_row = cap_row
	_emit_stats()
	_set_state(GameConstants.State.FALLING)
	queue_redraw()


func _board_origin() -> Vector2:
	return Vector2(PADDING, PADDING + NECK_HEIGHT)


func _cell_rect(col: int, row: int) -> Rect2:
	var o: Vector2 = _board_origin()
	return Rect2(
		o.x + float(col) * GameConstants.CELL_SIZE,
		o.y + float(row) * GameConstants.CELL_SIZE,
		GameConstants.CELL_SIZE,
		GameConstants.CELL_SIZE
	)


func _cell_center(col: int, row: int) -> Vector2:
	var rect: Rect2 = _cell_rect(col, row)
	return rect.position + rect.size * 0.5


func _draw() -> void:
	var shake: Vector2 = Vector2.ZERO
	if GameConstants.screen_shake and shake_strength > 0.01:
		shake = Vector2(
			rng.randf_range(-shake_strength, shake_strength),
			rng.randf_range(-shake_strength, shake_strength)
		)
	draw_set_transform(shake, 0.0, Vector2.ONE)

	_ensure_virus_flipbook()
	_draw_bottle()
	if GameConstants.run_mode == GameConstants.RunMode.RISING_CULTURE and drops_until_rise == 1:
		var bo: Vector2 = _board_origin()
		var bw: float = GameConstants.COLS * GameConstants.CELL_SIZE
		var bh: float = GameConstants.ROWS * GameConstants.CELL_SIZE
		var pulse: float = 0.45 + 0.30 * sin(anim_time * 8.0)
		draw_rect(Rect2(bo.x, bo.y + bh - 5.0, bw, 5.0), Color(1.0, 0.38, 0.44, pulse))
	_draw_action_lines()
	_update_predicted_panic()
	_draw_locked_cells()

	if state == GameConstants.State.FALLING:
		if GameConstants.show_ghost:
			_draw_ghost_capsule()
		_draw_active_capsule()

	_draw_clearing_flash()
	_draw_particles()
	_draw_popups()

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_bottle() -> void:
	var o: Vector2 = _board_origin()
	var w: float = GameConstants.COLS * GameConstants.CELL_SIZE
	var h: float = GameConstants.ROWS * GameConstants.CELL_SIZE

	var wall_l: float = o.x - 10.0
	var wall_r: float = o.x + w + 10.0
	var wall_t: float = o.y - 10.0
	var wall_b: float = o.y + h + 10.0
	var corner_r: float = 26.0
	var neck_w: float = GameConstants.CELL_SIZE * 2.5
	var neck_x: float = o.x + (w - neck_w) * 0.5
	var neck_r: float = neck_x + neck_w
	var neck_y: float = o.y - NECK_HEIGHT + 4.0

	# Subtle fever glow behind bottle when fever rises.
	if fever > 15.0:
		var glow_alpha: float = clampf((fever - 15.0) / 85.0, 0.0, 1.0) * 0.24
		var pulse: float = 0.85 + 0.15 * sin(anim_time * 6.0)
		_bottle_glow_style.bg_color = Color(1.0, 0.36, 0.30, glow_alpha * pulse)
		draw_style_box(_bottle_glow_style, Rect2(wall_l - 12.0, wall_t - 12.0, (wall_r - wall_l) + 24.0, (wall_b - wall_t) + 24.0))

	# Rounded bottle interior fill.
	draw_style_box(_bottle_body_style, Rect2(wall_l, wall_t, wall_r - wall_l, wall_b - wall_t))

	# Bottle neck interior.
	draw_rect(Rect2(neck_x, neck_y, neck_w, (wall_t - neck_y) + 8.0), Color(0.11, 0.09, 0.20, 0.96), true)

	# Build one smooth continuous rounded bottle outline.
	var outline := PackedVector2Array()
	var segs: int = 10
	# Left neck wall down to shoulder.
	outline.append(Vector2(neck_x, neck_y))
	outline.append(Vector2(neck_x, wall_t))
	# Top-left rounded shoulder corner (angle -90 -> -180).
	for i in range(segs + 1):
		var a: float = lerpf(-PI * 0.5, -PI, float(i) / float(segs))
		outline.append(Vector2(wall_l + corner_r, wall_t + corner_r) + Vector2(cos(a), sin(a)) * corner_r)
	# Bottom-left rounded corner (angle 180 -> 90).
	for i in range(segs + 1):
		var a: float = lerpf(PI, PI * 0.5, float(i) / float(segs))
		outline.append(Vector2(wall_l + corner_r, wall_b - corner_r) + Vector2(cos(a), sin(a)) * corner_r)
	# Bottom-right rounded corner (angle 90 -> 0).
	for i in range(segs + 1):
		var a: float = lerpf(PI * 0.5, 0.0, float(i) / float(segs))
		outline.append(Vector2(wall_r - corner_r, wall_b - corner_r) + Vector2(cos(a), sin(a)) * corner_r)
	# Top-right rounded shoulder corner (angle 0 -> -90).
	for i in range(segs + 1):
		var a: float = lerpf(0.0, -PI * 0.5, float(i) / float(segs))
		outline.append(Vector2(wall_r - corner_r, wall_t + corner_r) + Vector2(cos(a), sin(a)) * corner_r)
	# Right neck wall back up.
	outline.append(Vector2(neck_r, wall_t))
	outline.append(Vector2(neck_r, neck_y))

	var border_col: Color = Color(0.62, 0.78, 0.96, 0.92)
	var border_outer: Color = Color(0.24, 0.34, 0.52, 0.75)
	draw_polyline(outline, border_outer, 13.0, true)
	draw_polyline(outline, border_col, 8.5, true)

	# Friendly super-thick rounded pill rim lip.
	var rim_y: float = neck_y - 4.0
	var rim_l: float = neck_x - 14.0
	var rim_r: float = neck_r + 14.0
	var rim_col: Color = Color(0.80, 0.91, 1.0, 0.98)
	draw_line(Vector2(rim_l, rim_y), Vector2(rim_r, rim_y), border_outer, 28.0, true)
	draw_circle(Vector2(rim_l, rim_y), 14.0, border_outer)
	draw_circle(Vector2(rim_r, rim_y), 14.0, border_outer)
	draw_line(Vector2(rim_l, rim_y), Vector2(rim_r, rim_y), rim_col, 22.0, true)
	draw_circle(Vector2(rim_l, rim_y), 11.0, rim_col)
	draw_circle(Vector2(rim_r, rim_y), 11.0, rim_col)
	# Glossy top highlight along the chunky rim.
	draw_line(Vector2(rim_l + 6.0, rim_y - 5.5), Vector2(rim_r - 6.0, rim_y - 5.5), Color(1.0, 1.0, 1.0, 0.45), 4.5, true)

	# Glass sheen stripe on left wall (seamless rounded pill caps).
	var sheen_x: float = o.x + 7.0
	var sheen_y0: float = o.y + 28.0
	var sheen_y1: float = o.y + h - 32.0
	var sheen_r: float = 4.5
	var sheen_poly := PackedVector2Array()
	for i in range(9):
		var a: float = PI + float(i) * (PI / 8.0)
		sheen_poly.append(Vector2(sheen_x + cos(a) * sheen_r, sheen_y0 + sin(a) * sheen_r))
	for i in range(9):
		var a: float = float(i) * (PI / 8.0)
		sheen_poly.append(Vector2(sheen_x + cos(a) * sheen_r, sheen_y1 + sin(a) * sheen_r))
	draw_colored_polygon(sheen_poly, Color(1.0, 1.0, 1.0, 0.065))


func _draw_grid_lines() -> void:
	var o: Vector2 = _board_origin()
	var w: float = GameConstants.COLS * GameConstants.CELL_SIZE
	var h: float = GameConstants.ROWS * GameConstants.CELL_SIZE
	var line_col: Color = Color(1.0, 1.0, 1.0, 0.045)
	for c in range(1, GameConstants.COLS):
		var x: float = o.x + float(c) * GameConstants.CELL_SIZE
		draw_line(Vector2(x, o.y), Vector2(x, o.y + h), line_col, 1.0)
	for r in range(1, GameConstants.ROWS):
		var y: float = o.y + float(r) * GameConstants.CELL_SIZE
		draw_line(Vector2(o.x, y), Vector2(o.x + w, y), line_col, 1.0)


func _draw_locked_cells() -> void:
	var r: float = GameConstants.CELL_SIZE * 0.41
	var drawn_pairs: Dictionary = {}
	var pair_members: Dictionary = {}
	for row in range(GameConstants.ROWS):
		for col in range(GameConstants.COLS):
			var cell: Dictionary = grid[row][col]
			if cell["kind"] == GameConstants.CellKind.HALF and cell["pair_id"] > 0:
				var pid: int = cell["pair_id"]
				if not pair_members.has(pid):
					pair_members[pid] = []
				pair_members[pid].append(Vector2i(col, row))

	# Draw connected capsule pairs / L-tri-capsules seamlessly in one pass.
	for pid in pair_members.keys():
		var members: Array = pair_members[pid]
		if members.size() == 3:
			drawn_pairs[pid] = true
			var corner_idx: int = 0
			for mi in range(3):
				var adj: int = 0
				for mj in range(3):
					if mi != mj and absi(members[mi].x - members[mj].x) + absi(members[mi].y - members[mj].y) == 1:
						adj += 1
				if adj == 2:
					corner_idx = mi
					break
			var ends: Array[Vector2i] = []
			for mi in range(3):
				if mi != corner_idx:
					ends.append(members[mi])
			var c_pos: Vector2i = members[corner_idx]
			GameConstants.draw_tri_capsule(
				self,
				_cell_center(ends[0].x, ends[0].y),
				_cell_center(c_pos.x, c_pos.y),
				_cell_center(ends[1].x, ends[1].y),
				grid[ends[0].y][ends[0].x]["color"],
				grid[c_pos.y][c_pos.x]["color"],
				grid[ends[1].y][ends[1].x]["color"],
				r,
				1.0
			)
		elif members.size() == 2:
			drawn_pairs[pid] = true
			var m0: Vector2i = members[0]
			var m1: Vector2i = members[1]
			GameConstants.draw_capsule(self, _cell_center(m0.x, m0.y), _cell_center(m1.x, m1.y), grid[m0.y][m0.x]["color"], grid[m1.y][m1.x]["color"], r, 1.0)

	# Draw viruses and standalone single pill halves.
	for row in range(GameConstants.ROWS):
		for col in range(GameConstants.COLS):
			var cell: Dictionary = grid[row][col]
			match cell["kind"]:
				GameConstants.CellKind.VIRUS:
					_draw_virus(_cell_center(col, row), cell["color"], ((row * 73856093) ^ (col * 19349663)) & 0x7fff, Vector2i(col, row))
				GameConstants.CellKind.SINGLE:
					GameConstants.draw_single_pill(self, _cell_center(col, row), cell["color"], r, 1.0)
				GameConstants.CellKind.HALF:
					if not drawn_pairs.has(cell["pair_id"]):
						GameConstants.draw_single_pill(self, _cell_center(col, row), cell["color"], r, 1.0)


func _draw_ghost_capsule() -> void:
	var ghost_r: int = _get_ghost_row()
	if ghost_r == cap_row:
		return
	var cells: Array[Vector2i] = _get_capsule_cells(cap_col, ghost_r, cap_rot)
	var r: float = GameConstants.CELL_SIZE * 0.41
	if cap_is_antibody:
		# Rapidly cycle through all active pathogen colors so the single-cell ghost feels prismatic!
		var base_idx: int = int(floor(anim_time * 9.0)) % GameConstants.get_active_color_count()
		var center: Vector2 = _cell_center(cells[0].x, cells[0].y)
		var col: Color = GameConstants.COLORS[base_idx]
		col.a = 0.30
		draw_circle(center, r * 0.90, col)
		var outline: Color = GameConstants.COLORS_LIGHT[base_idx]
		outline.a = 0.62
		draw_arc(center, r * 0.90, 0.0, TAU, 24, outline, 2.5)
		return
	if cells.size() == 3:
		var pa: Vector2 = _cell_center(cells[0].x, cells[0].y)
		var pc: Vector2 = _cell_center(cells[1].x, cells[1].y)
		var pb: Vector2 = _cell_center(cells[2].x, cells[2].y)
		var mid_ac: Vector2 = (pa + pc) * 0.5
		var mid_cb: Vector2 = (pc + pb) * 0.5
		var gr3: float = GameConstants.CELL_SIZE * 0.40
		var gca: Color = GameConstants.COLORS[cap_color_a]
		var gcc: Color = GameConstants.COLORS[cap_color_b]
		var gcb: Color = GameConstants.COLORS[cap_color_c]
		gca.a = 0.26
		gcc.a = 0.26
		gcb.a = 0.26
		GameConstants._draw_half_capsule(self, pa, mid_ac, gr3, gca)
		GameConstants._draw_half_capsule(self, pb, mid_cb, gr3, gcb)
		var dir_a: Vector2 = (pa - pc).normalized()
		var dir_b: Vector2 = (pb - pc).normalized()
		var ang_start: float = (-dir_b).angle()
		var ang_end: float = (-dir_a).angle()
		var ang_diff: float = wrapf(ang_end - ang_start, -PI, PI)
		var corner_poly := PackedVector2Array()
		corner_poly.append(mid_ac - dir_b * gr3)
		for i in range(13):
			var a: float = ang_start + ang_diff * (float(i) / 12.0)
			corner_poly.append(pc + Vector2(cos(a), sin(a)) * gr3)
		corner_poly.append(mid_cb - dir_a * gr3)
		corner_poly.append(mid_cb + dir_a * gr3)
		corner_poly.append(pc + (dir_a + dir_b) * gr3)
		corner_poly.append(mid_ac + dir_b * gr3)
		draw_colored_polygon(corner_poly, gcc)
		return
	var p0: Vector2 = _cell_center(cells[0].x, cells[0].y)
	var p1: Vector2 = _cell_center(cells[1].x, cells[1].y)
	# Single clean rounded-capsule silhouette (no overlapping circles or double-alpha!).
	var s_dir: Vector2 = (p1 - p0).normalized()
	var s_ang: float = s_dir.angle()
	var mid: Vector2 = (p0 + p1) * 0.5
	var gr: float = GameConstants.CELL_SIZE * 0.40
	var arc_steps: int = 24
	# Half A (left/top rounded cap to midpoint).
	var poly_a := PackedVector2Array()
	for i in range(arc_steps + 1):
		var a: float = s_ang + PI * 0.5 + float(i) * (PI / float(arc_steps))
		poly_a.append(p0 + Vector2(cos(a), sin(a)) * gr)
	poly_a.append(mid + Vector2(-s_dir.y, s_dir.x) * -gr)
	poly_a.append(mid + Vector2(-s_dir.y, s_dir.x) * gr)
	var ca: Color = GameConstants.COLORS[cap_color_a]
	ca.a = 0.26
	draw_colored_polygon(poly_a, ca)
	# Half B (midpoint to right/bottom rounded cap).
	var poly_b := PackedVector2Array()
	for i in range(arc_steps + 1):
		var a: float = s_ang - PI * 0.5 + float(i) * (PI / float(arc_steps))
		poly_b.append(p1 + Vector2(cos(a), sin(a)) * gr)
	poly_b.append(mid + Vector2(-s_dir.y, s_dir.x) * gr)
	poly_b.append(mid + Vector2(-s_dir.y, s_dir.x) * -gr)
	var cb: Color = GameConstants.COLORS[cap_color_b]
	cb.a = 0.26
	draw_colored_polygon(poly_b, cb)


func _draw_active_capsule() -> void:
	var cells: Array[Vector2i] = _get_capsule_cells(cap_col, cap_row, cap_rot)
	if cap_is_antibody:
		var orb_center: Vector2 = _cell_center(cells[0].x, cells[0].y)
		_draw_antibody_orb(self, orb_center, GameConstants.CELL_SIZE * 0.42, 1.0)
		return
	if cells.size() == 3:
		var box_center: Vector2 = (_cell_center(cap_col, cap_row) + _cell_center(cap_col + 1, cap_row + 1)) * 0.5
		var half_cell: float = GameConstants.CELL_SIZE * 0.5
		var p_a: Vector2 = box_center + Vector2(-half_cell, -half_cell).rotated(visual_rot_angle)
		var p_corner: Vector2 = box_center + Vector2(-half_cell, half_cell).rotated(visual_rot_angle)
		var p_b: Vector2 = box_center + Vector2(half_cell, half_cell).rotated(visual_rot_angle)
		GameConstants.draw_tri_capsule(self, p_a, p_corner, p_b, cap_color_a, cap_color_b, cap_color_c, GameConstants.CELL_SIZE * 0.41, 1.0)
		return
	var center: Vector2 = (_cell_center(cells[0].x, cells[0].y) + _cell_center(cells[1].x, cells[1].y)) * 0.5
	var half_span: float = GameConstants.CELL_SIZE * 0.5
	# Flip vector matches cap_rot 0=(1,0), 1=(0,1), 2=(-1,0), 3=(0,-1) pointing from A to B.
	var dir: Vector2 = Vector2(cos(visual_rot_angle), sin(visual_rot_angle)) * half_span
	var p0: Vector2 = center - dir
	var p1: Vector2 = center + dir
	GameConstants.draw_capsule(self, p0, p1, cap_color_a, cap_color_b, GameConstants.CELL_SIZE * 0.41, 1.0)


func _draw_antibody_orb(canvas: CanvasItem, center: Vector2, r: float, alpha: float) -> void:
	GameConstants.draw_antibody_orb(canvas, center, r, alpha, anim_time)


func draw_thrown_capsule_on(canvas: CanvasItem) -> void:
	if state != GameConstants.State.THROWING:
		return
	var t: float = clampf(throw_timer / THROW_DURATION, 0.0, 1.0)
	var split: float = 0.54
	var center: Vector2
	var scale_f: float
	var blur_amt: float
	var angle: float

	var start_pt: Vector2 = global_position + throw_from
	var apex_pt: Vector2 = global_position + throw_apex
	var end_pt: Vector2 = global_position + throw_to

	if t < split:
		# Phase 1: sweep from lower-right corner UP off the top of the screen (background, soft blur).
		var u: float = t / split
		var ctrl: Vector2 = Vector2(start_pt.x - 60.0, end_pt.y - 160.0)
		var omu: float = 1.0 - u
		center = (omu * omu) * start_pt + (2.0 * omu * u) * ctrl + (u * u) * apex_pt
		scale_f = lerpf(0.60, 0.92, u)
		blur_amt = lerpf(1.0, 0.25, u)
		angle = u * TAU * 1.5
	else:
		# Phase 2: drop straight down into the center of the bottle neck (sharp, full size).
		var v: float = (t - split) / (1.0 - split)
		var drop_ease: float = v * v # Gravity acceleration into the neck.
		center = Vector2(end_pt.x, lerpf(apex_pt.y, end_pt.y, drop_ease))
		scale_f = lerpf(0.92, 1.0, v)
		blur_amt = lerpf(0.25, 0.0, smoothstep(0.0, 0.55, v))
		# Finish spinning smoothly to perfectly horizontal (2 full turns total).
		var spin_end: float = 1.0 - pow(1.0 - v, 2.0)
		angle = (1.5 + 0.5 * spin_end) * TAU

	var focus: float = 1.0 - blur_amt
	var half_span: float = GameConstants.CELL_SIZE * 0.5 * scale_f
	var dir: Vector2 = Vector2(cos(angle), sin(angle)) * half_span
	var p0: Vector2 = center - dir
	var p1: Vector2 = center + dir
	var base_r: float = GameConstants.CELL_SIZE * 0.41 * scale_f

	# Layered translucent halo passes simulate an out-of-focus bokeh blur (Web-safe, no shader needed).
	if blur_amt > 0.04:
		var passes: int = 4
		for i in range(passes, 0, -1):
			var spread: float = float(i) * blur_amt * 5.5
			var a: float = (0.12 + 0.08 * focus) / float(i)
			var col_a: Color = GameConstants.COLORS[cap_color_a]
			var col_b: Color = GameConstants.COLORS[cap_color_b]
			col_a.a = a
			col_b.a = a
			canvas.draw_line(p0, center, col_a, (base_r + spread) * 2.0, true)
			canvas.draw_line(center, p1, col_b, (base_r + spread) * 2.0, true)

	var core_alpha: float = lerpf(0.48, 1.0, focus)
	var ca: Color = GameConstants.COLORS[cap_color_a]
	var cb: Color = GameConstants.COLORS[cap_color_b]
	var da: Color = GameConstants.COLORS_DARK[cap_color_a]
	var db: Color = GameConstants.COLORS_DARK[cap_color_b]
	ca.a = core_alpha
	cb.a = core_alpha
	da.a = core_alpha
	db.a = core_alpha

	if cap_is_antibody:
		_draw_antibody_orb(canvas, center, base_r, core_alpha)
		return

	if GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		var half_cell: float = GameConstants.CELL_SIZE * 0.5 * scale_f
		var p_a: Vector2 = center + Vector2(-half_cell, -half_cell).rotated(angle)
		var p_corner: Vector2 = center + Vector2(-half_cell, half_cell).rotated(angle)
		var p_b: Vector2 = center + Vector2(half_cell, half_cell).rotated(angle)
		GameConstants.draw_tri_capsule(canvas, p_a, p_corner, p_b, cap_color_a, cap_color_b, cap_color_c, base_r, core_alpha)
		return

	GameConstants.draw_capsule(canvas, p0, p1, cap_color_a, cap_color_b, base_r, core_alpha)


func _draw_capsule_bridge(p0: Vector2, p1: Vector2, color_a: int, color_b: int) -> void:
	var mid: Vector2 = (p0 + p1) * 0.5
	var radius: float = GameConstants.CELL_SIZE * 0.39
	draw_line(p0, mid, GameConstants.COLORS[color_a], radius * 2.0, true)
	draw_line(mid, p1, GameConstants.COLORS[color_b], radius * 2.0, true)
	# Subtle seam line between the two halves.
	var dir: Vector2 = (p1 - p0).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * (radius * 0.85)
	draw_line(mid - perp, mid + perp, Color(0.08, 0.06, 0.14, 0.45), 2.5)


func _draw_pill_half(center: Vector2, color_idx: int, alpha: float) -> void:
	var radius: float = GameConstants.CELL_SIZE * 0.41
	var col: Color = GameConstants.COLORS[color_idx]
	var dark: Color = GameConstants.COLORS_DARK[color_idx]
	var light: Color = GameConstants.COLORS_LIGHT[color_idx]
	col.a = alpha
	dark.a = alpha
	light.a = alpha

	# Outer shadow rim.
	draw_circle(center, radius, dark)
	# Main glossy body.
	draw_circle(center - Vector2(0.0, 1.5), radius * 0.86, col)
	# Specular highlight.
	draw_circle(center + Vector2(-radius * 0.28, -radius * 0.30), radius * 0.25, Color(light.r, light.g, light.b, 0.72 * alpha))


func _update_predicted_panic() -> void:
	if state != GameConstants.State.FALLING or fever >= 75.0:
		if not predicted_panic_cells.is_empty():
			predicted_panic_cells.clear()
		_panic_dirty = true
		return
	if (
		not _panic_dirty
		and _panic_state == state
		and _panic_col == cap_col
		and _panic_row == cap_row
		and _panic_rot == cap_rot
		and _panic_antibody == cap_is_antibody
		and _panic_pair_id == next_pair_id
		and _panic_color_a == cap_color_a
		and _panic_color_b == cap_color_b
		and _panic_viruses_left == viruses_left
	):
		return
	_panic_dirty = false
	_panic_state = state
	_panic_col = cap_col
	_panic_row = cap_row
	_panic_rot = cap_rot
	_panic_antibody = cap_is_antibody
	_panic_pair_id = next_pair_id
	_panic_color_a = cap_color_a
	_panic_color_b = cap_color_b
	_panic_viruses_left = viruses_left
	predicted_panic_cells.clear()
	var ghost_r: int = _get_ghost_row()
	var ghost_cells: Array[Vector2i] = _get_capsule_cells(cap_col, ghost_r, cap_rot)
	if cap_is_antibody:
		var target_c: int = _get_antibody_target_color(ghost_cells)
		if target_c >= 0:
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = grid[r][c]
					if cell["kind"] == GameConstants.CellKind.VIRUS and cell["color"] == target_c:
						predicted_panic_cells[Vector2i(c, r)] = true
		return

	# Simulate dropping regular capsule halves at the ghost landing spot and run full
	# cascade steps (match -> clear -> detach partners -> settle gravity) so viruses
	# wiped by a chain/combo also panic.
	var saved_lines: int = last_match_lines
	var saved_grid: Array = []
	for r in range(GameConstants.ROWS):
		var row_copy: Array = []
		for c in range(GameConstants.COLS):
			row_copy.append((grid[r][c] as Dictionary).duplicate())
		saved_grid.append(row_copy)

	var sim_pair_id: int = next_pair_id + 100000
	var colors: Array[int] = [cap_color_a, cap_color_b, cap_color_c]
	for i in range(ghost_cells.size()):
		var pos: Vector2i = ghost_cells[i]
		if _is_inside(pos.x, pos.y) and grid[pos.y][pos.x]["kind"] == GameConstants.CellKind.EMPTY:
			grid[pos.y][pos.x] = {"kind": GameConstants.CellKind.HALF, "color": colors[i], "pair_id": sim_pair_id}

	for _step in range(16):
		var matched: Array[Vector2i] = _find_matches()
		if matched.is_empty():
			break
		var cleared_pairs: Dictionary = {}
		for pos in matched:
			var cell: Dictionary = grid[pos.y][pos.x]
			if cell["kind"] == GameConstants.CellKind.VIRUS:
				predicted_panic_cells[pos] = true
			elif cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				cleared_pairs[int(cell["pair_id"])] = true
		for pos in matched:
			grid[pos.y][pos.x] = _make_empty_cell()
		# Detach any surviving half whose partner was cleared so it falls solo.
		if not cleared_pairs.is_empty():
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = grid[r][c]
					if cell["kind"] == GameConstants.CellKind.HALF and cleared_pairs.has(int(cell["pair_id"])):
						grid[r][c] = {"kind": GameConstants.CellKind.SINGLE, "color": cell["color"], "pair_id": 0}
		# Settle all unsupported pieces until stable before checking the next chain step.
		while _sim_step_cascade_once():
			pass

	# Restore the real board cleanly.
	grid = saved_grid
	last_match_lines = saved_lines


func _sim_step_cascade_once() -> bool:
	var pair_cells: Dictionary = {}
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				var pid: int = int(cell["pair_id"])
				if not pair_cells.has(pid):
					pair_cells[pid] = []
				pair_cells[pid].append(Vector2i(c, r))

	var moved_any: bool = false
	var processed_pairs: Dictionary = {}
	for r in range(GameConstants.ROWS - 2, -1, -1):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.SINGLE:
				if grid[r + 1][c]["kind"] == GameConstants.CellKind.EMPTY:
					grid[r + 1][c] = cell
					grid[r][c] = _make_empty_cell()
					moved_any = true
			elif cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				var pid: int = int(cell["pair_id"])
				if processed_pairs.has(pid):
					continue
				processed_pairs[pid] = true
				var members: Array = pair_cells.get(pid, [])
				if _can_pair_fall(members, pid):
					members.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y > b.y)
					for m in members:
						grid[m.y + 1][m.x] = grid[m.y][m.x]
						grid[m.y][m.x] = _make_empty_cell()
					moved_any = true
	return moved_any


func _get_virus_emote(grid_pos: Vector2i) -> int:
	# 0 = idle/signature, 1 = panicked/scared, 2 = smug/laughing
	if state == GameConstants.State.GAME_OVER:
		return 2
	if clearing_cells.has(grid_pos):
		return 1
	if fever >= 75.0:
		return 1
	if state == GameConstants.State.FALLING and predicted_panic_cells.has(grid_pos):
		return 1
	return 0


func _ensure_virus_flipbook() -> void:
	if DisplayServer.get_name() == "headless" or active_strains.size() < 3:
		return
	var sig_parts: Array[String] = []
	for s in active_strains:
		sig_parts.append("%d.%d" % [int(s["shape"]), int(s.get("variant", 0))])
	var sig: String = ":".join(sig_parts)
	if sig == _virus_flipbook_sig:
		return
	_virus_flipbook_sig = sig
	_virus_flipbook_ready = false
	_bake_virus_flipbook_async()


func _bake_virus_flipbook_async() -> void:
	var atlas_h: int = maxi(3, active_strains.size()) * VIRUS_ATLAS_ROWS_PER_COLOR * VIRUS_ATLAS_BAKE_CELL
	var atlas_size := Vector2i(VIRUS_ATLAS_COLS * VIRUS_ATLAS_BAKE_CELL, atlas_h)
	if _virus_bake_vp == null or not is_instance_valid(_virus_bake_vp):
		var vp := SubViewport.new()
		vp.size = atlas_size
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.msaa_2d = Viewport.MSAA_4X
		vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var drawer := VirusFlipbookDrawer.new()
		vp.add_child(drawer)
		add_child(vp)
		_virus_bake_vp = vp
		_virus_bake_drawer = drawer
		_virus_atlas_tex = vp.get_texture()
	elif _virus_bake_vp.size != atlas_size:
		_virus_bake_vp.size = atlas_size

	_virus_bake_drawer.strains = active_strains.duplicate()
	_virus_bake_drawer.queue_redraw()
	_virus_bake_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	var bake_sig: String = _virus_flipbook_sig
	await get_tree().process_frame
	await get_tree().process_frame
	if bake_sig == _virus_flipbook_sig and _virus_atlas_tex != null:
		_virus_flipbook_ready = true


func _draw_virus(center: Vector2, color_idx: int, seed_offset: int, grid_pos: Vector2i) -> void:
	var emote: int = _get_virus_emote(grid_pos)
	var shape: int = color_idx
	var variant: int = 0
	var personality: int = color_idx
	if color_idx >= 0 and color_idx < active_strains.size():
		shape = int(active_strains[color_idx]["shape"])
		variant = int(active_strains[color_idx].get("variant", 0))
		personality = int(active_strains[color_idx]["personality"])

	var motion: Dictionary = Strains.compute_motion(anim_time, seed_offset, personality, emote)
	var pos: Vector2 = center + motion["offset"]
	var r: float = GameConstants.CELL_SIZE * 0.34 * float(motion["squash"])

	# Fast path: draw directly from the persistent MSAA SubViewport atlas (zero glReadPixels / Lanczos).
	var drew_atlas: bool = false
	if _virus_flipbook_ready and _virus_atlas_tex != null and color_idx >= 0 and color_idx < active_strains.size():
		var loop_t: float = fposmod(float(motion["phase"]) / TAU, 1.0)
		var f_idx: int = int(floor(loop_t * float(VIRUS_ATLAS_FRAMES))) % VIRUS_ATLAS_FRAMES
		var gx: int = f_idx % VIRUS_ATLAS_COLS
		var gy: int = color_idx * VIRUS_ATLAS_ROWS_PER_COLOR + int(f_idx / VIRUS_ATLAS_COLS)
		var src_rect := Rect2(
			float(gx * VIRUS_ATLAS_BAKE_CELL),
			float(gy * VIRUS_ATLAS_BAKE_CELL),
			float(VIRUS_ATLAS_BAKE_CELL),
			float(VIRUS_ATLAS_BAKE_CELL)
		)
		var draw_size: float = (r / VIRUS_ATLAS_DRAW_R) * float(VIRUS_ATLAS_BAKE_CELL)
		draw_texture_rect_region(_virus_atlas_tex, Rect2(pos - Vector2(draw_size * 0.5, draw_size * 0.5), Vector2(draw_size, draw_size)), src_rect)
		drew_atlas = true

	if not drew_atlas:
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]

		Strains.draw_shape(
			self,
			pos,
			r,
			col,
			dark,
			light,
			shape,
			float(motion["phase"]),
			float(motion["flare"]),
			emote,
			false,
			variant
		)

	if GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE and _is_inside(grid_pos.x, grid_pos.y):
		var v_cell: Dictionary = grid[grid_pos.y][grid_pos.x]
		if int(v_cell.get("armor", 0)) > 0:
			GameConstants.draw_status_ring(self, pos, r, 1, color_idx, anim_time, float(seed_offset))
		else:
			var st: int = _get_strain_status(color_idx)
			if st == 2 or st == 3:
				GameConstants.draw_status_ring(self, pos, r, st, color_idx, anim_time, float(seed_offset))


func _draw_clearing_flash() -> void:
	if clearing_cells.is_empty():
		return
	var progress: float = clampf(state_timer / GameConstants.CLEAR_DURATION, 0.0, 1.0)
	var pulse: float = 0.5 + 0.5 * sin(anim_time * 36.0)
	for pos in clearing_cells:
		var center: Vector2 = _cell_center(pos.x, pos.y)
		var r: float = GameConstants.CELL_SIZE * 0.42 * lerpf(1.0, 0.55, progress)
		# Single uniform translucent circle (no overlapping arc alpha artifacts).
		draw_circle(center, r, Color(1.0, 1.0, 1.0, (0.28 + 0.30 * pulse) * (1.0 - progress * 0.5)))


func _draw_action_lines() -> void:
	for line in action_lines:
		var t: float = clampf(line["life"] / line["max_life"], 0.0, 1.0)
		var fade: float = t * t
		var col: Color = line["color"]
		col.a = float(line["alpha"]) * fade
		var x: float = float(line["x"])
		var y_top: float = float(line["y_top"])
		var y_bot: float = float(line["y_bot"])
		var r: float = float(line["width"]) * 0.5
		# Single vertical rounded-stadium polygon (zero overlapping endcap alpha!).
		var poly := PackedVector2Array()
		var steps: int = 12
		for i in range(steps + 1):
			var a: float = PI + float(i) * (PI / float(steps))
			poly.append(Vector2(x, y_top) + Vector2(cos(a), sin(a)) * r)
		for i in range(steps + 1):
			var a: float = float(i) * (PI / float(steps))
			poly.append(Vector2(x, y_bot) + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(poly, col)


func _draw_particles() -> void:
	for p in particles:
		var t: float = 1.0 - clampf(p["life"] / p["max_life"], 0.0, 1.0)
		var pos: Vector2 = p["pos"]
		var col: Color = p["color"]
		var light: Color = p["light"]
		GameConstants.draw_soap_pop(
			self,
			pos,
			t,
			float(p["r_start"]),
			float(p["r_end"]),
			col,
			light,
			int(p["droplets"]),
			float(p["angle_offset"])
		)


func _draw_popups() -> void:
	var font: Font = ThemeDB.fallback_font
	for pop in popups:
		var t: float = clampf(pop["life"] / pop["max_life"], 0.0, 1.0)
		var col: Color = pop["color"]
		col.a = t
		var text: String = pop["text"]
		var font_size: int = 18
		var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var draw_pos: Vector2 = pop["pos"] - Vector2(text_size.x * 0.5, 0.0)
		draw_string(font, draw_pos + Vector2(1.5, 1.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0, 0, 0, 0.65 * t))
		draw_string(font, draw_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)


## Virtual input & read-only query API for CpuPlayer.
func cpu_move_left() -> bool:
	if state != GameConstants.State.FALLING:
		return false
	return _try_move(-1, 0)


func cpu_move_right() -> bool:
	if state != GameConstants.State.FALLING:
		return false
	return _try_move(1, 0)


func cpu_rotate_cw() -> void:
	if state == GameConstants.State.FALLING:
		_try_rotate(1)


func cpu_rotate_ccw() -> void:
	if state == GameConstants.State.FALLING:
		_try_rotate(-1)


func cpu_set_soft_drop(enabled: bool) -> void:
	_cpu_soft_drop = enabled


func cpu_hard_drop() -> void:
	if state == GameConstants.State.FALLING:
		_cpu_soft_drop = false
		_hard_drop()


func can_place_at(col: int, row: int, rot: int) -> bool:
	return _can_place(col, row, rot)


func get_capsule_cells_for(col: int, row: int, rot: int) -> Array[Vector2i]:
	return _get_capsule_cells(col, row, rot)


func get_antibody_target_for(cells: Array[Vector2i]) -> int:
	return _get_antibody_target_color(cells)
