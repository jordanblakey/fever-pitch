class_name CpuPlayer
extends Node

## Heuristic AI opponent that evaluates (col, rot) landings and drives a Board via virtual inputs.

var board: Board = null
var difficulty: int = GameConstants.CpuDifficulty.NORMAL
var rng := RandomNumberGenerator.new()

var _planned: bool = false
var _target_col: int = 3
var _target_rot: int = 0
var _rot_steps_remaining: int = 0
var _use_hard_drop: bool = false
var _think_timer: float = 0.0
var _action_timer: float = 0.0


func _ready() -> void:
	rng.randomize()


func reset_plan() -> void:
	_planned = false
	_rot_steps_remaining = 0
	_think_timer = 0.0
	_action_timer = 0.0
	if board != null:
		board.cpu_set_soft_drop(false)


func _process(delta: float) -> void:
	if board == null or board.state == GameConstants.State.PAUSED:
		return
	if board.state != GameConstants.State.FALLING:
		if _planned:
			reset_plan()
		return

	if not _planned:
		_plan_best_move()
		_planned = true
		_think_timer = _get_think_delay()
		_action_timer = 0.0
		return

	if _think_timer > 0.0:
		_think_timer -= delta
		return

	_action_timer += delta
	var interval: float = _get_action_interval()
	var steps: int = 0
	while _action_timer >= interval and steps < 8 and board.state == GameConstants.State.FALLING:
		_action_timer -= interval
		steps += 1

		var target_is_vert: bool = (_target_rot == 1 or _target_rot == 3) and not board.cap_is_antibody
		if target_is_vert and _rot_steps_remaining != 0:
			var travel_col: int = mini(_target_col, GameConstants.COLS - 2)
			if board.cap_col < travel_col:
				if board.cpu_move_right():
					continue
			elif board.cap_col > travel_col:
				if board.cpu_move_left():
					continue
			if board.cap_row < 1 and board.cap_col != 3 and board.cap_col != 4:
				board.cpu_set_soft_drop(true)
				break
			board.cpu_set_soft_drop(false)
			if _rot_steps_remaining > 0:
				board.cpu_rotate_cw()
				_rot_steps_remaining -= 1
			else:
				board.cpu_rotate_ccw()
				_rot_steps_remaining += 1
			continue

		if _rot_steps_remaining != 0 and not board.cap_is_antibody:
			if _rot_steps_remaining > 0:
				board.cpu_rotate_cw()
				_rot_steps_remaining -= 1
			else:
				board.cpu_rotate_ccw()
				_rot_steps_remaining += 1
			continue

		if board.cap_col < _target_col:
			if not board.cpu_move_right():
				_finish_drop()
				break
			continue
		elif board.cap_col > _target_col:
			if not board.cpu_move_left():
				_finish_drop()
				break
			continue

		_finish_drop()
		break


func _finish_drop() -> void:
	if _use_hard_drop:
		board.cpu_hard_drop()
	else:
		board.cpu_set_soft_drop(true)


func _get_think_delay() -> float:
	var swap_extra: float = 0.0
	if GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP:
		swap_extra = 0.10 if difficulty == GameConstants.CpuDifficulty.CHILL else (0.05 if difficulty == GameConstants.CpuDifficulty.NORMAL else 0.04)
	match difficulty:
		GameConstants.CpuDifficulty.CHILL:
			return 0.45 + swap_extra
		GameConstants.CpuDifficulty.AGGRESSIVE:
			return 0.12 + swap_extra
		_:
			return 0.16 + swap_extra


func _get_action_interval() -> float:
	match difficulty:
		GameConstants.CpuDifficulty.CHILL:
			return 0.11
		GameConstants.CpuDifficulty.AGGRESSIVE:
			return 0.045
		_:
			return 0.055


func _get_live_strains() -> Array[int]:
	var live: Array[int] = []
	for c in range(GameConstants.get_active_color_count()):
		if c < board.eradicated_colors.size() and not board.eradicated_colors[c]:
			live.append(c)
	return live


func _get_swapped_colors(rot_steps: int, live: Array[int]) -> Array[int]:
	var ca: int = board.cap_color_a
	var cb: int = board.cap_color_b
	if live.size() > 1 and rot_steps != 0:
		var idx_a: int = live.find(ca)
		if idx_a >= 0:
			ca = live[posmod(idx_a + rot_steps, live.size())]
		var idx_b: int = live.find(cb)
		if idx_b >= 0:
			cb = live[posmod(idx_b + rot_steps, live.size())]
	return [ca, cb, board.cap_color_c]


func _plan_best_move() -> void:
	var candidates: Array[Dictionary] = []
	var pre_stats: Dictionary = _measure_board_state(board.grid)
	var is_strain_swap: bool = (GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP and not board.cap_is_antibody)

	if is_strain_swap:
		var live: Array[int] = _get_live_strains()
		var steps_list: Array[int] = [0, 1, 2]
		if difficulty == GameConstants.CpuDifficulty.NORMAL:
			steps_list = [-1, 0, 1, 2]
		elif difficulty == GameConstants.CpuDifficulty.AGGRESSIVE:
			steps_list = [-2, -1, 0, 1, 2, 3, 4, 5]
		for k in steps_list:
			var rot: int = posmod(board.cap_rot + k, 4)
			var cols_k: Array[int] = _get_swapped_colors(k, live)
			for col in range(GameConstants.COLS):
				if not _is_horizontally_reachable(col, rot):
					continue
				var r: int = GameConstants.SPAWN_ROW
				while board.can_place_at(col, r + 1, rot):
					r += 1
				var eval_res: Dictionary = _evaluate_landing(col, r, rot, pre_stats, cols_k)
				candidates.append({
					"col": col,
					"rot": rot,
					"rot_steps": k,
					"score": float(eval_res["score"]),
					"sim": eval_res.get("sim", [])
				})
	else:
		var rot_count: int = 1 if board.cap_is_antibody else 4
		for rot in range(rot_count):
			var cw_k: int = posmod(rot - board.cap_rot, 4)
			if cw_k == 3:
				cw_k = -1
			for col in range(GameConstants.COLS):
				if not _is_horizontally_reachable(col, rot):
					continue
				var r: int = GameConstants.SPAWN_ROW
				while board.can_place_at(col, r + 1, rot):
					r += 1
				var eval_res: Dictionary = _evaluate_landing(col, r, rot, pre_stats)
				candidates.append({
					"col": col,
					"rot": rot,
					"rot_steps": cw_k,
					"score": float(eval_res["score"]),
					"sim": eval_res.get("sim", [])
				})

	if candidates.is_empty():
		_target_col = board.cap_col
		_target_rot = board.cap_rot
		_rot_steps_remaining = 0
		_use_hard_drop = false
		return

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))

	# 2-ply next-capsule lookahead for Hyper (AGGRESSIVE).
	if difficulty == GameConstants.CpuDifficulty.AGGRESSIVE and not board.cap_is_antibody and not board.next_is_antibody:
		var beam_n: int = mini(4, candidates.size())
		for i in range(beam_n):
			var sim_grid: Array = candidates[i]["sim"]
			if not sim_grid.is_empty():
				candidates[i]["score"] = float(candidates[i]["score"]) + 0.55 * _best_next_clear_bonus(sim_grid)
		candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))

	var in_danger: bool = false
	var top_occ_pre: Array = pre_stats["top_occ"]
	for c in range(GameConstants.COLS):
		if int(top_occ_pre[c]) <= 5:
			in_danger = true
			break

	var pick_idx: int = 0
	var mistake_p: float = 0.24 if difficulty == GameConstants.CpuDifficulty.CHILL else (0.0 if in_danger else (0.06 if difficulty == GameConstants.CpuDifficulty.NORMAL else 0.0))
	if candidates.size() > 1 and rng.randf() < mistake_p:
		var max_alt: int = 3 if difficulty == GameConstants.CpuDifficulty.CHILL else 1
		pick_idx = rng.randi_range(0, mini(max_alt, candidates.size() - 1))

	_target_col = int(candidates[pick_idx]["col"])
	_target_rot = int(candidates[pick_idx]["rot"])
	_rot_steps_remaining = int(candidates[pick_idx].get("rot_steps", 0))

	var hd_p: float = 0.05 if difficulty == GameConstants.CpuDifficulty.CHILL else (0.50 if difficulty == GameConstants.CpuDifficulty.NORMAL else 0.55)
	_use_hard_drop = (rng.randf() < hd_p)


func _copy_grid(src_grid: Array) -> Array:
	var sim: Array = []
	for r in range(GameConstants.ROWS):
		var row_arr: Array = []
		for c in range(GameConstants.COLS):
			var src: Dictionary = src_grid[r][c]
			row_arr.append({"kind": int(src["kind"]), "color": int(src["color"]), "pair_id": int(src["pair_id"])})
		sim.append(row_arr)
	return sim


func _measure_board_state(grid: Array) -> Dictionary:
	var virus_count: int = 0
	var buried_blockers: int = 0
	var col_has_virus: Array[bool] = []
	var top_occ: Array[int] = []
	for c in range(GameConstants.COLS):
		var seen_occ: int = 0
		var top_r: int = GameConstants.ROWS
		var has_v: bool = false
		for r in range(GameConstants.ROWS):
			var kind: int = int(grid[r][c]["kind"])
			if kind != GameConstants.CellKind.EMPTY:
				if top_r == GameConstants.ROWS:
					top_r = r
				if kind == GameConstants.CellKind.VIRUS:
					virus_count += 1
					has_v = true
					buried_blockers += seen_occ
				seen_occ += 1
		col_has_virus.append(has_v)
		top_occ.append(top_r)
	return {"viruses": virus_count, "buried": buried_blockers, "col_has_virus": col_has_virus, "top_occ": top_occ}


func _evaluate_landing(col: int, row: int, rot: int, pre_stats: Dictionary, colors_override: Array[int] = []) -> Dictionary:
	var cells: Array[Vector2i] = board.get_capsule_cells_for(col, row, rot)
	if board.cap_is_antibody:
		var target_c: int = board.get_antibody_target_for(cells)
		if target_c < 0:
			return {"score": -200.0}
		var v_hits: int = 0
		var total_hits: int = 0
		for r in range(GameConstants.ROWS):
			for c in range(GameConstants.COLS):
				var cell: Dictionary = board.grid[r][c]
				if int(cell["color"]) == target_c:
					total_hits += 1
					if int(cell["kind"]) == GameConstants.CellKind.VIRUS:
						v_hits += 1
		return {"score": float(v_hits) * 240.0 + float(total_hits) * 28.0}

	var sim: Array = _copy_grid(board.grid)
	var colors: Array[int] = [board.cap_color_a, board.cap_color_b, board.cap_color_c]
	if not colors_override.is_empty():
		colors = colors_override
	for i in range(cells.size()):
		var p: Vector2i = cells[i]
		if p.y < 0 or p.y >= GameConstants.ROWS or p.x < 0 or p.x >= GameConstants.COLS:
			return {"score": -999.0}
		sim[p.y][p.x] = {"kind": GameConstants.CellKind.HALF, "color": colors[i], "pair_id": 99999}

	var sim_res: Dictionary = _sim_clear_and_cascade(sim)
	var v_cleared: int = int(sim_res["viruses"])
	var total_cleared: int = int(sim_res["total"])
	var chains: int = int(sim_res["chains"])
	var uncovered: int = int(sim_res["uncovered"])
	var pre_viruses: int = int(pre_stats["viruses"])
	var pre_buried: int = int(pre_stats["buried"])

	var post_stats: Dictionary = _measure_board_state(sim)
	var post_buried: int = int(post_stats["buried"])
	var buried_delta: int = post_buried - pre_buried
	var bury_weight: float = 34.0 if pre_viruses <= 6 else 20.0

	var chain_w: float = 210.0 if difficulty == GameConstants.CpuDifficulty.AGGRESSIVE else 150.0
	var clear_score: float = float(v_cleared) * 260.0 + float(total_cleared) * 44.0 + float(maxi(0, chains - 1)) * chain_w + float(uncovered) * 95.0
	if pre_viruses > 0 and v_cleared >= pre_viruses:
		clear_score += 2000.0

	# Post-clear board health: height/neck safety, buried virus penalty, and open 2/3-in-a-row setups.
	var top_occ: Array = post_stats["top_occ"]
	var col_has_virus: Array = post_stats["col_has_virus"]
	var danger_penalty: float = 0.0
	for c in range(GameConstants.COLS):
		var tr: int = int(top_occ[c])
		if tr <= 4:
			var d: float = float(5 - tr)
			danger_penalty += d * d * 42.0
			if c == 3 or c == 4:
				danger_penalty += 180.0
		elif tr < 11:
			danger_penalty += float(11 - tr) * (4.0 if bool(col_has_virus[c]) else 7.0)

	var setup_bonus: float = _score_open_setups(sim, top_occ, col_has_virus)
	var total_score: float = clear_score + setup_bonus - float(buried_delta) * bury_weight - danger_penalty + rng.randf_range(-1.5, 1.5)
	return {"score": total_score, "sim": sim}


func _score_open_setups(sim: Array, top_occ: Array, col_has_virus: Array) -> float:
	var bonus: float = 0.0
	# Horizontal 2- and 3-in-a-row runs with reachable open ends.
	for r in range(GameConstants.ROWS):
		var c: int = 0
		while c < GameConstants.COLS:
			var color: int = int(sim[r][c]["color"])
			if color < 0:
				c += 1
				continue
			var end_c: int = c + 1
			var v_cnt: int = 1 if int(sim[r][c]["kind"]) == GameConstants.CellKind.VIRUS else 0
			while end_c < GameConstants.COLS and int(sim[r][end_c]["color"]) == color:
				if int(sim[r][end_c]["kind"]) == GameConstants.CellKind.VIRUS:
					v_cnt += 1
				end_c += 1
			var run_len: int = end_c - c
			if run_len == 2 or run_len == 3:
				var open_ends: int = 0
				var directly_reachable: bool = false
				for ec in [c - 1, end_c]:
					if ec >= 0 and ec < GameConstants.COLS and int(sim[r][ec]["kind"]) == GameConstants.CellKind.EMPTY:
						open_ends += 1
						if r <= int(top_occ[ec]):
							directly_reachable = true
				if open_ends > 0:
					if run_len == 3:
						bonus += (115.0 if directly_reachable else 70.0) + float(v_cnt) * 45.0
					elif v_cnt > 0:
						bonus += (28.0 if directly_reachable else 16.0) + float(v_cnt) * 14.0
			c = end_c

	# Vertical 2- and 3-in-a-row runs open at the top.
	for c in range(GameConstants.COLS):
		var r: int = 0
		while r < GameConstants.ROWS:
			var color: int = int(sim[r][c]["color"])
			if color < 0:
				r += 1
				continue
			var end_r: int = r + 1
			var v_cnt: int = 1 if int(sim[r][c]["kind"]) == GameConstants.CellKind.VIRUS else 0
			while end_r < GameConstants.ROWS and int(sim[end_r][c]["color"]) == color:
				if int(sim[end_r][c]["kind"]) == GameConstants.CellKind.VIRUS:
					v_cnt += 1
				end_r += 1
			var run_len: int = end_r - r
			if (run_len == 2 or run_len == 3) and r > 0 and int(sim[r - 1][c]["kind"]) == GameConstants.CellKind.EMPTY:
				var top_clear: bool = (r == int(top_occ[c]))
				var over_virus: bool = bool(col_has_virus[c])
				if run_len == 3:
					bonus += (120.0 if top_clear else 65.0) + float(v_cnt) * 45.0 + (35.0 if over_virus and top_clear else 0.0)
				elif top_clear and (v_cnt > 0 or over_virus):
					bonus += 26.0 + float(v_cnt) * 16.0
			r = end_r

	return bonus


func _can_place_sim(sim: Array, col: int, row: int, rot: int) -> bool:
	var cells: Array[Vector2i] = board.get_capsule_cells_for(col, row, rot)
	for p in cells:
		if p.x < 0 or p.x >= GameConstants.COLS or p.y < 0 or p.y >= GameConstants.ROWS:
			return false
		if int(sim[p.y][p.x]["kind"]) != GameConstants.CellKind.EMPTY:
			return false
	return true


func _best_next_clear_bonus(sim_grid: Array) -> float:
	var best: float = 0.0
	var colors: Array[int] = [board.next_color_a, board.next_color_b, board.next_color_c]
	for rot in range(4):
		var start_r: int = 1 if (rot == 1 or rot == 3) else GameConstants.SPAWN_ROW
		for col in range(GameConstants.COLS):
			if not _can_place_sim(sim_grid, col, start_r, rot):
				continue
			var r: int = start_r
			while _can_place_sim(sim_grid, col, r + 1, rot):
				r += 1
			var cells: Array[Vector2i] = board.get_capsule_cells_for(col, r, rot)
			var has_adj: bool = false
			for i in range(cells.size()):
				var p: Vector2i = cells[i]
				var c_idx: int = colors[i]
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var np: Vector2i = p + d
					if np.x >= 0 and np.x < GameConstants.COLS and np.y >= 0 and np.y < GameConstants.ROWS:
						if int(sim_grid[np.y][np.x]["color"]) == c_idx:
							has_adj = true
							break
				if has_adj:
					break
			if not has_adj:
				continue
			var sim2: Array = _copy_grid(sim_grid)
			for i in range(cells.size()):
				var p: Vector2i = cells[i]
				sim2[p.y][p.x] = {"kind": GameConstants.CellKind.HALF, "color": colors[i], "pair_id": 99998}
			var res2: Dictionary = _sim_clear_and_cascade(sim2)
			var sc: float = float(res2["viruses"]) * 240.0 + float(res2["total"]) * 40.0 + float(maxi(0, int(res2["chains"]) - 1)) * 180.0 + float(res2["uncovered"]) * 80.0
			if sc > best:
				best = sc
	return best


func _is_horizontally_reachable(target_col: int, target_rot: int) -> bool:
	var start_c: int = GameConstants.SPAWN_COL
	if (target_rot == 1 or target_rot == 3) and not board.cap_is_antibody:
		var travel_col: int = mini(target_col, GameConstants.COLS - 2)
		if not board.can_place_at(start_c, GameConstants.SPAWN_ROW, 0):
			return false
		var step_h: int = 1 if travel_col > start_c else -1
		var ch: int = start_c
		while ch != travel_col:
			ch += step_h
			if not board.can_place_at(ch, GameConstants.SPAWN_ROW, 0):
				return false
		return board.can_place_at(travel_col, 1, 0) and board.can_place_at(target_col, 1, target_rot)

	if not board.can_place_at(start_c, GameConstants.SPAWN_ROW, target_rot):
		return false
	var step: int = 1 if target_col > start_c else -1
	var c: int = start_c
	while c != target_col:
		c += step
		if not board.can_place_at(c, GameConstants.SPAWN_ROW, target_rot):
			return false
	return true


func _sim_clear_and_cascade(sim: Array) -> Dictionary:
	var viruses_cleared: int = 0
	var total_cleared: int = 0
	var chains: int = 0
	var uncovered: int = 0

	while true:
		var marked: Dictionary = {}
		if GameConstants.run_mode == GameConstants.RunMode.CLUSTER_PURGE:
			var visited: Dictionary = {}
			var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var start := Vector2i(c, r)
					if visited.has(start):
						continue
					var color: int = int(sim[r][c]["color"])
					if color < 0:
						continue
					var comp: Array[Vector2i] = []
					var queue: Array[Vector2i] = [start]
					visited[start] = true
					while not queue.is_empty():
						var cur: Vector2i = queue.pop_back()
						comp.append(cur)
						for d in dirs:
							var nxt: Vector2i = cur + d
							if nxt.x < 0 or nxt.x >= GameConstants.COLS or nxt.y < 0 or nxt.y >= GameConstants.ROWS:
								continue
							if visited.has(nxt):
								continue
							if int(sim[nxt.y][nxt.x]["color"]) == color:
								visited[nxt] = true
								queue.append(nxt)
					if comp.size() >= 4:
						for p in comp:
							marked[p] = true
		else:
			for r in range(GameConstants.ROWS):
				var c: int = 0
				while c < GameConstants.COLS:
					var color: int = int(sim[r][c]["color"])
					if color < 0:
						c += 1
						continue
					var end_c: int = c + 1
					while end_c < GameConstants.COLS and int(sim[r][end_c]["color"]) == color:
						end_c += 1
					if end_c - c >= 4:
						for k in range(c, end_c):
							marked[Vector2i(k, r)] = true
					c = end_c

			for c in range(GameConstants.COLS):
				var r: int = 0
				while r < GameConstants.ROWS:
					var color: int = int(sim[r][c]["color"])
					if color < 0:
						r += 1
						continue
					var end_r: int = r + 1
					while end_r < GameConstants.ROWS and int(sim[end_r][c]["color"]) == color:
						end_r += 1
					if end_r - r >= 4:
						for k in range(r, end_r):
							marked[Vector2i(c, k)] = true
					r = end_r

		if marked.is_empty():
			break
		chains += 1
		var broken_pids: Dictionary = {}
		for pos in marked.keys():
			var cell: Dictionary = sim[pos.y][pos.x]
			total_cleared += 1
			if int(cell["kind"]) == GameConstants.CellKind.VIRUS:
				viruses_cleared += 1
			else:
				for vr in range(pos.y + 1, GameConstants.ROWS):
					if int(sim[vr][pos.x]["kind"]) == GameConstants.CellKind.VIRUS:
						uncovered += 1
						break
			if int(cell["pair_id"]) > 0:
				broken_pids[int(cell["pair_id"])] = true
			sim[pos.y][pos.x] = {"kind": GameConstants.CellKind.EMPTY, "color": -1, "pair_id": 0}

		if not broken_pids.is_empty():
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = sim[r][c]
					if int(cell["kind"]) == GameConstants.CellKind.HALF and broken_pids.has(int(cell["pair_id"])):
						cell["kind"] = GameConstants.CellKind.SINGLE
						cell["pair_id"] = 0

		# Settle gravity.
		var moved: bool = true
		while moved:
			moved = false
			var pair_cells: Dictionary = {}
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = sim[r][c]
					if int(cell["kind"]) == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
						var pid: int = int(cell["pair_id"])
						if not pair_cells.has(pid):
							pair_cells[pid] = []
						pair_cells[pid].append(Vector2i(c, r))
			var done_pids: Dictionary = {}
			for r in range(GameConstants.ROWS - 2, -1, -1):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = sim[r][c]
					if int(cell["kind"]) == GameConstants.CellKind.SINGLE:
						if int(sim[r + 1][c]["kind"]) == GameConstants.CellKind.EMPTY:
							sim[r + 1][c] = cell
							sim[r][c] = {"kind": GameConstants.CellKind.EMPTY, "color": -1, "pair_id": 0}
							moved = true
					elif int(cell["kind"]) == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
						var pid: int = int(cell["pair_id"])
						if done_pids.has(pid):
							continue
						done_pids[pid] = true
						var members: Array = pair_cells.get(pid, [])
						var can_fall: bool = not members.is_empty()
						for m in members:
							var nr: int = m.y + 1
							if nr >= GameConstants.ROWS:
								can_fall = false
								break
							var below: Dictionary = sim[nr][m.x]
							if int(below["kind"]) != GameConstants.CellKind.EMPTY and int(below["pair_id"]) != pid:
								can_fall = false
								break
						if can_fall:
							members.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y > b.y)
							for m in members:
								sim[m.y + 1][m.x] = sim[m.y][m.x]
								sim[m.y][m.x] = {"kind": GameConstants.CellKind.EMPTY, "color": -1, "pair_id": 0}
							moved = true

	return {"viruses": viruses_cleared, "total": total_cleared, "chains": chains, "uncovered": uncovered}
