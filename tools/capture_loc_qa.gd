extends Node

const OUT_DIR := "res://marketing/loc_qa"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var loc: String = Loc.get_locale()
	print("LOC_QA capturing locale=", loc)

	# 1. Splash screen
	await _capture_scene("res://scenes/splash.tscn", "splash_%s.png" % loc)

	# 2. Main scene modals & HUD (reuse one instance for speed)
	GameConstants.run_mode = GameConstants.RunMode.ANTIBODY_OVERDOSE
	GameConstants.pending_start_level = 1
	GameConstants.pending_start_score = 0
	var main_packed: PackedScene = ResourceLoader.load("res://scenes/main.tscn") as PackedScene
	if main_packed != null:
		var main_inst: Node = main_packed.instantiate()
		add_child(main_inst)
		await _settle(15, 0.45)
		await _save("main_hud_%s.png" % loc)

		# Pause menu
		main_inst.call("_on_state_changed", GameConstants.State.PAUSED)
		await _settle(8, 0.15)
		await _save("pause_%s.png" % loc)

		# Settings
		main_inst.call("_show_pause_view", 1) # PauseView.SETTINGS
		await _settle(6, 0.1)
		await _save("settings_%s.png" % loc)

		# Tracklist
		main_inst.call("_show_pause_view", 2) # PauseView.TRACKLIST
		await _settle(6, 0.1)
		await _save("tracklist_%s.png" % loc)

		# Controls - Keyboard
		main_inst.call("_show_pause_view", 3) # PauseView.CONTROLS
		var tabs: TabContainer = main_inst.get("controls_tabs") as TabContainer
		if tabs != null:
			tabs.current_tab = 0
		await _settle(6, 0.1)
		await _save("controls_kb_%s.png" % loc)

		# Controls - Gamepad
		if tabs != null:
			tabs.current_tab = 1
		await _settle(6, 0.1)
		await _save("controls_pad_%s.png" % loc)

		# Stage Clear modal
		main_inst.call("_on_state_changed", GameConstants.State.STAGE_CLEAR)
		await _settle(8, 0.15)
		await _save("stage_clear_%s.png" % loc)

		# Game Over modal
		main_inst.call("_on_state_changed", GameConstants.State.GAME_OVER)
		await _settle(8, 0.15)
		await _save("game_over_%s.png" % loc)

		main_inst.queue_free()
		await _settle(4, 0.0)

	# 3. VS Online Lobby
	GameConstants.vs_online = true
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	await _capture_scene("res://scenes/vs_cpu.tscn", "vs_lobby_%s.png" % loc)

	# 4. VS CPU Active HUD
	GameConstants.vs_online = false
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	GameConstants.run_mode = GameConstants.RunMode.STANDARD
	await _capture_scene("res://scenes/vs_cpu.tscn", "vs_hud_%s.png" % loc)

	# 5. Victory screen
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
