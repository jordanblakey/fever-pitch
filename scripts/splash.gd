extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const FADE_IN_TIME: float = 0.35

@onready var content: VBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/Emblem
@onready var hero_tex: TextureRect = $Center/Content/Emblem/HeroTex
@onready var logo_tex: TextureRect = $Center/Content/LogoHolder/LogoTex
@onready var cleared_badge: PanelContainer = $Center/Content/ClearedBadge
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var new_game_btn: Button = $Center/Content/MenuButtons/NewGameButton
@onready var continue_btn: Button = $Center/Content/MenuButtons/ContinueButton
@onready var exit_btn: Button = $Center/Content/MenuButtons/ExitButton

var elapsed: float = 0.0
var save_level: int = 1


func _ready() -> void:
	content.modulate.a = 1.0
	fade_overlay.modulate.a = 1.0
	fade_overlay.visible = true

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

	if GameConstants.has_save():
		var data: Dictionary = GameConstants.load_save()
		save_level = int(data["level"])
		continue_btn.disabled = false
		continue_btn.text = "Continue: Level %d" % save_level
		continue_btn.grab_focus()
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue"
		new_game_btn.grab_focus()
	cleared_badge.visible = GameConstants.cleared_game
	var star_l: Control = $Center/Content/ClearedBadge/BadgeRow/StarLeft
	var star_r: Control = $Center/Content/ClearedBadge/BadgeRow/StarRight
	star_l.draw.connect(_draw_badge_star.bind(star_l))
	star_r.draw.connect(_draw_badge_star.bind(star_r))
	MenuSfx.hook_buttons(self)
	MusicManager.play_title_theme()


func _process(delta: float) -> void:
	elapsed += delta
	# Independently hover the hero flaming capsule and the wordmark logo.
	hero_tex.position.y = sin(elapsed * 2.75) * 5.5
	hero_tex.rotation = sin(elapsed * 1.65 + 0.8) * 0.024
	logo_tex.position.y = -18.0 + sin(elapsed * 2.15 + 1.4) * 4.5
	logo_tex.rotation = sin(elapsed * 1.35 + 0.5) * 0.012

	if elapsed < FADE_IN_TIME:
		fade_overlay.modulate.a = clampf(1.0 - elapsed / FADE_IN_TIME, 0.0, 1.0)
	else:
		fade_overlay.modulate.a = 0.0
		fade_overlay.visible = false


func _on_new_game_pressed() -> void:
	GameConstants.pending_start_level = 1
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_continue_pressed() -> void:
	GameConstants.pending_start_level = save_level
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _draw_badge_star(ctrl: Control) -> void:
	var c: Vector2 = ctrl.size * 0.5
	var pts := PackedVector2Array()
	for i in range(10):
		var a: float = -PI * 0.5 + float(i) * (TAU / 10.0)
		var r: float = 6.5 if i % 2 == 0 else 2.8
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	ctrl.draw_colored_polygon(pts, Color(1.0, 0.84, 0.28, 1.0))
