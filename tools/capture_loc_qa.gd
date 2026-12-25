extends Node

const OUT_DIR := "res://marketing/loc_qa"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var loc: String = Loc.get_locale()
	var is_demo_qa: bool = OS.get_cmdline_user_args().has("--demo")
	print("LOC_QA capturing locale=", loc, " demo=", is_demo_qa)

	if is_demo_qa:
		GameConstants.debug_force_demo = true
		# 1. Demo Splash
		await _capture_scene("res://scenes/splash.tscn", "demo_splash_%s.png" % loc)
		# 2. Demo Victory (fast-forward animation so text/buttons are 100% opaque)
		GameConstants.last_victory_mode = GameConstants.RunMode.STANDARD
		GameConstants.last_victory_score = 18400
		GameConstants.last_victory_best = 18400
		var v_packed: PackedScene = ResourceLoader.load("res://scenes/victory.tscn") as PackedScene
		if v_packed != null:
			var v_inst: Node = v_packed.instantiate()
			add_child(v_inst)
			v_inst.set("elapsed", 12.0)
			await _settle(12, 0.25)
			await _save("demo_victory_%s.png" % loc)
			v_inst.queue_free()
			await _settle(4, 0.0)
		# 3. Fixed Tracklist & Controls (to verify 406a444 edits)
		GameConstants.debug_force_demo = false
		GameConstants.run_mode = GameConstants.RunMode.STANDARD
		GameConstants.pending_start_level = 1
		var m_packed: PackedScene = ResourceLoader.load("res://scenes/main.tscn") as PackedScene
		if m_packed != null:
			var m_inst: Node = m_packed.instantiate()
			add_child(m_inst)
			await _settle(12, 0.3)
			m_inst.call("_on_state_changed", GameConstants.State.PAUSED)
			m_inst.call("_show_pause_view", 2) # TRACKLIST
			await _settle(8, 0.15)
			await _save("fixed_tracklist_%s.png" % loc)
			m_inst.call("_show_pause_view", 3) # CONTROLS
			await _settle(8, 0.15)
			await _save("fixed_controls_kb_%s.png" % loc)
			m_inst.queue_free()
			await _settle(4, 0.0)
		# 4. Full Game Victory (100% opaque)
		var vf_inst: Node = v_packed.instantiate()
		add_child(vf_inst)
		vf_inst.set("elapsed", 12.0)
		await _settle(12, 0.25)
		await _save("fixed_victory_%s.png" % loc)
		vf_inst.queue_free()
		get_tree().quit()
		return

	# Standard full-game capture pass
	await _capture_scene("res://scenes/splash.tscn", "splash_%s.png" % loc)
	GameConstants.run_mode = GameConstants.RunMode.ANTIBODY_OVERDOSE
	GameConstants.pending_start_level = 1
	GameConstants.pending_start_score = 0
	var main_packed: PackedScene = ResourceLoader.load("res://scenes/main.tscn") as PackedScene
	if main_packed != null:
		var main_inst: Node = main_packed.instantiate()
		add_child(main_inst)
		await _settle(15, 0.45)
		await _save("main_hud_%s.png" % loc)
		main_inst.call("_on_state_changed", GameConstants.State.PAUSED)
		await _settle(8, 0.15)
		await _save("pause_%s.png" % loc)
		main_inst.call("_show_pause_view", 1)
		await _settle(6, 0.1)
		await _save("settings_%s.png" % loc)
		main_inst.call("_show_pause_view", 2)
		await _settle(6, 0.1)
		await _save("tracklist_%s.png" % loc)
		main_inst.call("_show_pause_view", 3)
		var tabs: TabContainer = main_inst.get("controls_tabs") as TabContainer
		if tabs != null:
			tabs.current_tab = 0
		await _settle(6, 0.1)
		await _save("controls_kb_%s.png" % loc)
		if tabs != null:
			tabs.current_tab = 1
		await _settle(6, 0.1)
		await _save("controls_pad_%s.png" % loc)
		main_inst.call("_on_state_changed", GameConstants.State.STAGE_CLEAR)
		await _settle(8, 0.15)
		await _save("stage_clear_%s.png" % loc)
		main_inst.call("_on_state_changed", GameConstants.State.GAME_OVER)
		await _settle(8, 0.15)
		await _save("game_over_%s.png" % loc)
		main_inst.queue_free()
		await _settle(4, 0.0)
	GameConstants.vs_online = true
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	await _capture_scene("res://scenes/vs_cpu.tscn", "vs_lobby_%s.png" % loc)
	GameConstants.vs_online = false
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	GameConstants.run_mode = GameConstants.RunMode.STANDARD
	await _capture_scene("res://scenes/vs_cpu.tscn", "vs_hud_%s.png" % loc)
	GameConstants.last_victory_mode = GameConstants.RunMode.STANDARD
	GameConstants.last_victory_score = 42500
	GameConstants.last_victory_best = 42500
	await _capture_scene("res://scenes/victory.tscn", "victory_%s.png" % loc)
	get_tree().quit()


func _capture_scene(scene_path: String, filename: String) -> void:
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		push_error("LOC_QA failed to load " + scene_path)
		return
	var inst: Node = packed.instantiate()
	add_child(inst)
	await _settle(15, 0.4)
	await _save(filename)
	inst.queue_free()
	await _settle(4, 0.0)


func _settle(frames: int, wait_s: float) -> void:
	for _i in range(frames):
		await get_tree().process_frame
	if wait_s > 0.0:
		await get_tree().create_timer(wait_s).timeout


func _save(filename: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var abs_path: String = ProjectSettings.globalize_path(OUT_DIR + "/" + filename)
	img.save_png(abs_path)
	print("LOC_QA saved ", filename, " ", img.get_size())
