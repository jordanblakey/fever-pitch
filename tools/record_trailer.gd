extends Node
## Automated 1080p60 Steam gameplay trailer recorder (designed for Godot Movie Maker).
## Run with:
##   Godot_v4.8-stable_win64_console.exe --path . --rendering-driver opengl3 --resolution 1920x1080 \
##     --write-movie marketing/raw_trailer.avi --fixed-fps 60 res://tools/record_trailer.tscn

var _main_scene: PackedScene = preload("res://scenes/main.tscn")
var _splash_scene: PackedScene = preload("res://scenes/splash.tscn")
var _victory_scene: PackedScene = preload("res://scenes/victory.tscn")


func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	get_viewport().size = Vector2i(1920, 1080)
	await _wait_sec(0.1)

	# Segment 1: Level 6 active gameplay hook (3.5s)
	await _play_segment(6, 62.0, 3.5, true)

	# Segment 2: Level 10 100% Fever overdrive (3.8s)
	await _play_segment(10, 100.0, 3.8, true)

	# Segment 3: Level 15 dense frantic drops (3.5s)
	await _play_segment(15, 84.0, 3.5, true)

	# Segment 4: Title screen hero capsule plunge (2.8s)
	var splash: Node = _splash_scene.instantiate()
	add_child(splash)
	await _wait_sec(2.8)
	splash.queue_free()
	await _wait_frames(2)

	# Segment 5: Tracklist / Controls quick flash inside pause menu (2.6s)
	var main_menu: Node = _main_scene.instantiate()
	add_child(main_menu)
	await _wait_frames(4)
	var mb: Node = main_menu.get("board") as Node
	if mb != null:
		mb.start_new_game(8)
		mb.debug_set_fever(75.0)
		await _wait_sec(0.25)
		mb.set_process(false)
		mb.set_physics_process(false)
	main_menu.call("_on_state_changed", GameConstants.State.PAUSED)
	main_menu.call("_show_pause_view", 2) # Tracklist
	await _wait_sec(1.3)
	main_menu.call("_show_pause_view", 3) # Controls
	await _wait_sec(1.3)
	main_menu.queue_free()
	await _wait_frames(2)

	# Segment 6: Level 20 Finale -> instant clear pop (3.5s)
	await _play_segment(20, 100.0, 2.3, true, true)

	# Segment 7: Victory screen (3.0s)
	var victory: Node = _victory_scene.instantiate()
	add_child(victory)
	await _wait_sec(3.0)
	victory.queue_free()

	print("Trailer capture complete!")
	get_tree().quit()


func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _wait_sec(sec: float) -> void:
	var frames: int = maxi(1, int(round(sec * 60.0)))
	for _i in range(frames):
		await get_tree().process_frame


func _play_segment(lvl: int, fever: float, duration_s: float, do_ai: bool, clear_at_end: bool = false) -> void:
	var main: Node = _main_scene.instantiate()
	add_child(main)
	await _wait_frames(4)
	var board: Node = main.get("board") as Node
	if board != null:
		board.start_new_game(lvl)
		board.debug_set_fever(fever)
		var total_frames: int = int(round(duration_s * 60.0))
		var action_tick: int = 0
		for f in range(total_frames):
			await get_tree().process_frame
			if clear_at_end and f == total_frames - 75:
				board.debug_clear_all_viruses()
				continue
			if do_ai and f > 20 and f % 14 == 0:
				var state_val: int = int(board.get("state"))
				if state_val == int(GameConstants.State.FALLING):
					match action_tick % 5:
						0:
							board.call("_try_move", -1, 0)
						1:
							board.call("_try_rotate", 1)
						2:
							board.call("_try_move", 1, 0)
						3:
							board.call("_try_move", 1 if (action_tick % 2 == 0) else -1, 0)
						4:
							board.call("_hard_drop")
					action_tick += 1
	main.queue_free()
	await _wait_frames(2)
