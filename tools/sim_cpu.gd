extends Node

const BoardScript = preload("res://scripts/board.gd")
const CpuPlayerScript = preload("res://scripts/cpu_player.gd")


func _ready() -> void:
	var games: int = 20
	var level: int = 8
	var diff: int = 1
	var seed_base: int = 1000
	var vs_diff: int = -1
	var timeout_sec: float = 600.0
	var mode: int = 0

	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--games="):
			games = int(arg.substr(8))
		elif arg.begins_with("--level="):
			level = int(arg.substr(8))
		elif arg.begins_with("--diff="):
			diff = int(arg.substr(7))
		elif arg.begins_with("--seed-base="):
			seed_base = int(arg.substr(12))
		elif arg.begins_with("--vs="):
			vs_diff = int(arg.substr(5))
		elif arg.begins_with("--timeout="):
			timeout_sec = float(arg.substr(10))
		elif arg.begins_with("--mode="):
			mode = int(arg.substr(7))

	GameConstants.run_mode = mode
	GameConstants.unlocked_modes = maxi(GameConstants.unlocked_modes, mode + 1)

	if vs_diff >= 0:
		_run_head_to_head(games, level, diff, vs_diff, seed_base, timeout_sec)
	else:
		_run_solo_bench(games, level, diff, seed_base, timeout_sec)
	get_tree().quit(0)


func _run_solo_bench(games: int, level: int, diff: int, seed_base: int, timeout_sec: float) -> void:
	var clears: int = 0
	var overflows: int = 0
	var timeouts: int = 0
	var total_drops: int = 0
	var total_attacks: int = 0
	var total_clear_time: float = 0.0
	var drop_counts: Array[int] = []
	var clear_drops: Array[int] = []

	var board: Board = BoardScript.new()
	board.accept_local_input = false
	board.is_versus_board = true
	var ai: CpuPlayer = CpuPlayerScript.new()
	ai.board = board
	ai.difficulty = diff
	add_child(board)
	add_child(ai)

	var atk_counter := [0]
	board.attack_sent.connect(func(amt: int) -> void: atk_counter[0] += amt)

	for g in range(games):
		atk_counter[0] = 0
		ai.reset_plan()
		board.start_versus_round(level, seed_base + g)
		var drops: int = 0
		var prev_state: int = -1
		var sim_t: float = 0.0
		var dt: float = 0.05

		while sim_t < timeout_sec:
			if board.state == GameConstants.State.STAGE_CLEAR or board.state == GameConstants.State.GAME_OVER:
				break
			if board.state == GameConstants.State.THROWING and prev_state != GameConstants.State.THROWING:
				drops += 1
			prev_state = board.state
			board._process(dt)
			ai._process(dt)
			sim_t += dt

		total_drops += drops
		total_attacks += atk_counter[0]
		drop_counts.append(drops)
		if board.state == GameConstants.State.STAGE_CLEAR:
			clears += 1
			clear_drops.append(drops)
			total_clear_time += sim_t
		elif board.state == GameConstants.State.GAME_OVER:
			overflows += 1
		else:
			timeouts += 1

	clear_drops.sort()
	var avg_clear_drops: float = 0.0
	for d in clear_drops:
		avg_clear_drops += float(d)
	if not clear_drops.is_empty():
		avg_clear_drops /= float(clear_drops.size())
	var avg_clear_sec: float = total_clear_time / float(clears) if clears > 0 else 0.0
	var p95_clear: int = clear_drops[mini(clear_drops.size() - 1, int(float(clear_drops.size()) * 0.95))] if not clear_drops.is_empty() else 0

	print("SOLO mode=%s diff=%s level=%d games=%d clear=%d (%.0f%%) overflow=%d timeout=%d avg_drops=%.1f p95_clear_drops=%d avg_sec=%.1f avg_atk=%.1f" % [
		GameConstants.get_mode_name(GameConstants.run_mode),
		GameConstants.get_cpu_difficulty_name(diff),
		level,
		games,
		clears,
		(float(clears) / float(maxi(1, games))) * 100.0,
		overflows,
		timeouts,
		avg_clear_drops,
		p95_clear,
		avg_clear_sec,
		float(total_attacks) / float(maxi(1, games)),
	])


func _run_head_to_head(games: int, level: int, diff_a: int, diff_b: int, seed_base: int, timeout_sec: float) -> void:
	var wins_a: int = 0
	var wins_b: int = 0
	var draws: int = 0

	var ba: Board = BoardScript.new()
	ba.accept_local_input = false
	ba.is_versus_board = true
	var aia: CpuPlayer = CpuPlayerScript.new()
	aia.board = ba
	aia.difficulty = diff_a

	var bb: Board = BoardScript.new()
	bb.accept_local_input = false
	bb.is_versus_board = true
	var aib: CpuPlayer = CpuPlayerScript.new()
	aib.board = bb
	aib.difficulty = diff_b

	add_child(ba)
	add_child(aia)
	add_child(bb)
	add_child(aib)
	ba.attack_sent.connect(bb.receive_garbage)
	bb.attack_sent.connect(ba.receive_garbage)

	for g in range(games):
		aia.reset_plan()
		aib.reset_plan()
		ba.start_versus_round(level, seed_base + g)
		bb.start_versus_round(level, seed_base + g)
		var sim_t: float = 0.0
		var dt: float = 0.05
		while sim_t < timeout_sec:
			var a_won: bool = (ba.state == GameConstants.State.STAGE_CLEAR or bb.state == GameConstants.State.GAME_OVER)
			var b_won: bool = (bb.state == GameConstants.State.STAGE_CLEAR or ba.state == GameConstants.State.GAME_OVER)
			if a_won and b_won:
				draws += 1
				break
			elif a_won:
				wins_a += 1
				break
			elif b_won:
				wins_b += 1
				break
			ba._process(dt)
			aia._process(dt)
			bb._process(dt)
			aib._process(dt)
			sim_t += dt
		if sim_t >= timeout_sec:
			draws += 1

	print("VS %s vs %s level=%d games=%d: %d - %d (draws=%d, winA=%.0f%%)" % [
		GameConstants.get_cpu_difficulty_name(diff_a),
		GameConstants.get_cpu_difficulty_name(diff_b),
		level,
		games,
		wins_a,
		wins_b,
		draws,
		(float(wins_a) / float(maxi(1, games))) * 100.0,
	])
