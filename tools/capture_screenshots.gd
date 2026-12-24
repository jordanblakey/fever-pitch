extends Node
## Reusable 1920x1080 native screenshot capture runner for Steam store assets.
## Run with:
##   Godot_v4.8-stable_win64_console.exe --path . --rendering-driver opengl3 --resolution 1920x1080 res://tools/capture_screenshots.tscn

const OUT_DIR := "res://marketing/screenshots"

var _main_scene: PackedScene = preload("res://scenes/main.tscn")
var _splash_scene: PackedScene = preload("res://scenes/splash.tscn")
var _victory_scene: PackedScene = preload("res://scenes/victory.tscn")


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	# Force native 1920x1080 viewport for crisp Full HD Steam screenshots
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	get_viewport().size = Vector2i(1920, 1080)
	await _wait_frames(4)
	await _capture_all()
	print("Done capturing 1080p screenshots -> %s" % ProjectSettings.globalize_path(OUT_DIR))
	get_tree().quit()


func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await _wait_frames(3)
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		push_warning("Null viewport image for %s" % filename)
		return
	if img.get_width() != 1920 or img.get_height() != 1080:
		img.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
	var path: String = ProjectSettings.globalize_path(OUT_DIR).path_join(filename)
	var err: Error = img.save_png(path)
	if err == OK:
		print("  OK  %s (%dx%d)" % [filename, img.get_width(), img.get_height()])
	else:
		push_warning("  ERR %s (%d)" % [filename, err])


func _capture_all() -> void:
	# 1. Title screen (plunge + settled)
	var splash: Node = _splash_scene.instantiate()
	add_child(splash)
	await get_tree().create_timer(0.28).timeout
	await _save_shot("screenshot_01_title_plunge.png")
	await get_tree().create_timer(1.4).timeout
	await _save_shot("screenshot_02_title_settled.png")
	splash.queue_free()
	await _wait_frames(3)

	# 2. Core gameplay shots across escalating Fever & Virus tiers
	var main: Node = _main_scene.instantiate()
	add_child(main)
	await _wait_frames(6)

	var board: Node = main.get("board") as Node
	if board == null:
		board = main.find_child("Board", true, false)
	if board != null:
		var shots := [
			[1, 0.0, "screenshot_03_level01_intro.png"],
			[2, 18.0, "screenshot_04_level02_gameplay.png"],
			[4, 42.0, "screenshot_05_level04_warming.png"],
			[6, 68.0, "screenshot_06_level06_fever_pitch.png"],
			[8, 86.0, "screenshot_07_level08_burning_up.png"],
			[10, 100.0, "screenshot_08_level10_antibody.png"],
			[11, 75.0, "screenshot_09_level11_chain_play.png"],
			[13, 60.0, "screenshot_10_level13_gameplay.png"],
			[15, 80.0, "screenshot_11_level15_dense.png"],
			[18, 92.0, "screenshot_12_level18_late.png"],
			[20, 100.0, "screenshot_13_level20_finale.png"],
		]
		for entry in shots:
			var lvl: int = entry[0]
			var fever: float = entry[1]
			var fname: String = entry[2]
			board.start_new_game(lvl)
			board.debug_set_fever(fever)
			await get_tree().create_timer(0.35).timeout
			await _save_shot(fname)

		# 2b. Pause / Settings / Tracklist / Controls / Stage Clear / Game Over
		board.start_new_game(6)
		board.debug_set_fever(50.0)
		await get_tree().create_timer(0.3).timeout
		# Freeze board processing so it doesn't emit FALLING and dismiss the overlay mid-capture!
		board.set_process(false)
		board.set_physics_process(false)

		# Pause colony
		main.call("_on_state_changed", GameConstants.State.PAUSED)
		main.call("_show_pause_view", 0)
		await get_tree().create_timer(0.55).timeout
		await _save_shot("screenshot_14_pause_colony.png")

		# Settings (view 1)
		main.call("_show_pause_view", 1)
		await get_tree().create_timer(0.25).timeout
		await _save_shot("screenshot_15_settings.png")

		# Tracklist (view 2)
		main.call("_show_pause_view", 2)
		await get_tree().create_timer(0.25).timeout
		await _save_shot("screenshot_16_tracklist.png")

		# Controls (view 3)
		main.call("_show_pause_view", 3)
		await get_tree().create_timer(0.25).timeout
		await _save_shot("screenshot_17_controls.png")

		# Stage clear
		main.call("_on_state_changed", GameConstants.State.STAGE_CLEAR)
		await get_tree().create_timer(0.45).timeout
		await _save_shot("screenshot_18_stage_clear.png")

		# Game over
		main.call("_on_state_changed", GameConstants.State.GAME_OVER)
		await get_tree().create_timer(0.45).timeout
		await _save_shot("screenshot_19_game_over.png")

	main.queue_free()
	await _wait_frames(3)

	# 3. Victory screen
	var victory: Node = _victory_scene.instantiate()
	add_child(victory)
	await get_tree().create_timer(1.2).timeout
	await _save_shot("screenshot_20_victory_screen.png")
	victory.queue_free()
