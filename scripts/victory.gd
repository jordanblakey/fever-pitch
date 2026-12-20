extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const SPLASH_SCENE_PATH: String = "res://scenes/splash.tscn"
const INTRO_DURATION: float = 2.4

@onready var stage: Control = $Stage
@onready var front_stage: Control = $FrontStage
@onready var hand_left: TextureRect = $HandsLayer/HandLeft
@onready var hand_right: TextureRect = $HandsLayer/HandRight
@onready var hero_tex: TextureRect = $Center/VBox/HeroHolder/HeroTex
@onready var stars_row: Control = $Center/VBox/StarsRow
@onready var title_lbl: Label = $Center/VBox/TitleLabel
@onready var epilogue_lbl: Label = $Center/VBox/EpilogueLabel
@onready var score_lbl: Label = $Center/VBox/ScoreBadge/ScoreLabel
@onready var score_badge: PanelContainer = $Center/VBox/ScoreBadge
@onready var buttons_box: HBoxContainer = $Center/VBox/Buttons
@onready var play_again_btn: Button = $Center/VBox/Buttons/PlayAgainButton
@onready var leaderboard_btn: Button = $Center/VBox/Buttons/LeaderboardButton
@onready var menu_btn: Button = $Center/VBox/Buttons/MenuButton
@onready var fade_overlay: ColorRect = $FadeOverlay

var elapsed: float = 0.0
var revealed_buttons: bool = false
var confetti: Array[Dictionary] = []
var parade: Array[Dictionary] = []
var puff_particles: Array[Dictionary] = []
var _puff_rng := RandomNumberGenerator.new()
var _leaderboard_ui: Dictionary = {}
var _lb_submit_box: HBoxContainer = null
var _lb_name_input: LineEdit = null
var _lb_submit_btn: Button = null
var _lb_submitted: bool = false
var _lb_rank: int = -1


func _ready() -> void:
	fade_overlay.visible = true
	fade_overlay.modulate.a = 1.0
	score_lbl.text = "SCORE  %d   |   BEST  %d" % [GameConstants.last_victory_score, GameConstants.last_victory_best]
	score_badge.modulate.a = 0.0
	epilogue_lbl.modulate.a = 0.0
	buttons_box.modulate.a = 0.0
	play_again_btn.disabled = true
	leaderboard_btn.disabled = true
	menu_btn.disabled = true

	play_again_btn.pressed.connect(_on_play_again)
	leaderboard_btn.pressed.connect(_on_leaderboard_pressed)
	menu_btn.pressed.connect(_on_main_menu)
	stage.draw.connect(_draw_stage)
	front_stage.draw.connect(_draw_front_stage)
	stars_row.draw.connect(_draw_stars)

	_init_confetti()
	_init_parade()
	_puff_rng.seed = 4242
	_setup_victory_leaderboard()
	MenuSfx.hook_buttons(self)
	MenuSfx.start_fire_ambience()
	MusicManager.play_title_theme()


func _exit_tree() -> void:
	MenuSfx.stop_fire_ambience()


func _init_confetti() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2020
	for i in range(44):
		confetti.append({
			"x": rng.randf_range(0.04, 0.96),
			"y": rng.randf_range(0.0, 1.0),
			"vy": rng.randf_range(26.0, 62.0),
			"drift": rng.randf_range(-18.0, 18.0),
			"phase": rng.randf_range(0.0, TAU),
			"size": rng.randf_range(3.0, 7.0),
			"color_idx": i % 3,
			"is_bubble": i % 3 == 0,
		})


func _init_parade() -> void:
	# Classic NES-style pathogen parade across the bottom stage.
	for i in range(Strains.ROSTER.size()):
		var entry: Dictionary = Strains.ROSTER[i]
		parade.append({
			"x": -60.0 - float(i) * 76.0,
			"shape": int(entry["shape"]),
			"variant": int(entry.get("variant", 0)),
			"color_idx": i % 3,
			"bob_phase": float(i) * 0.8,
			"popped": false,
			"pop_t": 0.0,
		})


func _input(event: InputEvent) -> void:
	var lb_ov: Control = _leaderboard_ui.get("overlay") as Control
	if lb_ov != null and lb_ov.visible:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_close_leaderboard()
			get_viewport().set_input_as_handled()
		return
	if not revealed_buttons and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		elapsed = maxf(elapsed, INTRO_DURATION)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	elapsed += delta

	if elapsed < 0.4:
		fade_overlay.modulate.a = clampf(1.0 - elapsed / 0.4, 0.0, 1.0)
	else:
		fade_overlay.modulate.a = 0.0
		fade_overlay.visible = false

	# Hero flaming capsule swoops in, then hovers triumphantly.
	var swoop: float = clampf(elapsed / 0.9, 0.0, 1.0)
	var ease_swoop: float = 1.0 - pow(1.0 - swoop, 3.0)
	hero_tex.position.y = lerpf(-110.0, 0.0, ease_swoop) + sin(elapsed * 2.8) * 6.0
	hero_tex.rotation = sin(elapsed * 1.7) * 0.035
	hero_tex.scale = Vector2.ONE * lerpf(0.65, 1.0, ease_swoop)

	# Doctor hands hover gently in the background, framing the celebration.
	hand_left.position.y = -18.0 + sin(elapsed * 1.4 + 0.4) * 9.0
	hand_left.rotation = sin(elapsed * 1.05 + 0.2) * 0.024
	hand_right.position.y = -18.0 + sin(elapsed * 1.55 + 2.1) * 9.0
	hand_right.rotation = sin(elapsed * 1.15 + 1.8) * -0.024

	# Stepped epilogue reveal.
	if elapsed < 1.2:
		epilogue_lbl.text = "All 20 pathogens eradicated."
	elif elapsed < 2.4:
		epilogue_lbl.text = "The fever has broken. The lab is clean."
	else:
		epilogue_lbl.text = "The fever has broken. Thanks for playing!"

	epilogue_lbl.modulate.a = clampf((elapsed - 0.55) / 0.5, 0.0, 1.0)
	score_badge.modulate.a = clampf((elapsed - 1.2) / 0.5, 0.0, 1.0)

	if elapsed >= INTRO_DURATION and not revealed_buttons:
		revealed_buttons = true
		play_again_btn.disabled = false
		leaderboard_btn.disabled = false
		menu_btn.disabled = false
		if _lb_submit_btn != null:
			_lb_submit_btn.disabled = _lb_submitted
		play_again_btn.grab_focus()
	if revealed_buttons:
		var reveal_a: float = clampf((elapsed - INTRO_DURATION) / 0.45, 0.0, 1.0)
		buttons_box.modulate.a = reveal_a
		if _lb_submit_box != null:
			_lb_submit_box.modulate.a = reveal_a

	# Update parade specimens marching & bursting into turbulent puffs at center.
	var w: float = maxf(size.x, 1280.0)
	var h: float = maxf(size.y, 720.0)
	var pop_x: float = w * 0.5
	var ground_y: float = h - 54.0
	for item in parade:
		if not item["popped"]:
			item["x"] += 88.0 * delta
			if absf(item["x"] - pop_x) < 14.0 and elapsed > 1.0:
				item["popped"] = true
				item["pop_t"] = 0.0
				var py: float = ground_y + sin(elapsed * 5.0 + float(item["bob_phase"])) * 4.5
				_spawn_puff(Vector2(float(item["x"]), py), int(item["color_idx"]))
				MenuSfx.play_bubble_pop(_puff_rng.randi_range(0, 2), true, 9.5)
			if item["x"] > w + 80.0:
				item["x"] = -80.0
		else:
			item["pop_t"] += delta
			if item["pop_t"] > 0.75:
				item["popped"] = false
				var min_x: float = -60.0
				for other in parade:
					if not other["popped"]:
						min_x = minf(min_x, float(other["x"]))
				item["x"] = min_x - 76.0

	# Step turbulent puff particles.
	var i_p: int = puff_particles.size() - 1
	while i_p >= 0:
		var p: Dictionary = puff_particles[i_p]
		p["age"] += delta
		if float(p["age"]) >= float(p["life"]):
			puff_particles.remove_at(i_p)
		else:
			var vel: Vector2 = p["vel"]
			var curl: float = sin(float(p["age"]) * 12.0 + float(p["phase"])) * 36.0
			var perp := Vector2(-vel.y, vel.x).normalized()
			p["pos"] = p["pos"] + (vel + perp * curl) * delta
			p["vel"] = vel * exp(-2.8 * delta) + Vector2(0.0, -28.0) * delta
		i_p -= 1

	stage.queue_redraw()
	front_stage.queue_redraw()


func _draw_stars() -> void:
	var count: int = 5
	var spacing: float = 28.0
	var start_x: float = stars_row.size.x * 0.5 - spacing * float(count - 1) * 0.5
	var cy: float = stars_row.size.y * 0.5
	for i in range(count):
		var pop_in: float = clampf((elapsed - 0.25 - float(i) * 0.14) / 0.25, 0.0, 1.0)
		if pop_in <= 0.0:
			continue
		var pulse: float = 1.0 + 0.08 * sin(elapsed * 3.5 + float(i) * 0.9)
		var r_outer: float = 9.0 * pop_in * pulse
		var c := Vector2(start_x + float(i) * spacing, cy)
		GameConstants.draw_antibody_orb(stars_row, c, r_outer, 1.0, elapsed + float(i) * 0.4)


func _draw_stage() -> void:
	var s: Vector2 = stage.size
	var palette := [
		Color(1.0, 0.34, 0.46, 0.85),
		Color(1.0, 0.82, 0.24, 0.88),
		Color(0.20, 0.88, 0.82, 0.85),
	]

	# Celebratory rising soap bubbles and golden sparks.
	for c_item in confetti:
		var y_norm: float = fposmod(c_item["y"] - (elapsed * c_item["vy"]) / maxf(s.y, 720.0), 1.0)
		var x: float = c_item["x"] * s.x + sin(elapsed * 2.2 + float(c_item["phase"])) * float(c_item["drift"])
		var y: float = y_norm * s.y
		var col: Color = palette[int(c_item["color_idx"])]
		var r: float = float(c_item["size"])
		if c_item["is_bubble"]:
			stage.draw_arc(Vector2(x, y), r * 1.35, 0.0, TAU, 18, Color(0.84, 0.96, 1.0, 0.45), 1.5, true)
			stage.draw_circle(Vector2(x - r * 0.35, y - r * 0.35), r * 0.28, Color(1.0, 1.0, 1.0, 0.55))
		else:
			stage.draw_circle(Vector2(x, y), r * 0.72, col)

	# Back-half orbiting Golden Antibody Orbs (behind hero capsule).
	_draw_orbiting_orbs(stage, false)

	# Bottom NES-style pathogen parade (mini strains marching and popping into gold stars).
	var ground_y: float = s.y - 54.0
	for item in parade:
		var px: float = float(item["x"])
		if px < -40.0 or px > s.x + 40.0:
			continue
		var py: float = ground_y + sin(elapsed * 5.0 + float(item["bob_phase"])) * 4.5
		if not item["popped"]:
			var cidx: int = int(item["color_idx"])
			Strains.draw_shape(
				stage,
				Vector2(px, py),
				GameConstants.CELL_SIZE * 0.43,
				GameConstants.COLORS[cidx],
				GameConstants.COLORS_DARK[cidx],
				GameConstants.COLORS_LIGHT[cidx],
				int(item["shape"]),
				elapsed * 3.0 + float(item["bob_phase"]),
				1.0,
				0,
				false,
				int(item["variant"])
			)
		else:
			var pt: float = clampf(float(item["pop_t"]) / 0.42, 0.0, 1.0)
			if pt < 1.0:
				var cidx: int = int(item["color_idx"])
				GameConstants.draw_soap_pop(
					stage,
					Vector2(px, py),
					pt,
					12.0,
					28.0,
					GameConstants.COLORS[cidx],
					GameConstants.COLORS_LIGHT[cidx],
					6,
					float(item["bob_phase"])
				)

	# Draw turbulent colored puffs from popped pathogens.
	for p in puff_particles:
		var t_life: float = clampf(float(p["age"]) / float(p["life"]), 0.0, 1.0)
		var inv: float = 1.0 - t_life
		var col: Color = p["color"]
		col.a *= inv
		stage.draw_circle(p["pos"], float(p["radius"]) * (0.45 + 0.55 * inv), col)


func _spawn_puff(origin: Vector2, color_idx: int) -> void:
	var base_col: Color = GameConstants.COLORS[clampi(color_idx, 0, 2)]
	var light_col: Color = GameConstants.COLORS_LIGHT[clampi(color_idx, 0, 2)]
	for i in range(14):
		var ang: float = _puff_rng.randf_range(0.0, TAU)
		var spd: float = _puff_rng.randf_range(38.0, 125.0)
		var col: Color = light_col if i % 3 == 0 else base_col
		col.a = _puff_rng.randf_range(0.75, 0.98)
		puff_particles.append({
			"pos": origin + Vector2(cos(ang), sin(ang)) * _puff_rng.randf_range(0.0, 6.0),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - _puff_rng.randf_range(12.0, 42.0)),
			"radius": _puff_rng.randf_range(3.2, 6.8),
			"age": 0.0,
			"life": _puff_rng.randf_range(0.45, 0.75),
			"phase": _puff_rng.randf_range(0.0, TAU),
			"color": col,
		})


func _draw_front_stage() -> void:
	_draw_orbiting_orbs(front_stage, true)


func _draw_orbiting_orbs(canvas: Control, front_half: bool) -> void:
	var hero_center: Vector2 = hero_tex.get_global_rect().get_center()
	if hero_center == Vector2.ZERO:
		hero_center = Vector2(canvas.size.x * 0.5, canvas.size.y * 0.26)
	var orb_count: int = clampi(GameConstants.unlocked_modes, 1, 3)
	for i in range(orb_count):
		var ang: float = elapsed * 1.45 + float(i) * (TAU / float(orb_count))
		var depth_sin: float = sin(ang)
		if (depth_sin >= 0.0) != front_half:
			continue
		var orb := hero_center + Vector2(cos(ang) * 136.0, depth_sin * 32.0)
		var depth_scale: float = lerpf(0.78, 1.15, (depth_sin + 1.0) * 0.5)
		var orb_r: float = (12.0 + sin(elapsed * 3.0 + float(i)) * 1.0) * depth_scale
		var alpha: float = lerpf(0.68, 1.0, (depth_sin + 1.0) * 0.5)
		GameConstants.draw_antibody_orb(canvas, orb, orb_r, alpha, elapsed)


func _on_play_again() -> void:
	GameConstants.pending_start_level = 1
	GameConstants.pending_start_score = 0
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_main_menu() -> void:
	get_tree().change_scene_to_file(SPLASH_SCENE_PATH)


func _setup_victory_leaderboard() -> void:
	_leaderboard_ui = Leaderboard.create_leaderboard_overlay(self, _close_leaderboard)
	if GameConstants.last_victory_score <= 0 or not Leaderboard.qualifies(GameConstants.last_victory_score):
		return
	var center_vbox: VBoxContainer = $Center/VBox
	_lb_submit_box = HBoxContainer.new()
	_lb_submit_box.name = "VictoryLeaderboardSubmit"
	_lb_submit_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_lb_submit_box.add_theme_constant_override("separation", 10)
	_lb_submit_box.modulate.a = 0.0

	_lb_name_input = LineEdit.new()
	_lb_name_input.text = Leaderboard.get_last_player_name()
	_lb_name_input.placeholder_text = "Your Name"
	_lb_name_input.max_length = Leaderboard.MAX_NAME_LEN
	_lb_name_input.custom_minimum_size = Vector2(180, 40)
	_lb_name_input.add_theme_font_size_override("font_size", 15)
	_lb_name_input.text_submitted.connect(func(_t: String) -> void: _on_lb_submit_pressed())
	_lb_submit_box.add_child(_lb_name_input)

	_lb_submit_btn = Button.new()
	_lb_submit_btn.text = "SAVE TO LEADERBOARD"
	_lb_submit_btn.custom_minimum_size = Vector2(210, 40)
	_lb_submit_btn.add_theme_font_size_override("font_size", 15)
	_lb_submit_btn.disabled = true
	_lb_submit_btn.pressed.connect(_on_lb_submit_pressed)
	_lb_submit_box.add_child(_lb_submit_btn)

	center_vbox.add_child(_lb_submit_box)
	center_vbox.move_child(_lb_submit_box, buttons_box.get_index())


func _on_lb_submit_pressed() -> void:
	if _lb_submitted or GameConstants.last_victory_score <= 0:
		return
	_lb_rank = Leaderboard.submit_score(
		_lb_name_input.text,
		GameConstants.last_victory_score,
		GameConstants.MAX_LEVEL,
		true
	)
	_lb_submitted = true
	_lb_name_input.editable = false
	_lb_submit_btn.disabled = true
	_lb_submit_btn.text = "SAVED (#%d)" % _lb_rank if _lb_rank > 0 else "SAVED"
	leaderboard_btn.grab_focus()


func _on_leaderboard_pressed() -> void:
	Leaderboard.refresh_leaderboard_overlay(_leaderboard_ui, _lb_rank)
	var ov: Control = _leaderboard_ui["overlay"] as Control
	ov.visible = true
	var back_btn: Button = _leaderboard_ui["back_btn"] as Button
	back_btn.grab_focus()


func _close_leaderboard() -> void:
	var ov: Control = _leaderboard_ui["overlay"] as Control
	ov.visible = false
	leaderboard_btn.grab_focus()
