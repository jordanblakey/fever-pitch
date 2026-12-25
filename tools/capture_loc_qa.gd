extends Node

const OUT_DIR := "res://marketing/loc_qa"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var loc: String = Loc.get_locale()
	print("LOC_QA capturing locale=", loc)

	# 1. Splash screen
	await _capture_scene("res://scenes/splash.tscn", "splash_%s.png" % loc)

	# 2. VS Online Lobby screen
	GameConstants.vs_online = true
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	await _capture_scene("res://scenes/vs_cpu.tscn", "vs_lobby_%s.png" % loc)

	get_tree().quit()


func _capture_scene(scene_path: String, filename: String) -> void:
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		push_error("LOC_QA failed to load " + scene_path)
		return
	var inst: Node = packed.instantiate()
	add_child(inst)
	for _i in range(15):
		await get_tree().process_frame
	await get_tree().create_timer(0.55).timeout
	var img: Image = get_viewport().get_texture().get_image()
	var abs_path: String = ProjectSettings.globalize_path(OUT_DIR + "/" + filename)
	img.save_png(abs_path)
	print("LOC_QA saved ", abs_path, " ", img.get_size())
	inst.queue_free()
	for _i in range(4):
		await get_tree().process_frame
