extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const SPLASH_SCENE_PATH: String = "res://scenes/splash.tscn"
const STEAM_STORE_URL: String = "https://store.steampowered.com/app/5949680/"
const STEAM_ICON_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="20" height="20" fill="#FFFFFF"><path d="M11.979 0C5.678 0 .511 4.86.022 11.037l6.432 2.658c.545-.371 1.203-.59 1.912-.59.063 0 .125.004.188.006l2.861-4.142V8.91c0-2.495 2.028-4.524 4.524-4.524 2.494 0 4.524 2.031 4.524 4.527s-2.03 4.525-4.524 4.525h-.105l-4.076 2.911c0 .052.004.105.004.159 0 1.875-1.515 3.396-3.39 3.396-1.635 0-3.016-1.173-3.331-2.727L.436 15.27C1.862 20.307 6.486 24 11.979 24c6.627 0 11.999-5.373 11.999-12S18.605 0 11.979 0zM7.54 18.21l-1.473-.61c.262.543.714.999 1.314 1.25 1.297.539 2.793-.076 3.332-1.375.263-.63.264-1.319.005-1.949s-.75-1.121-1.377-1.383c-.624-.26-1.29-.249-1.878-.03l1.523.63c.956.4 1.409 1.5 1.009 2.455-.397.957-1.497 1.41-2.454 1.012H7.54zm11.415-9.303c0-1.662-1.353-3.015-3.015-3.015-1.665 0-3.015 1.353-3.015 3.015 0 1.665 1.35 3.015 3.015 3.015 1.663 0 3.015-1.35 3.015-3.015zm-5.273-.005c0-1.252 1.013-2.266 2.265-2.266 1.249 0 2.266 1.014 2.266 2.266 0 1.251-1.017 2.265-2.266 2.265-1.253 0-2.265-1.014-2.265-2.265z"/></svg>'
const INTRO_DURATION: float = 10.0

@onready var stage: Control = $Stage
@onready var front_stage: Control = $FrontStage
@onready var hand_left: TextureRect = $HandsLayer/HandLeft
@onready var hand_right: TextureRect = $HandsLayer/HandRight
@onready var hero_tex: TextureRect = $Center/VBox/HeroHolder/HeroTex
@onready var title_lbl: Label = $Center/VBox/HeaderGroup/TitleLabel
@onready var epilogue_lbl: Label = $Center/VBox/HeaderGroup/EpilogueLabel
@onready var mode_icon: TextureRect = $Center/VBox/ScoreBadge/SummaryVBox/ModeRow/ModeIcon
@onready var mode_lbl: Label = $Center/VBox/ScoreBadge/SummaryVBox/ModeRow/ModeLabel
@onready var score_lbl: Label = $Center/VBox/ScoreBadge/SummaryVBox/StatsRow/ScoreCol/ScoreLabel
@onready var best_lbl: Label = $Center/VBox/ScoreBadge/SummaryVBox/StatsRow/BestCol/BestLabel
@onready var score_badge: PanelContainer = $Center/VBox/ScoreBadge
@onready var unlock_notice: HBoxContainer = $Center/VBox/UnlockNotice
@onready var unlock_icon: TextureRect = $Center/VBox/UnlockNotice/UnlockIcon
@onready var unlock_lbl: Label = $Center/VBox/UnlockNotice/UnlockLabel
@onready var wishlist_btn: Button = $Center/VBox/WishlistButton
@onready var continue_prompt_lbl: Label = $Center/VBox/ContinuePromptLabel
@onready var fade_overlay: ColorRect = $FadeOverlay

var elapsed: float = 0.0
var revealed_buttons: bool = false
var confetti: Array[Dictionary] = []
var parade: Array[Dictionary] = []
var puff_particles: Array[Dictionary] = []
var _puff_rng := RandomNumberGenerator.new()


func _ready() -> void:
	fade_overlay.visible = true
	fade_overlay.modulate.a = 1.0
	mode_lbl.text = GameConstants.get_mode_name(GameConstants.last_victory_mode)
	var m_tex: Texture2D = GameConstants.get_mode_icon_texture(GameConstants.last_victory_mode)
	mode_icon.texture = m_tex
	mode_icon.visible = (m_tex != null)
	score_lbl.text = "%d" % GameConstants.last_victory_score
	best_lbl.text = "%d" % GameConstants.last_victory_best
	var demo_epilogue: String = Loc.t("ui.victory.demo_epilogue")
	var s_cap: Label = get_node_or_null("Center/VBox/ScoreBadge/SummaryVBox/StatsRow/ScoreCol/ScoreTitle") as Label
	if s_cap != null:
		s_cap.text = Loc.t("ui.hud.score")
	var b_cap: Label = get_node_or_null("Center/VBox/ScoreBadge/SummaryVBox/StatsRow/BestCol/BestTitle") as Label
	if b_cap != null:
		b_cap.text = Loc.t("ui.hud.best")
	continue_prompt_lbl.text = Loc.t("ui.victory.press_any")
	wishlist_btn.text = Loc.t("ui.victory.wishlist")
	var img := Image.new()
	if img.load_svg_from_string(STEAM_ICON_SVG, 2.0) == OK:
		wishlist_btn.icon = ImageTexture.create_from_image(img)
		wishlist_btn.expand_icon = false
		wishlist_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		wishlist_btn.add_theme_constant_override("h_separation", 8)
	if GameConstants.is_demo():
		title_lbl.text = Loc.t("ui.victory.demo_title")
		epilogue_lbl.text = demo_epilogue
		wishlist_btn.visible = true
		wishlist_btn.modulate.a = 0.0
		wishlist_btn.pressed.connect(_on_wishlist_pressed)
	else:
		title_lbl.text = Loc.t("ui.victory.title")
		epilogue_lbl.text = Loc.t("ui.victory.epilogue")
		wishlist_btn.visible = false
	score_badge.modulate.a = 0.0
	epilogue_lbl.modulate.a = 0.0
	continue_prompt_lbl.modulate.a = 0.0
	if GameConstants.just_unlocked_mode >= 0:
		unlock_notice.visible = true
		unlock_notice.modulate.a = 0.0
		if GameConstants.is_demo():
			unlock_lbl.text = "Cluster Purge & Rising Culture"
		else:
			unlock_lbl.text = GameConstants.get_mode_name(GameConstants.just_unlocked_mode)
		unlock_icon.texture = GameConstants.get_mode_icon_texture(GameConstants.just_unlocked_mode)
	else:
		unlock_notice.visible = false

	stage.draw.connect(_draw_stage)
	front_stage.draw.connect(_draw_front_stage)

	_init_confetti()
	_init_parade()
	_puff_rng.seed = 4242
	MenuSfx.hook_buttons(self)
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
	var is_press: bool = (
		(event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventJoypadButton and event.pressed)
		or (event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
	)
	if not is_press:
		return
	if revealed_buttons:
		if wishlist_btn.visible:
			if event is InputEventMouseButton and wishlist_btn.get_global_rect().has_point(event.position):
				return
			if event is InputEventScreenTouch and wishlist_btn.get_global_rect().has_point(event.position):
				return
		var vp: Viewport = get_viewport()
		if vp != null:
			vp.set_input_as_handled()
		MenuSfx.play_confirm()
		_on_main_menu()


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
	epilogue_lbl.text = Loc.t("ui.victory.demo_epilogue") if GameConstants.is_demo() else Loc.t("ui.victory.epilogue")

	var summary_a: float = clampf((elapsed - 0.65) / 0.5, 0.0, 1.0)
	epilogue_lbl.modulate.a = summary_a
	score_badge.modulate.a = summary_a
	if unlock_notice.visible:
		unlock_notice.modulate.a = summary_a
	if wishlist_btn.visible:
		wishlist_btn.modulate.a = summary_a

	if elapsed >= INTRO_DURATION and not revealed_buttons:
		revealed_buttons = true
	if revealed_buttons:
		var reveal_a: float = clampf((elapsed - INTRO_DURATION) / 0.45, 0.0, 1.0)
		var pulse: float = 0.65 + 0.35 * sin((elapsed - INTRO_DURATION) * 3.0)
		continue_prompt_lbl.modulate.a = reveal_a * pulse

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
	var orb_count: int = clampi(GameConstants.get_cleared_modes_count(), 1, GameConstants.TOTAL_MODES)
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
	GameConstants.just_unlocked_mode = -1
	GameConstants.pending_start_level = 1
	GameConstants.pending_start_score = 0
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_wishlist_pressed() -> void:
	MenuSfx.play_confirm()
	OS.shell_open(STEAM_STORE_URL)


func _on_main_menu() -> void:
	GameConstants.just_unlocked_mode = -1
	get_tree().change_scene_to_file(SPLASH_SCENE_PATH)
