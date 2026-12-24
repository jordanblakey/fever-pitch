extends RefCounted
## Pure cascade/panic prediction simulation helpers extracted from board.gd.

static func update_predicted_panic(board) -> void:
	if board.state != GameConstants.State.FALLING or board.fever >= 75.0:
		if not board.predicted_panic_cells.is_empty():
			board.predicted_panic_cells.clear()
		board._panic_dirty = true
		return
	if (
		not board._panic_dirty
		and board._panic_state == board.state
		and board._panic_col == board.cap_col
		and board._panic_row == board.cap_row
		and board._panic_rot == board.cap_rot
		and board._panic_antibody == board.cap_is_antibody
		and board._panic_pair_id == board.next_pair_id
		and board._panic_color_a == board.cap_color_a
		and board._panic_color_b == board.cap_color_b
		and board._panic_color_c == board.cap_color_c
		and board._panic_viruses_left == board.viruses_left
	):
		return
	board._panic_dirty = false
	board._panic_state = board.state
	board._panic_col = board.cap_col
	board._panic_row = board.cap_row
	board._panic_rot = board.cap_rot
	board._panic_antibody = board.cap_is_antibody
	board._panic_pair_id = board.next_pair_id
	board._panic_color_a = board.cap_color_a
	board._panic_color_b = board.cap_color_b
	board._panic_color_c = board.cap_color_c
	board._panic_viruses_left = board.viruses_left
	board.predicted_panic_cells.clear()
	var ghost_r: int = board._get_ghost_row()
	var ghost_cells: Array[Vector2i] = board._get_capsule_cells(board.cap_col, ghost_r, board.cap_rot)
	if board.cap_is_antibody:
		var target_c: int = board._get_antibody_target_color(ghost_cells)
		if target_c >= 0:
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = board.grid[r][c]
					if cell["kind"] == GameConstants.CellKind.VIRUS and cell["color"] == target_c:
						board.predicted_panic_cells[Vector2i(c, r)] = true
		return

	# Simulate dropping regular capsule halves at the ghost landing spot and run full
	# cascade steps (match -> clear -> detach partners -> settle gravity) so viruses
	# wiped by a chain/combo also panic.
	var saved_lines: int = board.last_match_lines
	var saved_grid: Array = []
	for r in range(GameConstants.ROWS):
		var row_copy: Array = []
		for c in range(GameConstants.COLS):
			row_copy.append((board.grid[r][c] as Dictionary).duplicate())
		saved_grid.append(row_copy)

	var sim_pair_id: int = board.next_pair_id + 100000
	var colors: Array[int] = [board.cap_color_a, board.cap_color_b, board.cap_color_c]
	for i in range(ghost_cells.size()):
		var pos: Vector2i = ghost_cells[i]
		if board._is_inside(pos.x, pos.y) and board.grid[pos.y][pos.x]["kind"] == GameConstants.CellKind.EMPTY:
			board.grid[pos.y][pos.x] = {"kind": GameConstants.CellKind.HALF, "color": colors[i], "pair_id": sim_pair_id}

	for _step in range(16):
		var matched: Array[Vector2i] = board._find_matches()
		if matched.is_empty():
			break
		var cleared_pairs: Dictionary = {}
		for pos in matched:
			var cell: Dictionary = board.grid[pos.y][pos.x]
			if cell["kind"] == GameConstants.CellKind.VIRUS:
				board.predicted_panic_cells[pos] = true
			elif cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				cleared_pairs[int(cell["pair_id"])] = true
		for pos in matched:
			board.grid[pos.y][pos.x] = board._make_empty_cell()
		# Detach any surviving half whose partner was cleared so it falls solo.
		if not cleared_pairs.is_empty():
			for r in range(GameConstants.ROWS):
				for c in range(GameConstants.COLS):
					var cell: Dictionary = board.grid[r][c]
					if cell["kind"] == GameConstants.CellKind.HALF and cleared_pairs.has(int(cell["pair_id"])):
						board.grid[r][c] = {"kind": GameConstants.CellKind.SINGLE, "color": cell["color"], "pair_id": 0}
		# Settle all unsupported pieces until stable before checking the next chain step.
		while step_cascade_once(board):
			pass

	# Restore the real board cleanly.
	board.grid = saved_grid
	board.last_match_lines = saved_lines


static func step_cascade_once(board) -> bool:
	var pair_cells: Dictionary = {}
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = board.grid[r][c]
			if cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				var pid: int = int(cell["pair_id"])
				if not pair_cells.has(pid):
					pair_cells[pid] = []
				pair_cells[pid].append(Vector2i(c, r))

	var moved_any: bool = false
	var processed_pairs: Dictionary = {}
	for r in range(GameConstants.ROWS - 2, -1, -1):
		for c in range(GameConstants.COLS):
			var cell: Dictionary = board.grid[r][c]
			if cell["kind"] == GameConstants.CellKind.SINGLE:
				if board.grid[r + 1][c]["kind"] == GameConstants.CellKind.EMPTY:
					board.grid[r + 1][c] = cell
					board.grid[r][c] = board._make_empty_cell()
					moved_any = true
			elif cell["kind"] == GameConstants.CellKind.HALF and int(cell["pair_id"]) > 0:
				var pid: int = int(cell["pair_id"])
				if processed_pairs.has(pid):
					continue
				processed_pairs[pid] = true
				var members: Array = pair_cells.get(pid, [])
				if board._can_pair_fall(members, pid):
					members.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y > b.y)
					for m in members:
						board.grid[m.y + 1][m.x] = board.grid[m.y][m.x]
						board.grid[m.y][m.x] = board._make_empty_cell()
					moved_any = true
	return moved_any
