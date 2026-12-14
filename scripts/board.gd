class_name Board
extends Control

## Emitted when score, level, viruses left, chain, or fever change.
signal stats_changed(score: int, level: int, viruses_left: int, fever: float, chain: int)
## Emitted when the upcoming capsule changes.
signal next_capsule_changed(color_a: int, color_b: int)
## Emitted when the game state transitions.
signal state_changed(new_state: GameConstants.State)

## Board grid indexed as grid[row][col].
## Each cell is a Dictionary: {kind, color, pair_id}.
var grid: Array = []
var next_pair_id: int = 1

var state: GameConstants.State = GameConstants.State.READY
var level: int = 1
var score: int = 0
var chain_count: int = 0
var fever: float = 0.0 # 0.0 to 100.0
var viruses_left: int = 0

## Active falling capsule.
var cap_col: int = GameConstants.SPAWN_COL
var cap_row: int = GameConstants.SPAWN_ROW
var cap_rot: int = 0 # 0=right(A-B), 1=down(A top, B bottom), 2=left(B-A), 3=up(B top, A bottom)
var visual_rot_angle: float = 0.0
var cap_color_a: int = 0
var cap_color_b: int = 1

## Next capsule colors.
var next_color_a: int = 0
var next_color_b: int = 1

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
var state_timer: float = 0.0
var anim_time: float = 0.0

## Horizontal repeat (DAS/ARR).
var move_dir: int = 0
var das_timer: float = 0.0
var arr_timer: float = 0.0

## Active clear list & visual effects.
var clearing_cells: Array[Vector2i] = []
var particles: Array[Dictionary] = []
var delayed_pops: Array[Dictionary] = []
var popups: Array[Dictionary] = []
var action_lines: Array[Dictionary] = []
var shake_strength: float = 0.0

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Layout cache.
const PADDING: float = 28.0
const NECK_HEIGHT: float = 34.0

func _ready() -> void:
	rng.randomize()
	var total_w: float = GameConstants.COLS * GameConstants.CELL_SIZE + PADDING * 2.0
	var total_h: float = GameConstants.ROWS * GameConstants.CELL_SIZE + PADDING * 2.0 + NECK_HEIGHT
	custom_minimum_size = Vector2(total_w, total_h)
	size = custom_minimum_size
	_init_empty_grid()
	_roll_next_capsule()
	_set_state(GameConstants.State.READY)
	queue_redraw()


func start_new_game(start_level: int = 1) -> void:
	level = clampi(start_level, 1, 20)
	score = 0
	fever = 0.0
	chain_count = 0
	particles.clear()
	delayed_pops.clear()
	popups.clear()
	action_lines.clear()
	clearing_cells.clear()
	_setup_level(level)


func start_next_level() -> void:
	level = mini(20, level + 1)
	chain_count = 0
	clearing_cells.clear()
	_setup_level(level)


func toggle_pause() -> void:
	if state == GameConstants.State.PAUSED:
		_set_state(pre_pause_state)
	elif state == GameConstants.State.THROWING or state == GameConstants.State.FALLING or state == GameConstants.State.CLEARING or state == GameConstants.State.CASCADING:
		pre_pause_state = state
		_set_state(GameConstants.State.PAUSED)


func _setup_level(target_level: int) -> void:
	_init_empty_grid()
	next_pair_id = 1
	fever = 0.0
	_generate_viruses(target_level)
	_roll_next_capsule()
	_spawn_capsule()
	_emit_stats()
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
	# Keep top rows clear; viruses sit lower on early levels and climb higher later.
	var max_height: int = mini(13, 10 + int((target_level - 1) / 3.0))
	var min_row: int = GameConstants.ROWS - max_height
	var placed: int = 0
	var attempts: int = 0

	while placed < target_count and attempts < target_count * 40:
		attempts += 1
		var r: int = rng.randi_range(min_row, GameConstants.ROWS - 1)
		var c: int = rng.randi_range(0, GameConstants.COLS - 1)
		if grid[r][c]["kind"] != GameConstants.CellKind.EMPTY:
			continue

		var color: int = placed % 3
		if _would_create_run(r, c, color, 3):
			# Try the other two colors before skipping this spot.
			var found: bool = false
			for offset in range(1, 3):
				var alt: int = (color + offset) % 3
				if not _would_create_run(r, c, alt, 3):
					color = alt
					found = true
					break
			if not found:
				continue

		grid[r][c] = {
			"kind": GameConstants.CellKind.VIRUS,
			"color": color,
			"pair_id": 0,
		}
		placed += 1

	viruses_left = placed


func _would_create_run(r: int, c: int, color: int, run_len: int) -> bool:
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


func _roll_next_capsule() -> void:
	next_color_a = rng.randi_range(0, 2)
	next_color_b = rng.randi_range(0, 2)
	next_capsule_changed.emit(next_color_a, next_color_b)


func _spawn_capsule() -> void:
	cap_color_a = next_color_a
	cap_color_b = next_color_b
	cap_col = GameConstants.SPAWN_COL
	cap_row = GameConstants.SPAWN_ROW
	cap_rot = 0
	visual_rot_angle = 0.0
	fall_timer = 0.0
	lock_timer = 0.0
	lock_resets = 0
	lowest_cap_row = cap_row
	chain_count = 0
	_roll_next_capsule()

	if not _can_place(cap_col, cap_row, cap_rot):
		_set_state(GameConstants.State.GAME_OVER)
		return

	# Stage 1: launch high off the top of the screen from the lower-right behind the UI.
	# Stage 2: drop straight down into the center of the bottle neck (never clipping through the rim).
	var p0: Vector2 = _cell_center(cap_col, cap_row)
	var p1: Vector2 = _cell_center(cap_col + 1, cap_row)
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
	var offsets: Array[Vector2i] = _get_capsule_offsets(rot)
	return [
		Vector2i(col + offsets[0].x, row + offsets[0].y),
		Vector2i(col + offsets[1].x, row + offsets[1].y),
	]


func _is_inside(col: int, row: int) -> bool:
	return col >= 0 and col < GameConstants.COLS and row >= 0 and row < GameConstants.ROWS


func _can_place(col: int, row: int, rot: int) -> bool:
	var cells: Array[Vector2i] = _get_capsule_cells(col, row, rot)
	for cell in cells:
		if not _is_inside(cell.x, cell.y):
			return false
		if grid[cell.y][cell.x]["kind"] != GameConstants.CellKind.EMPTY:
			return false
	return true


func _process(delta: float) -> void:
	anim_time += delta
	_update_fx(delta)

	if state == GameConstants.State.PAUSED:
		queue_redraw()
		return

	# Gentle fever cooling outside active clears.
	if fever > 0.0 and state == GameConstants.State.FALLING:
		fever = maxf(0.0, fever - delta * 2.4)
		_emit_stats()

	match state:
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
			if state_timer >= GameConstants.CASCADE_INTERVAL:
				state_timer = 0.0
				_step_cascade()

	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()
		return

	if state != GameConstants.State.FALLING:
		return

	if event.is_action_pressed("move_left"):
		if move_dir != -1:
			move_dir = -1
			das_timer = 0.0
			arr_timer = 0.0
			_try_move(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_right"):
		if move_dir != 1:
			move_dir = 1
			das_timer = 0.0
			arr_timer = 0.0
			_try_move(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_released("move_left") and move_dir == -1:
		move_dir = 1 if Input.is_action_pressed("move_right") else 0
	elif event.is_action_released("move_right") and move_dir == 1:
		move_dir = -1 if Input.is_action_pressed("move_left") else 0
	elif event.is_action_pressed("rotate_cw"):
		_try_rotate(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("rotate_ccw"):
		_try_rotate(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("hard_drop"):
		_hard_drop()
		get_viewport().set_input_as_handled()


func _process_falling(delta: float) -> void:
	# Handle horizontal hold (DAS/ARR).
	if move_dir != 0:
		das_timer += delta
		if das_timer >= GameConstants.DAS_DELAY:
			arr_timer += delta
			if arr_timer >= GameConstants.ARR_INTERVAL:
				arr_timer = 0.0
				_try_move(move_dir, 0)

	# Gravity / soft drop.
	var soft: bool = Input.is_action_pressed("soft_drop")
	var interval: float = GameConstants.SOFT_DROP_INTERVAL if soft else GameConstants.get_fall_interval(level)
	# Fever pitch gently speeds up the drop slightly at high fever!
	if not soft and fever >= 50.0:
		interval *= 0.85

	if _can_place(cap_col, cap_row + 1, cap_rot):
		lock_timer = 0.0
		fall_timer += delta
		if fall_timer >= interval:
			fall_timer = 0.0
			cap_row += 1
			if cap_row > lowest_cap_row:
				lowest_cap_row = cap_row
				lock_resets = 0
			if soft:
				score += 1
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
			MenuSfx.play_move()
			_reset_lock_delay()
		return true
	return false


func _try_rotate(dir: int) -> void:
	var new_rot: int = (cap_rot + dir + 4) % 4
	# Try in-place, then left kick, right kick, up kick.
	var kicks: Array[Vector2i] = [
		Vector2i(0, 0),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(0, -1),
	]
	for kick in kicks:
		if _can_place(cap_col + kick.x, cap_row + kick.y, new_rot):
			cap_col += kick.x
			cap_row += kick.y
			cap_rot = new_rot
			MenuSfx.play_rotate()
			_reset_lock_delay()
			return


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
	var colors: Array[int] = [cap_color_a, cap_color_b]
	for i in range(2):
		var p_top: Vector2 = _cell_center(start_cells[i].x, start_cells[i].y)
		var p_bot: Vector2 = _cell_center(end_cells[i].x, end_cells[i].y)
		action_lines.append({
			"x": p_top.x,
			"y_top": p_top.y,
			"y_bot": p_bot.y,
			"width": GameConstants.CELL_SIZE * 0.78,
			"alpha": 0.42,
			"color": GameConstants.COLORS_LIGHT[colors[i]],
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
	var pid: int = next_pair_id
	next_pair_id += 1

	grid[cells[0].y][cells[0].x] = {
		"kind": GameConstants.CellKind.HALF,
		"color": cap_color_a,
		"pair_id": pid,
	}
	grid[cells[1].y][cells[1].x] = {
		"kind": GameConstants.CellKind.HALF,
		"color": cap_color_b,
		"pair_id": pid,
	}

	if not from_hard_drop:
		MenuSfx.play_lock()
	_emit_stats()
	_check_matches_or_spawn()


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
				for k in range(r, end_r):
					marked[Vector2i(c, k)] = true
			r = end_r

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
		if is_virus:
			cleared_viruses += 1
		if cell["pair_id"] > 0:
			cleared_pair_ids[cell["pair_id"]] = true
		var world_p: Vector2 = _cell_center(pos.x, pos.y)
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

	var chain_mult: int = int(pow(2.0, float(chain_count - 1)))
	var points: int = clearing_cells.size() * GameConstants.MATCH_CELL_BONUS * chain_mult
	if cleared_viruses > 0:
		points += cleared_viruses * GameConstants.VIRUS_BASE_SCORE * chain_mult
		viruses_left = maxi(0, viruses_left - cleared_viruses)
		MenuSfx.play_virus_pop()

	score += points
	fever = minf(100.0, fever + 16.0 + float(cleared_viruses) * 14.0 + float(chain_count - 1) * 18.0)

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
	var base_color: Color = GameConstants.COLORS[clampi(color_idx, 0, 2)]
	var light_color: Color = GameConstants.COLORS_LIGHT[clampi(color_idx, 0, 2)]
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


func _set_state(new_state: GameConstants.State) -> void:
	state = new_state
	if new_state == GameConstants.State.STAGE_CLEAR:
		MenuSfx.play_stage_clear()
	elif new_state == GameConstants.State.GAME_OVER:
		MenuSfx.play_game_over()
	state_changed.emit(new_state)


func _emit_stats() -> void:
	stats_changed.emit(score, level, viruses_left, fever, chain_count)


## Debug helpers (invoked only when OS.is_debug_build() is true).
func debug_clear_all_viruses() -> void:
	if not OS.is_debug_build():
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
	if not OS.is_debug_build():
		return
	fever = 100.0
	_emit_stats()
	queue_redraw()


func debug_zero_fever() -> void:
	if not OS.is_debug_build():
		return
	fever = 0.0
	_emit_stats()
	queue_redraw()


func debug_trigger_game_over() -> void:
	if not OS.is_debug_build():
		return
	_set_state(GameConstants.State.GAME_OVER)
	queue_redraw()


func debug_skip_to_next_level() -> void:
	if not OS.is_debug_build():
		return
	start_next_level()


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

	_draw_bottle()
	_draw_action_lines()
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
		var glow_style := StyleBoxFlat.new()
		glow_style.bg_color = Color(1.0, 0.36, 0.30, glow_alpha * pulse)
		glow_style.set_corner_radius_all(34)
		draw_style_box(glow_style, Rect2(wall_l - 12.0, wall_t - 12.0, (wall_r - wall_l) + 24.0, (wall_b - wall_t) + 24.0))

	# Rounded bottle interior fill.
	var body_style := StyleBoxFlat.new()
	body_style.bg_color = Color(0.11, 0.09, 0.20, 0.96)
	body_style.set_corner_radius_all(int(corner_r))
	draw_style_box(body_style, Rect2(wall_l, wall_t, wall_r - wall_l, wall_b - wall_t))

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

	# Glass sheen stripe on left wall.
	draw_line(Vector2(o.x + 2.0, o.y + 28.0), Vector2(o.x + 2.0, o.y + h - 32.0), Color(1.0, 1.0, 1.0, 0.065), 6.0, true)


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
	# First draw bridges between connected capsule halves.
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			if cell["kind"] == GameConstants.CellKind.HALF and cell["pair_id"] > 0:
				var pid: int = cell["pair_id"]
				if c + 1 < GameConstants.COLS and grid[r][c + 1]["pair_id"] == pid:
					_draw_capsule_bridge(_cell_center(c, r), _cell_center(c + 1, r), cell["color"], grid[r][c + 1]["color"])
				if r + 1 < GameConstants.ROWS and grid[r + 1][c]["pair_id"] == pid:
					_draw_capsule_bridge(_cell_center(c, r), _cell_center(c, r + 1), cell["color"], grid[r + 1][c]["color"])

	# Then draw each cell body.
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = grid[r][c]
			match cell["kind"]:
				GameConstants.CellKind.VIRUS:
					_draw_virus(_cell_center(c, r), cell["color"], r * 7 + c * 13, Vector2i(c, r))
				GameConstants.CellKind.HALF, GameConstants.CellKind.SINGLE:
					_draw_pill_half(_cell_center(c, r), cell["color"], 1.0)


func _draw_ghost_capsule() -> void:
	var ghost_r: int = _get_ghost_row()
	if ghost_r == cap_row:
		return
	var cells: Array[Vector2i] = _get_capsule_cells(cap_col, ghost_r, cap_rot)
	var colors: Array[int] = [cap_color_a, cap_color_b]
	for i in range(2):
		var center: Vector2 = _cell_center(cells[i].x, cells[i].y)
		var col: Color = GameConstants.COLORS[colors[i]]
		col.a = 0.22
		draw_circle(center, GameConstants.CELL_SIZE * 0.36, col)
		var outline: Color = GameConstants.COLORS_LIGHT[colors[i]]
		outline.a = 0.38
		draw_arc(center, GameConstants.CELL_SIZE * 0.36, 0.0, TAU, 24, outline, 2.0)


func _draw_active_capsule() -> void:
	var cells: Array[Vector2i] = _get_capsule_cells(cap_col, cap_row, cap_rot)
	var center: Vector2 = (_cell_center(cells[0].x, cells[0].y) + _cell_center(cells[1].x, cells[1].y)) * 0.5
	var half_span: float = GameConstants.CELL_SIZE * 0.5
	# Flip vector matches cap_rot 0=(1,0), 1=(0,1), 2=(-1,0), 3=(0,-1) pointing from A to B.
	var dir: Vector2 = Vector2(cos(visual_rot_angle), sin(visual_rot_angle)) * half_span
	var p0: Vector2 = center - dir
	var p1: Vector2 = center + dir
	_draw_capsule_bridge(p0, p1, cap_color_a, cap_color_b)
	_draw_pill_half(p0, cap_color_a, 1.0)
	_draw_pill_half(p1, cap_color_b, 1.0)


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
	var la: Color = GameConstants.COLORS_LIGHT[cap_color_a]
	var lb: Color = GameConstants.COLORS_LIGHT[cap_color_b]
	ca.a = core_alpha
	cb.a = core_alpha
	da.a = core_alpha
	db.a = core_alpha

	canvas.draw_line(p0, center, ca, base_r * 1.9, true)
	canvas.draw_line(center, p1, cb, base_r * 1.9, true)
	canvas.draw_circle(p0, base_r, da)
	canvas.draw_circle(p0 + Vector2(0.0, -1.5 * scale_f), base_r * 0.86, ca)
	canvas.draw_circle(p0 + Vector2(-base_r * 0.28, -base_r * 0.3), base_r * 0.25, Color(la.r, la.g, la.b, 0.72 * core_alpha))
	canvas.draw_circle(p1, base_r, db)
	canvas.draw_circle(p1 + Vector2(0.0, -1.5 * scale_f), base_r * 0.86, cb)
	canvas.draw_circle(p1 + Vector2(-base_r * 0.28, -base_r * 0.3), base_r * 0.25, Color(lb.r, lb.g, lb.b, 0.72 * core_alpha))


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


func _get_virus_emote(grid_pos: Vector2i) -> int:
	# 0 = idle/signature, 1 = panicked/scared, 2 = smug/laughing
	if state == GameConstants.State.GAME_OVER:
		return 2
	if clearing_cells.has(grid_pos):
		return 1
	if fever >= 75.0:
		return 1
	if state == GameConstants.State.FALLING:
		var cells: Array[Vector2i] = _get_capsule_cells(cap_col, cap_row, cap_rot)
		var colors: Array[int] = [cap_color_a, cap_color_b]
		var my_color: int = grid[grid_pos.y][grid_pos.x]["color"]
		for i in range(2):
			if colors[i] == my_color and abs(cells[i].x - grid_pos.x) <= 1 and grid_pos.y >= cells[i].y and grid_pos.y - cells[i].y <= 4:
				return 1
	return 0


func _draw_virus(center: Vector2, color_idx: int, seed_offset: int, grid_pos: Vector2i) -> void:
	var emote: int = _get_virus_emote(grid_pos)
	var base_phase: float = anim_time + float(seed_offset) * 0.65
	var phase: float
	var jitter_x: float = 0.0
	var bob: float = 0.0
	var squash: float = 1.0
	var flare: float = 1.0

	if emote == 1:
		# Threatened / panicked: frantic quiver + flared spikes.
		phase = base_phase * 12.5
		jitter_x = sin(phase * 2.9) * 1.6
		bob = sin(phase) * 1.4
		squash = 1.0 + sin(phase * 2.0) * 0.11
		flare = 1.14
	elif emote == 2:
		# Game Over smug bounce.
		phase = base_phase * 6.5
		bob = sin(phase) * 2.6
		squash = 1.0 + sin(phase * 2.0) * 0.10
		flare = 1.06
	else:
		# Distinct idle personalities (pure body language!):
		match color_idx:
			0: # Covid: ANGRY / SEETHING (randomly spaced clench-trembles alternating with side-to-side head shakes)
				phase = base_phase * 4.5
				var window_idx: int = int(floor((anim_time + float(seed_offset) * 1.13) / 3.4))
				var local_t: float = fposmod(anim_time + float(seed_offset) * 1.13, 3.4)
				# Pseudo-random delay and mode per cell window so viruses never sync up.
				var h: float = fposmod(sin(float(window_idx * 127 + seed_offset * 311)) * 43758.5453, 1.0)
				var h2: float = fposmod(sin(float(window_idx * 269 + seed_offset * 193)) * 12731.231, 1.0)
				var start_delay: float = 0.35 + h * 1.55
				var dur: float = 0.95
				if local_t >= start_delay and local_t < start_delay + dur:
					var u: float = (local_t - start_delay) / dur
					var env: float = sin(u * PI)
					if h2 < 0.60:
						# Idle A: tight clench inward + trembling harder at peak compression.
						var clench: float = pow(env, 1.2)
						squash = 1.0 - clench * 0.14
						flare = 1.0 - clench * 0.16
						jitter_x = sin(anim_time * 46.0 + float(seed_offset)) * clench * 2.2
						bob = sin(anim_time * 34.0 + float(seed_offset)) * clench * 0.8
					else:
						# Idle B: grumpy side-to-side "nah" head shake.
						jitter_x = sin(u * TAU * 3.0) * env * 2.6
						squash = 1.0 - env * 0.04
						flare = 1.0 - env * 0.06
				else:
					# Calm breathing between outbursts.
					squash = 1.0 + sin(base_phase * 2.2) * 0.03
					flare = 1.0
			1: # Flu: EBULLIENT / HYPER (randomly alternates between bubbly double-hop & carefree figure-8 dance)
				phase = base_phase * 6.2
				var flu_win: int = int(floor((anim_time + float(seed_offset) * 0.91) / 3.8))
				var flu_h: float = fposmod(sin(float(flu_win * 197 + seed_offset * 409)) * 28411.732, 1.0)
				if flu_h < 0.55:
					# Idle A: bubbly double-hop bounce + lively wiggle.
					bob = -absf(sin(phase)) * 3.6
					squash = 1.0 + sin(phase * 2.0) * 0.085
					flare = 1.02 + absf(sin(phase)) * 0.05
				else:
					# Idle B: carefree Lissajous figure-8 dance!
					var fig_t: float = base_phase * 3.2
					jitter_x = sin(fig_t) * 2.8
					bob = sin(fig_t * 2.0) * 1.9
					squash = 1.0 + sin(fig_t * 2.0) * 0.055
					flare = 1.04 + absf(sin(fig_t)) * 0.04
			_: # Adenovirus: LAZY / CHILL (slow heavy sleepy breathing)
				phase = base_phase * 1.9
				bob = sin(phase) * 1.3 + 1.2
				squash = 1.0 + sin(phase) * 0.045
				flare = 0.98

	var pos: Vector2 = center + Vector2(jitter_x, bob)
	var r: float = GameConstants.CELL_SIZE * 0.34 * squash

	var col: Color = GameConstants.COLORS[color_idx]
	var dark: Color = GameConstants.COLORS_DARK[color_idx]
	var light: Color = GameConstants.COLORS_LIGHT[color_idx]

	match color_idx:
		0: # Red / Coral: SARS-CoV-2 (crown of chunky club spikes + coiled RNA ring)
			for i in range(8):
				var a: float = float(i) * (TAU / 8.0) + sin(phase * 0.45) * (0.28 if emote == 1 else 0.14)
				var dir: Vector2 = Vector2(cos(a), sin(a))
				var stalk_start: Vector2 = pos + dir * (r * 0.72)
				var stalk_end: Vector2 = pos + dir * (r * 1.18 * flare)
				draw_line(stalk_start, stalk_end, dark, 3.0, true)
				draw_circle(stalk_end, 4.0, dark)
				draw_circle(stalk_end, 2.7, col)
			draw_circle(pos, r, dark)
			draw_circle(pos, r * 0.85, col)
			# Internal coiled RNA ring motif.
			draw_arc(pos, r * 0.44, phase * 0.5, phase * 0.5 + PI * 1.45, 14, Color(dark.r, dark.g, dark.b, 0.55), 2.2)
			draw_circle(pos + Vector2(-r * 0.30, -r * 0.32), 2.8, Color(light.r, light.g, light.b, 0.65))

		1: # Yellow / Amber: Influenza (Flu) — tilted ovoid, alternating HA & NA, 8 RNA segments inside
			var tilt: float = sin(phase * (1.5 if emote == 1 else 0.7)) * (0.24 if emote == 1 else 0.14)
			draw_set_transform(pos, tilt, Vector2.ONE)
			var rx: float = r * 1.06
			var ry: float = r * 0.78
			for i in range(10):
				var a: float = float(i) * (TAU / 10.0)
				var base := Vector2(cos(a) * rx * 0.82, sin(a) * ry * 0.82)
				var tip := Vector2(cos(a) * (rx + 5.2 * flare), sin(a) * (ry + 5.2 * flare))
				draw_line(base, tip, dark, 2.5, true)
				if i % 2 == 0:
					var perp := Vector2(-sin(a), cos(a)) * 2.8
					draw_colored_polygon(PackedVector2Array([
						tip + Vector2(cos(a), sin(a)) * 2.2,
						tip - Vector2(cos(a), sin(a)) * 1.8 + perp,
						tip - Vector2(cos(a), sin(a)) * 1.8 - perp,
					]), col)
				else:
					var perp := Vector2(-sin(a), cos(a)) * 3.0
					draw_line(tip - perp, tip + perp, dark, 3.6, true)
					draw_line(tip - perp, tip + perp, col, 2.0, true)
			var pts := PackedVector2Array()
			var pts_in := PackedVector2Array()
			for i in range(16):
				var a: float = float(i) * (TAU / 16.0)
				pts.append(Vector2(cos(a) * rx, sin(a) * ry))
				pts_in.append(Vector2(cos(a) * rx * 0.86, sin(a) * ry * 0.84))
			draw_colored_polygon(pts, dark)
			draw_colored_polygon(pts_in, col)
			# Easter egg: 8 tiny RNA segments inside Flu!
			var seg_col := Color(dark.r, dark.g, dark.b, 0.50)
			for s in range(4):
				var sx: float = (float(s) - 1.5) * 4.2
				draw_line(Vector2(sx, -4.5), Vector2(sx, -0.8), seg_col, 2.0, true)
				draw_line(Vector2(sx, 1.2), Vector2(sx, 4.8), seg_col, 2.0, true)
			draw_circle(Vector2(-rx * 0.34, -ry * 0.36), 2.6, Color(light.r, light.g, light.b, 0.65))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		_: # Mint / Cyan: Adenovirus (faceted icosahedron + long knobbed antenna fibers)
			var sides: int = 6
			var rot: float = phase * (0.35 if emote == 1 else 0.14)
			var verts := PackedVector2Array()
			var verts_in := PackedVector2Array()
			for i in range(sides):
				var a: float = float(i) * (TAU / float(sides)) + rot
				var dir: Vector2 = Vector2(cos(a), sin(a))
				var tip: Vector2 = pos + dir * (r * 1.30 * flare)
				draw_line(pos + dir * (r * 0.72), tip, dark, 2.2, true)
				draw_circle(tip, 2.8, light)
				draw_arc(tip, 2.8, 0.0, TAU, 10, dark, 1.1)
				verts.append(pos + dir * (r * 0.92))
				verts_in.append(pos + dir * (r * 0.76))
			draw_colored_polygon(verts, dark)
			draw_colored_polygon(verts_in, col)
			# Crisp geometric icosahedron inner facets.
			var facet_col := Color(light.r, light.g, light.b, 0.32)
			for i in range(3):
				var v0: Vector2 = pos + Vector2(cos(rot + float(i) * TAU / 3.0), sin(rot + float(i) * TAU / 3.0)) * (r * 0.72)
				draw_line(pos, v0, facet_col, 1.8, true)
			var tri := PackedVector2Array()
			for i in range(3):
				var a: float = rot + float(i) * (TAU / 3.0) + PI / 3.0
				tri.append(pos + Vector2(cos(a), sin(a)) * (r * 0.42))
			draw_colored_polygon(tri, Color(dark.r, dark.g, dark.b, 0.30))
			draw_circle(pos + Vector2(-r * 0.26, -r * 0.30), 2.4, Color(light.r, light.g, light.b, 0.65))


func _draw_clearing_flash() -> void:
	if clearing_cells.is_empty():
		return
	var progress: float = clampf(state_timer / GameConstants.CLEAR_DURATION, 0.0, 1.0)
	var pulse: float = 0.5 + 0.5 * sin(anim_time * 36.0)
	for pos in clearing_cells:
		var center: Vector2 = _cell_center(pos.x, pos.y)
		var r: float = GameConstants.CELL_SIZE * 0.42 * lerpf(1.0, 0.55, progress)
		# Soft rounded pop ring + warm translucent core instead of a harsh square.
		draw_circle(center, r, Color(1.0, 1.0, 1.0, (0.28 + 0.34 * pulse) * (1.0 - progress * 0.5)))
		draw_arc(center, r * 1.12, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.55 * (1.0 - progress)), 2.5)


func _draw_action_lines() -> void:
	for line in action_lines:
		var t: float = clampf(line["life"] / line["max_life"], 0.0, 1.0)
		var fade: float = t * t
		var col: Color = line["color"]
		col.a = float(line["alpha"]) * fade
		var x: float = float(line["x"])
		var y_top: float = float(line["y_top"])
		var y_bot: float = float(line["y_bot"])
		var w: float = float(line["width"])
		draw_line(Vector2(x, y_top), Vector2(x, y_bot), col, w, true)
		draw_circle(Vector2(x, y_top), w * 0.5, col)
		draw_circle(Vector2(x, y_bot), w * 0.5, col)


func _draw_particles() -> void:
	for p in particles:
		var t: float = 1.0 - clampf(p["life"] / p["max_life"], 0.0, 1.0)
		var inv: float = 1.0 - t
		var ease_out: float = 1.0 - pow(inv, 2.5)
		var pos: Vector2 = p["pos"]
		var r: float = lerpf(float(p["r_start"]), float(p["r_end"]), ease_out)
		var col: Color = p["color"]
		var light: Color = p["light"]

		# Thin expanding soap-bubble shell.
		var ring_col: Color = light.lerp(Color.WHITE, 0.35)
		ring_col.a = 0.85 * inv
		draw_arc(pos, r, 0.0, TAU, 28, ring_col, maxf(1.2, 4.2 * inv), true)

		# Subtle translucent interior tint early in the pop.
		if t < 0.45:
			var fill_col: Color = col
			fill_col.a = 0.24 * (1.0 - t / 0.45)
			draw_circle(pos, r * 0.96, fill_col)

		# Tiny glossy bubble highlight arc on upper-left.
		if t < 0.65:
			var hi_col := Color(1.0, 1.0, 1.0, 0.72 * (1.0 - t / 0.65))
			draw_arc(pos, r * 0.72, PI * 1.12, PI * 1.48, 8, hi_col, maxf(1.0, 2.6 * inv), true)

		# Crisp little radial pop ticks right at the rim as it bursts.
		var drops: int = int(p["droplets"])
		var a_off: float = float(p["angle_offset"])
		var tick_col: Color = light
		tick_col.a = 0.78 * inv
		for i in range(drops):
			var a: float = a_off + float(i) * (TAU / float(drops))
			var dir := Vector2(cos(a), sin(a))
			var d_inner: float = r + 2.0 + t * 4.0
			var d_outer: float = d_inner + 4.5 * inv
			draw_line(pos + dir * d_inner, pos + dir * d_outer, tick_col, maxf(1.2, 2.4 * inv), true)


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
