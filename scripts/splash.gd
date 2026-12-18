extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const FADE_IN_TIME: float = 0.35
const HERO_ENTRY_DELAY: float = 0.95
const HERO_ENTRY_TIME: float = 1.0
const TRAIL_COUNT: int = 4

@onready var content: VBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/Emblem
@onready var hero_tex: TextureRect = $Center/Content/Emblem/HeroTex
@onready var logo_tex: TextureRect = $Center/Content/LogoHolder/LogoTex
@onready var cleared_badge: PanelContainer = $Center/Content/ClearedBadge
@onready var badge_orb_l: Control = $Center/Content/ClearedBadge/BadgeRow/StarLeft
@onready var badge_orb_r: Control = $Center/Content/ClearedBadge/BadgeRow/StarRight
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var new_game_btn: Button = $Center/Content/MenuButtons/NewGameButton
@onready var continue_btn: Button = $Center/Content/MenuButtons/ContinueButton
@onready var leaderboard_btn: Button = $LeaderboardButton
@onready var exit_btn: Button = $Center/Content/MenuButtons/ExitButton

var elapsed: float = 0.0
var save_level: int = 1
var _entry_started: bool = false
var _trail_sprites: Array[TextureRect] = []
var _trail_mats: Array[ShaderMaterial] = []
var _leaderboard_ui: Dictionary = {}


func _ready() -> void:
	content.modulate.a = 1.0
	fade_overlay.modulate.a = 1.0
	fade_overlay.visible = true

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	leaderboard_btn.pressed.connect(_on_leaderboard_pressed)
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
	badge_orb_l.draw.connect(_draw_badge_antibody.bind(badge_orb_l, 0.0))
	badge_orb_r.draw.connect(_draw_badge_antibody.bind(badge_orb_r, 1.3))
	_setup_hero_trail()
	hero_tex.visible = false
	_leaderboard_ui = Leaderboard.create_leaderboard_overlay(self, _on_leaderboard_closed)
	MenuSfx.hook_buttons(self)
	_apply_menu_button_sizing()
	MusicManager.play_title_theme()


func _apply_menu_button_sizing() -> void:
	var is_mobile: bool = GameConstants.should_show_touch_controls()
	var btn_h: float = 58.0 if is_mobile else 48.0
	var font_sz: int = 20 if is_mobile else 18
	for btn in [continue_btn, new_game_btn, exit_btn]:
		btn.custom_minimum_size.y = btn_h
		btn.add_theme_font_size_override("font_size", font_sz)
	leaderboard_btn.custom_minimum_size = Vector2(188.0 if is_mobile else 172.0, 52.0 if is_mobile else 44.0)
	leaderboard_btn.add_theme_font_size_override("font_size", 18 if is_mobile else 16)
	var top_menu_btn: Button = new_game_btn if continue_btn.disabled else continue_btn
	leaderboard_btn.focus_neighbor_left = top_menu_btn.get_path()
	leaderboard_btn.focus_neighbor_bottom = top_menu_btn.get_path()
	for btn in [continue_btn, new_game_btn, exit_btn]:
		btn.focus_neighbor_right = leaderboard_btn.get_path()


func _exit_tree() -> void:
	MenuSfx.stop_fire_ambience()


func _setup_hero_trail() -> void:
	var sil_shader := Shader.new()
	sil_shader.code = """shader_type canvas_item;
uniform vec4 silhouette_color : source_color = vec4(1.0, 0.5, 0.1, 1.0);
void fragment() {
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(silhouette_color.rgb, a * silhouette_color.a);
}"""
	var fire_tones: Array[Color] = [
		Color(1.00, 0.62, 0.14, 1.0),
		Color(0.95, 0.34, 0.12, 1.0),
		Color(0.62, 0.14, 0.16, 1.0),
		Color(0.28, 0.07, 0.12, 1.0),
	]
	for i in range(TRAIL_COUNT):
		var ghost := TextureRect.new()
		ghost.texture = hero_tex.texture
		ghost.expand_mode = hero_tex.expand_mode
		ghost.stretch_mode = hero_tex.stretch_mode
		ghost.size = hero_tex.size
		ghost.pivot_offset = hero_tex.pivot_offset
		ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = sil_shader
		mat.set_shader_parameter("silhouette_color", fire_tones[mini(i, fire_tones.size() - 1)])
		ghost.material = mat
		ghost.visible = false
		emblem.add_child(ghost)
		emblem.move_child(ghost, 0)
		_trail_sprites.append(ghost)
		_trail_mats.append(mat)


func _process(delta: float) -> void:
	elapsed += delta
	# Wait ~1s before plunging the flaming hero capsule in from upper-right with a sprite trail.
	var entry_elapsed: float = elapsed - HERO_ENTRY_DELAY
	if entry_elapsed < 0.0:
		hero_tex.visible = false
	else:
		if not _entry_started:
			_entry_started = true
			hero_tex.visible = true
			MenuSfx.play_fire_whoosh()
			MenuSfx.start_fire_ambience()
		var entry_t: float = clampf(entry_elapsed / HERO_ENTRY_TIME, 0.0, 1.0)
		var ease_in: float = 1.0 - pow(1.0 - entry_t, 2.2)
		var hover_y: float = sin(elapsed * 2.75) * 5.5
		var hover_rot: float = sin(elapsed * 1.65 + 0.8) * 0.024
		var start_off := Vector2(323.0, -438.0)
		hero_tex.position = start_off.lerp(Vector2(0.0, hover_y), ease_in)
		hero_tex.rotation = lerpf(-0.18, hover_rot, ease_in)
		hero_tex.scale = Vector2.ONE * lerpf(0.55, 1.0, ease_in)

		if entry_t < 1.0:
			for i in range(_trail_sprites.size()):
				var ghost: TextureRect = _trail_sprites[i]
				# Lag shrinks linearly with (1.0 - entry_t) so all ghosts converge into the pill
				# at the exact instant entry_t reaches 1.0.
				var lag: float = float(i + 1) * 0.065 * (1.0 - entry_t)
				var ghost_t: float = entry_t - lag
				if ghost_t <= 0.0:
					ghost.visible = false
				else:
					var g_ease: float = 1.0 - pow(1.0 - ghost_t, 2.2)
					ghost.visible = true
					ghost.size = hero_tex.size
					ghost.position = start_off.lerp(Vector2(0.0, hover_y), g_ease)
					ghost.rotation = lerpf(-0.18, hover_rot, g_ease)
					ghost.scale = Vector2.ONE * lerpf(0.55, 1.0, g_ease)
		else:
			for ghost in _trail_sprites:
				ghost.visible = false

	logo_tex.position.y = -18.0 + sin(elapsed * 2.15 + 1.4) * 4.5
	logo_tex.rotation = sin(elapsed * 1.35 + 0.5) * 0.012

	if elapsed < FADE_IN_TIME:
		fade_overlay.modulate.a = clampf(1.0 - elapsed / FADE_IN_TIME, 0.0, 1.0)
	else:
		fade_overlay.modulate.a = 0.0
		fade_overlay.visible = false

	if cleared_badge.visible:
		badge_orb_l.queue_redraw()
		badge_orb_r.queue_redraw()


func _on_new_game_pressed() -> void:
	GameConstants.pending_start_level = 1
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_continue_pressed() -> void:
	GameConstants.pending_start_level = save_level
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_leaderboard_pressed() -> void:
	Leaderboard.refresh_leaderboard_overlay(_leaderboard_ui)
	var ov: Control = _leaderboard_ui["overlay"] as Control
	ov.visible = true
	var back_btn: Button = _leaderboard_ui["back_btn"] as Button
	back_btn.grab_focus()


func _on_leaderboard_closed() -> void:
	var ov: Control = _leaderboard_ui["overlay"] as Control
	ov.visible = false
	leaderboard_btn.grab_focus()


func _input(event: InputEvent) -> void:
	var ov: Control = _leaderboard_ui.get("overlay") as Control
	if ov != null and ov.visible and event.is_action_pressed("ui_cancel"):
		MenuSfx.play_back()
		_on_leaderboard_closed()
		get_viewport().set_input_as_handled()


func _draw_badge_antibody(ctrl: Control, phase: float = 0.0) -> void:
	var c: Vector2 = ctrl.size * 0.5
	var t: float = elapsed + phase
	var pulse: float = 0.5 + 0.5 * sin(t * 3.2)
	ctrl.draw_circle(c, 9.8 + pulse * 1.4, Color(1.0, 0.88, 0.36, 0.10 + 0.08 * pulse))
	GameConstants.draw_antibody_orb(ctrl, c, 6.8, 1.0, t * 0.45)
	var shimmer: float = pow(0.5 + 0.5 * sin(t * 2.4), 5.0)
	if shimmer > 0.04:
		var glint: Vector2 = c + Vector2(-2.2, -2.2)
		var glint_col := Color(1.0, 0.98, 0.82, shimmer * 0.88)
		var arm: float = 2.6 * shimmer + 0.8
		ctrl.draw_line(glint + Vector2(-arm, 0.0), glint + Vector2(arm, 0.0), glint_col, 1.3, true)
		ctrl.draw_line(glint + Vector2(0.0, -arm), glint + Vector2(0.0, arm), glint_col, 1.3, true)
