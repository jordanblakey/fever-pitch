extends RefCounted
## Deterministic slow-motion test setups for manual spinning & kick verification (debug only).

static func load_spin_case(board, case_id: String) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	board._init_empty_grid()
	board.next_pair_id = 1
	board.fever = 0.0
	board.eradicated_colors.resize(GameConstants.get_active_color_count())
	board.eradicated_colors.fill(false)
	board.clearing_cells.clear()
	board.delayed_pops.clear()
	board.particles.clear()
	board.popups.clear()
	board.action_lines.clear()
	board.debug_slow_fall = true
	board.debug_spin_case = case_id
	board.cap_is_antibody = false
	board.next_is_antibody = false
	board.antibody_clearing = false
	board.drops_until_rise = board.RISING_DROP_INTERVAL
	board.drops_until_divide = board.DIVIDE_DROP_INTERVAL
	board._rising_first_throw = true
	board.next_antibody_changed.emit(false)
	board.cap_rot = 0
	board.visual_rot_angle = 0.0
	board.cap_color_a = 0
	board.cap_color_b = 2
	board.fall_timer = 0.0
	board.lock_timer = 0.0
	board.lock_resets = 0
	board.chain_count = 0

	var put_single := func(c: int, r: int, col: int) -> void:
		if board._is_inside(c, r):
			board.grid[r][c] = {"kind": GameConstants.CellKind.SINGLE, "color": col, "pair_id": 0}
	var put_virus := func(c: int, r: int, col: int) -> void:
		if board._is_inside(c, r):
			board.grid[r][c] = {"kind": GameConstants.CellKind.VIRUS, "color": col, "pair_id": 0}

	match case_id:
		"overhang":
			# Alternating checker shelf (never self-matches 4-in-a-row!) right above capsule.
			for c in range(2, 6):
				put_single.call(c, 8, 1 if c % 2 == 0 else 2)
			put_virus.call(1, 14, 0)
			put_virus.call(6, 14, 2)
			board.cap_col = 3
			board.cap_row = 9
		"walls":
			# Alternating-color pillars flanking a wide gap (never self-matches!).
			for r in range(8, 16):
				put_single.call(2, r, 1 if r % 2 == 0 else 2)
				put_single.call(6, r, 1 if r % 2 == 0 else 0)
			put_virus.call(1, 15, 0)
			board.cap_col = 5
			board.cap_row = 10
		"chimney":
			# Tight 1-wide vertical chute in col 4 (alternating colors, never self-matches!).
			for r in range(7, 16):
				put_single.call(3, r, 1 if r % 2 == 0 else 0)
				put_single.call(5, r, 1 if r % 2 == 0 else 2)
			put_virus.call(4, 15, 2)
			board.cap_col = 3
			board.cap_row = 5
		"floor":
			# Open bottom floor at row 15 -> horizontal-to-vertical kicks UP (0, -1).
			put_virus.call(0, 15, 1)
			put_virus.call(7, 15, 2)
			board.cap_col = 3
			board.cap_row = 15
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
			board.cap_col = 3
			board.cap_row = 0
		"antibody":
			# 1x1 Antibody Orb poised over a 3-color cross (down=Red, left=Yellow, right=Cyan).
			put_virus.call(3, 12, 0)
			put_virus.call(2, 11, 1)
			put_virus.call(4, 11, 2)
			put_virus.call(6, 14, 0)
			put_virus.call(6, 13, 1)
			put_virus.call(6, 12, 2)
			board.cap_is_antibody = true
			board.cap_col = 3
			board.cap_row = 9

	board.viruses_left = 0
	for r in range(GameConstants.ROWS):
		for c in range(GameConstants.COLS):
			if board.grid[r][c]["kind"] == GameConstants.CellKind.VIRUS:
				board.viruses_left += 1
	board.lowest_cap_row = board.cap_row
	board._emit_stats()
	board._set_state(GameConstants.State.FALLING)
	board.queue_redraw()
