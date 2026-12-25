extends Control

const ROUND_LEVELS: Array[int] = [5, 8, 11, 14, 17]
const DEMO_ROUND_LEVELS: Array[int] = [1, 2, 3, 4, 5]
const WINS_NEEDED: int = 3
const CpuPlayerScript = preload("res://scripts/cpu_player.gd")
const MiniMusicPlayerScript = preload("res://scripts/mini_music_player.gd")

var pattern_bg: Control
var player_board: Board
var cpu_board: Board
var p1_ai: Node
var cpu_ai: Node
var _autopilot: bool = false
var _is_vs_human: bool = false
var _is_online: bool = false
var _pre_online_mode: int = GameConstants.RunMode.STANDARD
var _online_waiting: bool = false
var _countdown_active: bool = false
var _countdown_timer: float = 0.0
var _countdown_step_dur: float = 1.0
var _countdown_last_step: int = -1
var _countdown_banner: ColorRect = null
var _countdown_lbl: Label = null
var _pending_online_start: bool = false
var _waiting_for_start: bool = false
var _ready_ping_timer: float = 0.0
var _net_state_timer: float = 0.0
var _mini_player: Control

var p1_next: NextPreview
var p1_fever_bar: ProgressBar
var p1_fever_bg: StyleBoxFlat
var p1_fever_fill: StyleBoxFlat
var p1_target_fever: float = 0.0
var p1_displayed_fever: float = 0.0
var p1_virus_lbl: Label
var p1_score_lbl: Label
var p1_garbage_lbl: Label
var p1_title_lbl: Label
var p1_avatar_frame: PanelContainer
var p1_avatar_rect: TextureRect
var p1_pips: Array[Control] = []

var cpu_next: NextPreview
var cpu_fever_bar: ProgressBar
var cpu_fever_bg: StyleBoxFlat
var cpu_fever_fill: StyleBoxFlat
var cpu_target_fever: float = 0.0
var cpu_displayed_fever: float = 0.0
var cpu_virus_lbl: Label
var cpu_score_lbl: Label
var cpu_garbage_lbl: Label
var cpu_title_lbl: Label
var cpu_avatar_frame: PanelContainer
var cpu_avatar_rect: TextureRect
var cpu_pips: Array[Control] = []

var round_lbl: Label
var round_sub_lbl: Label

var overlay: ColorRect
var _victory_sparkle: ClearSparkle = null
var _loser_microscopy: PauseMicroscopy = null
var overlay_card: PanelContainer
var overlay_card_sb: StyleBoxFlat
var overlay_winner_wrap: CenterContainer
var overlay_winner_frame: PanelContainer
var overlay_winner_rect: TextureRect
var overlay_runnerup_row: HBoxContainer
var overlay_runnerup_frame: PanelContainer
var overlay_runnerup_rect: TextureRect
var overlay_runnerup_lbl: Label
var overlay_left_arrow: Control
var overlay_right_arrow: Control
var overlay_title: Label
var overlay_sub: Label
var _overlay_invite_opened: bool = false
var _circle_shader: Shader = null
var primary_btn: Button
var secondary_btn: Button
var menu_btn: Button
var debug_btn: Button
var pause_vbox: VBoxContainer
var debug_vbox: VBoxContainer
var debug_autopilot_btn: Button
var debug_autopilot_diff_btn: Button
var debug_speed_btn: Button
var _sim_speed: float = 1.0
var debug_back_btn: Button

var round_idx: int = 0
var p1_wins: int = 0
var cpu_wins: int = 0
var round_active: bool = false
var match_over: bool = false
var paused: bool = false
var current_state: GameConstants.State = GameConstants.State.FALLING
var _anim_time: float = 0.0
var _round_elapsed: float = 0.0
var _p1_drops: int = 0
var _cpu_drops: int = 0
var _p1_atk_sent: int = 0
var _cpu_atk_sent: int = 0


func _ready() -> void:
	_pre_online_mode = GameConstants.run_mode
	if GameConstants.run_mode >= GameConstants.unlocked_modes or GameConstants.run_mode < 0:
		GameConstants.run_mode = GameConstants.RunMode.STANDARD
	_is_online = GameConstants.vs_online
	_is_vs_human = GameConstants.vs_human and not _is_online
	GameConstants.is_vs_cpu = not _is_vs_human
	if GameConstants.is_debug_menu_enabled() and not _is_online:
		_autopilot = GameConstants.debug_autopilot
		_sim_speed = GameConstants.debug_sim_speed
		Engine.time_scale = _sim_speed
	_build_ui()
	MenuSfx.hook_buttons(self)
	MusicManager.play_gameplay_music()
	if _is_online:
		_setup_online()
	else:
		_start_round(0)


func _process(delta: float) -> void:
	_anim_time += delta
	if round_active and not paused:
		_round_elapsed += delta
	for i in range(mini(p1_wins, p1_pips.size())):
		p1_pips[i].queue_redraw()
	for i in range(mini(cpu_wins, cpu_pips.size())):
		cpu_pips[i].queue_redraw()

	var p1_speed: float = 7.5 if p1_target_fever > p1_displayed_fever else 4.5
	p1_displayed_fever = lerpf(p1_displayed_fever, p1_target_fever, clampf(delta * p1_speed, 0.0, 1.0))
	if absf(p1_target_fever - p1_displayed_fever) < 0.05:
		p1_displayed_fever = p1_target_fever
	GameConstants.apply_fever_bar_visuals(p1_fever_bar, p1_displayed_fever, _anim_time, p1_fever_bg, p1_fever_fill)

	var cpu_speed: float = 7.5 if cpu_target_fever > cpu_displayed_fever else 4.5
	cpu_displayed_fever = lerpf(cpu_displayed_fever, cpu_target_fever, clampf(delta * cpu_speed, 0.0, 1.0))
	if absf(cpu_target_fever - cpu_displayed_fever) < 0.05:
		cpu_displayed_fever = cpu_target_fever
	GameConstants.apply_fever_bar_visuals(cpu_fever_bar, cpu_displayed_fever, _anim_time, cpu_fever_bg, cpu_fever_fill)

	if _is_online and _waiting_for_start and not SteamMP.is_host and SteamMP.has_peer():
		_ready_ping_timer -= delta
		if _ready_ping_timer <= 0.0:
			_ready_ping_timer = 0.4
			SteamMP.send_msg({"t": "ready"}, true)

	if _is_online and _countdown_active and not paused:
		_countdown_timer -= delta
		var step: int = ceili(_countdown_timer / _countdown_step_dur)
		if step != _countdown_last_step:
			_countdown_last_step = step
			if _countdown_lbl != null:
				if step > 0:
					_countdown_lbl.text = str(step)
					_countdown_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
					if _countdown_banner != null:
						_countdown_banner.visible = true
					MenuSfx.play_move()
				else:
					_countdown_lbl.text = Loc.t("ui.mp.go")
					_countdown_lbl.add_theme_color_override("font_color", Color(0.32, 0.98, 0.86))
					if _countdown_banner != null:
						_countdown_banner.visible = true
					MenuSfx.play_stage_clear()
		if _countdown_timer <= -0.35:
			_countdown_active = false
			if _countdown_banner != null:
				_countdown_banner.visible = false
			player_board.set_process(true)
			player_board.set_process_unhandled_input(not _autopilot)
			p1_ai.set_process(_autopilot)

	if _is_online and round_active and not _countdown_active and SteamMP.has_peer():
		_net_state_timer += delta
		if _net_state_timer >= 0.08:
			_net_state_timer = 0.0
			_send_online_snapshot()


func _build_ui() -> void:
	pattern_bg = Control.new()
	pattern_bg.set_script(load("res://scripts/pattern_bg.gd"))
	pattern_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	pattern_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pattern_bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 14)
	margin.add_child(hbox)

	var bold_font: Font = ResourceLoader.load("res://assets/fonts/Poppins-Bold.ttf") as Font

	# Left HUD (Player / Player 1 / Local Steam Gamertag)
	var p1_title: String = SteamMP.get_local_name() if _is_online else ("Player 1" if _is_vs_human else "YOU")
	var p1_panel := _make_side_hud(p1_title, Color(0.28, 0.92, 0.88), bold_font, true)
	hbox.add_child(p1_panel["card"])
	p1_title_lbl = p1_panel["title"]
	p1_avatar_frame = p1_panel["avatar_frame"]
	p1_avatar_rect = p1_panel["avatar_rect"]
	p1_pips = p1_panel["pips"]
	p1_next = p1_panel["next"]
	p1_fever_bar = p1_panel["fever"]
	p1_fever_bg = p1_panel["fever_bg"]
	p1_fever_fill = p1_panel["fever_fill"]
	p1_virus_lbl = p1_panel["viruses"]
	p1_score_lbl = p1_panel["score"]
	p1_garbage_lbl = p1_panel["garbage"]

	# Player Bottle
	var p1_wrap := Control.new()
	p1_wrap.custom_minimum_size = Vector2(338, 656)
	p1_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(p1_wrap)

	player_board = Board.new()
	player_board.accept_local_input = true
	player_board.is_versus_board = true
	player_board.input_player_id = 1 if _is_vs_human else 0
	player_board.scale = Vector2(0.94, 0.94)
	p1_wrap.add_child(player_board)

	# Center Match Banner
	var center_col := VBoxContainer.new()
	center_col.custom_minimum_size = Vector2(116, 0)
	center_col.alignment = BoxContainer.ALIGNMENT_CENTER
	center_col.add_theme_constant_override("separation", 8)
	hbox.add_child(center_col)

	var vs_lbl := Label.new()
	vs_lbl.text = "VS"
	vs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vs_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	if bold_font != null:
		vs_lbl.add_theme_font_override("font", bold_font)
	vs_lbl.add_theme_font_size_override("font_size", 32)
	center_col.add_child(vs_lbl)

	round_lbl = Label.new()
	round_lbl.text = Loc.t("ui.mp.round_upper") % 1
	round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if bold_font != null:
		round_lbl.add_theme_font_override("font", bold_font)
	round_lbl.add_theme_font_size_override("font_size", 16)
	center_col.add_child(round_lbl)

	round_sub_lbl = Label.new()
	round_sub_lbl.text = "Best of 5\nLevel 5\nStandard"
	round_sub_lbl.custom_minimum_size.x = 116
	round_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	round_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_sub_lbl.add_theme_color_override("font_color", Color(0.68, 0.94, 0.92, 0.9))
	round_sub_lbl.add_theme_font_size_override("font_size", 12)
	center_col.add_child(round_sub_lbl)

	# CPU Bottle
	var cpu_wrap := Control.new()
	cpu_wrap.custom_minimum_size = Vector2(338, 656)
	cpu_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(cpu_wrap)

	cpu_board = Board.new()
	cpu_board.accept_local_input = _is_vs_human
	cpu_board.is_versus_board = true
	cpu_board.remote_view_only = _is_online
	cpu_board.input_player_id = 2 if _is_vs_human else 0
	cpu_board.scale = Vector2(0.94, 0.94)
	cpu_wrap.add_child(cpu_board)

	cpu_ai = CpuPlayerScript.new()
	cpu_ai.board = cpu_board
	cpu_ai.difficulty = GameConstants.cpu_difficulty
	cpu_ai.set_process(not _is_vs_human)
	add_child(cpu_ai)

	p1_ai = CpuPlayerScript.new()
	p1_ai.board = player_board
	p1_ai.difficulty = GameConstants.CpuDifficulty.CHILL if _is_vs_human else GameConstants.cpu_difficulty
	p1_ai.set_process(_autopilot)
	add_child(p1_ai)
	player_board.accept_local_input = not _autopilot

	# Right HUD (CPU / Player 2 / Online Steam Gamertag)
	var cpu_title: String = _peer_display_name() if _is_online else ("Player 2" if _is_vs_human else ("CPU (%s)" % GameConstants.get_cpu_difficulty_name(GameConstants.cpu_difficulty)))
	var cpu_panel := _make_side_hud(cpu_title, Color(1.0, 0.48, 0.56), bold_font, false)
	hbox.add_child(cpu_panel["card"])
	cpu_title_lbl = cpu_panel["title"]
	cpu_avatar_frame = cpu_panel["avatar_frame"]
	cpu_avatar_rect = cpu_panel["avatar_rect"]
	cpu_pips = cpu_panel["pips"]
	cpu_next = cpu_panel["next"]
	cpu_fever_bar = cpu_panel["fever"]
	cpu_fever_bg = cpu_panel["fever_bg"]
	cpu_fever_fill = cpu_panel["fever_fill"]
	cpu_virus_lbl = cpu_panel["viruses"]
	cpu_score_lbl = cpu_panel["score"]
	cpu_garbage_lbl = cpu_panel["garbage"]

	# Wire board signals
	player_board.stats_changed.connect(_on_p1_stats)
	player_board.next_capsule_changed.connect(func(a: int, b: int, c: int) -> void: p1_next.set_capsule(a, b, c))
	player_board.next_antibody_changed.connect(func(en: bool) -> void: p1_next.set_antibody(en))
	player_board.garbage_changed.connect(func(g: int) -> void: _update_garbage_lbl(p1_garbage_lbl, g))
	if _is_online:
		player_board.attack_sent.connect(func(amt: int) -> void: SteamMP.send_garbage(amt))
		player_board.hard_dropped.connect(func(c: int, r: int, r0: int, r1: int, ca: int, cb: int, cc: int) -> void:
			SteamMP.send_msg({"t": "hd", "c": c, "r": r, "r0": r0, "r1": r1, "ca": ca, "cb": cb, "cc": cc}, false)
		)
		player_board.cells_cleared.connect(func(items: Array, ch: int, v_hit: int) -> void:
			SteamMP.send_msg({"t": "clr", "cells": items, "chain": ch, "v": v_hit}, true)
		)
	else:
		player_board.attack_sent.connect(cpu_board.receive_garbage)
	player_board.attack_sent.connect(func(amt: int) -> void: _p1_atk_sent += amt)
	player_board.state_changed.connect(_on_p1_state)

	cpu_board.stats_changed.connect(_on_cpu_stats)
	cpu_board.next_capsule_changed.connect(func(a: int, b: int, c: int) -> void: cpu_next.set_capsule(a, b, c))
	cpu_board.next_antibody_changed.connect(func(en: bool) -> void: cpu_next.set_antibody(en))
	cpu_board.garbage_changed.connect(func(g: int) -> void: _update_garbage_lbl(cpu_garbage_lbl, g))
	if not _is_online:
		cpu_board.attack_sent.connect(player_board.receive_garbage)
	cpu_board.attack_sent.connect(func(amt: int) -> void: _cpu_atk_sent += amt)
	cpu_board.state_changed.connect(_on_cpu_state)

	_build_overlay(bold_font)
	_countdown_banner = ColorRect.new()
	_countdown_banner.anchor_left = 0.0
	_countdown_banner.anchor_right = 1.0
	_countdown_banner.anchor_top = 0.5
	_countdown_banner.anchor_bottom = 0.5
	_countdown_banner.offset_top = -74.0
	_countdown_banner.offset_bottom = 74.0
	_countdown_banner.color = Color(0.05, 0.03, 0.12, 0.90)
	_countdown_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_banner.visible = false
	add_child(_countdown_banner)

	var top_bar := ColorRect.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_bottom = 4.0
	top_bar.color = Color(1.0, 0.82, 0.28, 0.92)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_banner.add_child(top_bar)

	var bot_bar := ColorRect.new()
	bot_bar.anchor_left = 0.0
	bot_bar.anchor_right = 1.0
	bot_bar.anchor_top = 1.0
	bot_bar.anchor_bottom = 1.0
	bot_bar.offset_top = -4.0
	bot_bar.color = Color(1.0, 0.82, 0.28, 0.92)
	bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_banner.add_child(bot_bar)

	_countdown_lbl = Label.new()
	_countdown_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_countdown_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_lbl.add_theme_font_size_override("font_size", 96)
	_countdown_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
	_countdown_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.09))
	_countdown_lbl.add_theme_constant_override("outline_size", 10)
	if bold_font != null:
		_countdown_lbl.add_theme_font_override("font", bold_font)
	_countdown_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_banner.add_child(_countdown_lbl)
	_mini_player = MiniMusicPlayerScript.new()
	add_child(_mini_player)


func _make_side_hud(title_text: String, accent: Color, bold_font: Font, is_p1: bool) -> Dictionary:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(186, 0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.08, 0.20, 0.90)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.45)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(18)
	card.add_theme_stylebox_override("panel", sb)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 16)
	card.add_child(m)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)

	var av_bundle := _make_circle_avatar(54, accent)
	var av_center := CenterContainer.new()
	av_center.visible = _is_online
	av_center.add_child(av_bundle["frame"])
	v.add_child(av_center)

	var title_lbl := Label.new()
	title_lbl.text = title_text
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.add_theme_color_override("font_color", accent)
	if bold_font != null:
		title_lbl.add_theme_font_override("font", bold_font)
	title_lbl.add_theme_font_size_override("font_size", 16 if _is_online else 18)
	v.add_child(title_lbl)

	var pips_row := HBoxContainer.new()
	pips_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pips_row.add_theme_constant_override("separation", 6)
	v.add_child(pips_row)

	var pips_arr: Array[Control] = []
	for pi in range(WINS_NEEDED):
		var pip := Control.new()
		pip.custom_minimum_size = Vector2(28, 28)
		pip.draw.connect(_draw_antibody_pip.bind(pip, pi, is_p1))
		pips_row.add_child(pip)
		pips_arr.append(pip)

	var next_lbl := Label.new()
	next_lbl.text = Loc.t("ui.mp.next")
	next_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_lbl.add_theme_color_override("font_color", Color(0.62, 0.94, 0.92, 0.88))
	next_lbl.add_theme_font_size_override("font_size", 12)
	v.add_child(next_lbl)

	var next_prev := NextPreview.new()
	next_prev.custom_minimum_size = Vector2(0, 56)
	v.add_child(next_prev)

	var f_lbl := Label.new()
	f_lbl.text = Loc.t("ui.mp.fever")
	f_lbl.add_theme_color_override("font_color", Color(0.62, 0.94, 0.92, 0.88))
	f_lbl.add_theme_font_size_override("font_size", 12)
	v.add_child(f_lbl)

	var f_bar := ProgressBar.new()
	f_bar.custom_minimum_size = Vector2(0, 18)
	f_bar.show_percentage = false
	var f_styles: Dictionary = GameConstants.setup_fever_bar_styles(f_bar, 8, 2)
	GameConstants.apply_fever_bar_visuals(f_bar, 0.0, 0.0, f_styles["bg"], f_styles["fill"])
	v.add_child(f_bar)

	var v_cap := Label.new()
	v_cap.text = Loc.t("ui.mp.viruses")
	v_cap.add_theme_color_override("font_color", Color(0.62, 0.94, 0.92, 0.88))
	v_cap.add_theme_font_size_override("font_size", 12)
	v.add_child(v_cap)

	var v_val := Label.new()
	v_val.text = "0"
	if bold_font != null:
		v_val.add_theme_font_override("font", bold_font)
	v_val.add_theme_font_size_override("font_size", 24)
	v.add_child(v_val)

	var s_cap := Label.new()
	s_cap.text = Loc.t("ui.mp.score")
	s_cap.add_theme_color_override("font_color", Color(0.62, 0.94, 0.92, 0.88))
	s_cap.add_theme_font_size_override("font_size", 12)
	v.add_child(s_cap)

	var s_val := Label.new()
	s_val.text = "0"
	if bold_font != null:
		s_val.add_theme_font_override("font", bold_font)
	s_val.add_theme_font_size_override("font_size", 22)
	v.add_child(s_val)

	var g_lbl := Label.new()
	g_lbl.text = ""
	g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.52))
	if bold_font != null:
		g_lbl.add_theme_font_override("font", bold_font)
	g_lbl.add_theme_font_size_override("font_size", 13)
	v.add_child(g_lbl)

	return {
		"card": card,
		"title": title_lbl,
		"avatar_frame": av_bundle["frame"],
		"avatar_rect": av_bundle["rect"],
		"pips": pips_arr,
		"next": next_prev,
		"fever": f_bar,
		"fever_bg": f_styles["bg"],
		"fever_fill": f_styles["fill"],
		"viruses": v_val,
		"score": s_val,
		"garbage": g_lbl,
	}


func _build_overlay(bold_font: Font) -> void:
	overlay = ColorRect.new()
	overlay.name = "Overlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.04, 0.03, 0.09, 0.78)
	overlay.visible = false
	add_child(overlay)

	_victory_sparkle = ClearSparkle.new()
	_victory_sparkle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_victory_sparkle.visible = false
	overlay.add_child(_victory_sparkle)

	_loser_microscopy = PauseMicroscopy.new()
	_loser_microscopy.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loser_microscopy.visible = false
	overlay.add_child(_loser_microscopy)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(400, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.09, 0.22, 0.96)
	sb.border_color = Color(0.28, 0.88, 0.84, 0.75)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(24)
	card.add_theme_stylebox_override("panel", sb)
	overlay_card = card
	overlay_card_sb = sb
	center.add_child(card)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 28)
	m.add_theme_constant_override("margin_right", 28)
	m.add_theme_constant_override("margin_top", 24)
	m.add_theme_constant_override("margin_bottom", 24)
	card.add_child(m)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)

	var win_av := _make_circle_avatar(92, Color(1.0, 0.84, 0.28))
	overlay_winner_frame = win_av["frame"]
	overlay_winner_rect = win_av["rect"]
	overlay_winner_wrap = CenterContainer.new()
	overlay_winner_wrap.visible = false
	overlay_winner_wrap.add_child(overlay_winner_frame)
	v.add_child(overlay_winner_wrap)

	var title_row := HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 12)
	v.add_child(title_row)

	overlay_left_arrow = _make_dir_arrow(-1, Color(0.28, 0.92, 0.88))
	overlay_left_arrow.visible = false
	title_row.add_child(overlay_left_arrow)

	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	if bold_font != null:
		overlay_title.add_theme_font_override("font", bold_font)
	overlay_title.add_theme_font_size_override("font_size", 28)
	title_row.add_child(overlay_title)

	overlay_right_arrow = _make_dir_arrow(1, Color(1.0, 0.45, 0.58))
	overlay_right_arrow.visible = false
	title_row.add_child(overlay_right_arrow)

	overlay_sub = Label.new()
	overlay_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_sub.add_theme_font_size_override("font_size", 15)
	v.add_child(overlay_sub)

	overlay_runnerup_row = HBoxContainer.new()
	overlay_runnerup_row.alignment = BoxContainer.ALIGNMENT_CENTER
	overlay_runnerup_row.add_theme_constant_override("separation", 8)
	overlay_runnerup_row.visible = false
	var ru_av := _make_circle_avatar(38, Color(0.55, 0.58, 0.68))
	overlay_runnerup_frame = ru_av["frame"]
	overlay_runnerup_frame.modulate = Color(0.75, 0.78, 0.86, 0.82)
	overlay_runnerup_rect = ru_av["rect"]
	overlay_runnerup_row.add_child(overlay_runnerup_frame)
	overlay_runnerup_lbl = Label.new()
	overlay_runnerup_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	overlay_runnerup_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.86, 0.90))
	overlay_runnerup_lbl.add_theme_font_size_override("font_size", 14)
	overlay_runnerup_row.add_child(overlay_runnerup_lbl)
	v.add_child(overlay_runnerup_row)

	pause_vbox = VBoxContainer.new()
	pause_vbox.add_theme_constant_override("separation", 10)
	v.add_child(pause_vbox)

	primary_btn = Button.new()
	primary_btn.custom_minimum_size.y = 46
	primary_btn.pressed.connect(_on_primary_pressed)
	pause_vbox.add_child(primary_btn)

	secondary_btn = Button.new()
	secondary_btn.custom_minimum_size.y = 44
	secondary_btn.pressed.connect(_on_secondary_pressed)
	pause_vbox.add_child(secondary_btn)

	debug_btn = Button.new()
	debug_btn.text = Loc.t("ui.pause.debug")
	debug_btn.custom_minimum_size.y = 44
	debug_btn.visible = GameConstants.is_debug_menu_enabled()
	debug_btn.pressed.connect(_open_debug_menu)
	pause_vbox.add_child(debug_btn)

	menu_btn = Button.new()
	menu_btn.text = Loc.t("ui.pause.main_menu")
	menu_btn.custom_minimum_size.y = 44
	menu_btn.pressed.connect(_on_menu_pressed)
	pause_vbox.add_child(menu_btn)

	debug_vbox = VBoxContainer.new()
	debug_vbox.add_theme_constant_override("separation", 8)
	debug_vbox.visible = false
	v.add_child(debug_vbox)

	var make_dbg_btn := func(label: String, fn: Callable) -> Button:
		var b := Button.new()
		b.text = label
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 38
		b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(fn)
		return b

	var add_dbg_row := func(left_b: Button, right_b: Button) -> HBoxContainer:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(left_b)
		row.add_child(right_b)
		debug_vbox.add_child(row)
		return row

	var win_b: Button = make_dbg_btn.call("Win Round", func() -> void: _toggle_pause(); player_board.debug_clear_all_viruses())
	var lose_b: Button = make_dbg_btn.call("Lose Round", func() -> void: _toggle_pause(); player_board.debug_trigger_game_over())
	add_dbg_row.call(win_b, lose_b)

	var g_cpu_b: Button = make_dbg_btn.call("Garbage x3 -> CPU", func() -> void: cpu_board.receive_garbage(3))
	var g_you_b: Button = make_dbg_btn.call("Garbage x3 -> You", func() -> void: player_board.receive_garbage(3))
	add_dbg_row.call(g_cpu_b, g_you_b)

	var fever_b: Button = make_dbg_btn.call("Player Fever 100%", func() -> void: player_board.debug_set_fever(100.0))
	var fps_b: Array[Button] = []
	var fps_btn: Button = make_dbg_btn.call("FPS: %s" % ("ON" if GameConstants.show_fps else "OFF"), func() -> void:
		GameConstants.show_fps = not GameConstants.show_fps
		GameConstants.save_settings()
		DebugFps.set_enabled(GameConstants.show_fps)
		fps_b[0].text = "FPS: %s" % ("ON" if GameConstants.show_fps else "OFF")
	)
	fps_b.append(fps_btn)
	add_dbg_row.call(fever_b, fps_btn)

	debug_autopilot_btn = make_dbg_btn.call("Autopilot: %s" % ("ON" if _autopilot else "OFF"), _on_toggle_autopilot)
	debug_speed_btn = make_dbg_btn.call("Speed: %dx" % int(_sim_speed), _on_cycle_speed)
	add_dbg_row.call(debug_autopilot_btn, debug_speed_btn)

	debug_autopilot_diff_btn = make_dbg_btn.call("AP Skill: %s" % GameConstants.get_cpu_difficulty_name(p1_ai.difficulty if p1_ai != null else GameConstants.cpu_difficulty), _on_cycle_autopilot_diff)
	debug_vbox.add_child(debug_autopilot_diff_btn)

	debug_back_btn = Button.new()
	debug_back_btn.text = Loc.t("ui.btn.back")
	debug_back_btn.custom_minimum_size.y = 40
	debug_back_btn.pressed.connect(_close_debug_menu)
	debug_vbox.add_child(debug_back_btn)


func _start_round(idx: int) -> void:
	round_idx = idx
	round_active = true
	match_over = false
	paused = false
	_round_elapsed = 0.0
	_p1_drops = 0
	_cpu_drops = 0
	_p1_atk_sent = 0
	_cpu_atk_sent = 0
	current_state = GameConstants.State.FALLING
	overlay.visible = false
	if _victory_sparkle != null:
		_victory_sparkle.set_active(false)
	if _loser_microscopy != null:
		_loser_microscopy.set_active(false, false)
	var lvl: int = _round_levels()[clampi(idx, 0, _round_levels().size() - 1)]
	var match_seed: int = int(Time.get_ticks_usec()) ^ (idx * 7919)
	round_lbl.text = Loc.t("ui.mp.round_upper") % (idx + 1)
	round_sub_lbl.text = Loc.t("ui.mp.bo5_sub") % [lvl, GameConstants.get_mode_name(GameConstants.run_mode)]
	pattern_bg.set_level(lvl)
	_refresh_pips()

	var p1_score: int = player_board.score if idx > 0 else 0
	var cpu_score: int = cpu_board.score if idx > 0 else 0
	player_board.set_process(true)
	cpu_board.set_process(not _is_online)
	player_board.set_process_unhandled_input(not _autopilot)
	cpu_board.set_process_unhandled_input(_is_vs_human)
	p1_ai.set_process(_autopilot)
	cpu_ai.set_process((not _is_vs_human) and (not _is_online))
	p1_ai.reset_plan()
	cpu_ai.reset_plan()
	player_board.start_versus_round(lvl, match_seed, p1_score)
	cpu_board.start_versus_round(lvl, match_seed, cpu_score)


func _draw_antibody_pip(ctrl: Control, slot_idx: int, is_p1: bool) -> void:
	var won: bool = (p1_wins if is_p1 else cpu_wins) > slot_idx
	var c: Vector2 = ctrl.size * 0.5
	var r: float = 8.5
	if won:
		GameConstants.draw_antibody_orb(ctrl, c, r, 1.0, _anim_time)
	else:
		var e_col := Color(0.32, 0.38, 0.52, 1.0)
		ctrl.draw_arc(c, r * 0.92, 0.0, TAU, 24, e_col, 1.6, true)
		var ey_col := Color(0.28, 0.33, 0.46, 1.0)
		ctrl.draw_line(c + Vector2(0.0, 3.6), c, ey_col, 1.4, true)
		ctrl.draw_line(c, c + Vector2(-3.0, -3.0), ey_col, 1.4, true)
		ctrl.draw_line(c, c + Vector2(3.0, -3.0), ey_col, 1.4, true)


func _refresh_pips() -> void:
	for pip in p1_pips:
		pip.queue_redraw()
	for pip in cpu_pips:
		pip.queue_redraw()


func _update_garbage_lbl(lbl: Label, g: int) -> void:
	lbl.text = (Loc.t("ui.mp.incoming") % g) if g > 0 else ""


func _on_p1_stats(s: int, _l: int, v: int, f: float, _c: int) -> void:
	p1_score_lbl.text = "%d" % s
	p1_virus_lbl.text = "%d" % v
	p1_target_fever = clampf(f, 0.0, 100.0)


func _on_cpu_stats(s: int, _l: int, v: int, f: float, _c: int) -> void:
	cpu_score_lbl.text = "%d" % s
	cpu_virus_lbl.text = "%d" % v
	cpu_target_fever = clampf(f, 0.0, 100.0)


func _on_p1_state(new_state: GameConstants.State) -> void:
	if not round_active:
		return
	if new_state == GameConstants.State.THROWING:
		_p1_drops += 1
	elif new_state == GameConstants.State.STAGE_CLEAR:
		var reason: String = (Loc.t("ui.mp.cleared_first") % _local_display_name()) if _is_online else ((Loc.t("ui.mp.cleared_first") % Loc.t("ui.mp.p1")) if _is_vs_human else Loc.t("ui.mp.you_cleared"))
		if _is_online:
			SteamMP.send_round_over(true, "%s cleared the bottle first!" % _local_display_name())
		_finish_round(true, reason)
	elif new_state == GameConstants.State.GAME_OVER:
		var reason: String = (Loc.t("ui.mp.overflowed") % _local_display_name()) if _is_online else ((Loc.t("ui.mp.overflowed") % Loc.t("ui.mp.p1")) if _is_vs_human else Loc.t("ui.mp.you_overflow"))
		if _is_online:
			SteamMP.send_round_over(false, "%s bottle overflowed!" % _local_display_name())
		_finish_round(false, reason)


func _on_cpu_state(new_state: GameConstants.State) -> void:
	if _is_online or not round_active:
		return
	if new_state == GameConstants.State.THROWING:
		_cpu_drops += 1
	elif new_state == GameConstants.State.STAGE_CLEAR:
		_finish_round(false, (Loc.t("ui.mp.cleared_first") % Loc.t("ui.mp.p2")) if _is_vs_human else Loc.t("ui.mp.cpu_cleared"))
	elif new_state == GameConstants.State.GAME_OVER:
		_finish_round(true, (Loc.t("ui.mp.overflowed") % Loc.t("ui.mp.p2")) if _is_vs_human else Loc.t("ui.mp.cpu_overflow"))


func _finish_round(player_won: bool, reason: String) -> void:
	round_active = false
	_record_round_telemetry(player_won, reason)
	current_state = GameConstants.State.STAGE_CLEAR if player_won else GameConstants.State.GAME_OVER
	player_board.set_process(false)
	cpu_board.set_process(false)
	if player_won:
		p1_wins += 1
		MenuSfx.play_stage_clear()
	else:
		cpu_wins += 1
		MenuSfx.play_game_over()
	_refresh_pips()

	match_over = (p1_wins >= WINS_NEEDED or cpu_wins >= WINS_NEEDED)
	pause_vbox.visible = true
	debug_vbox.visible = false
	debug_btn.visible = false
	overlay.visible = true
	primary_btn.visible = true
	primary_btn.disabled = false
	var p1_accent := Color(0.28, 0.92, 0.88)
	var cpu_accent := Color(1.0, 0.45, 0.58)
	var gold_col := Color(1.0, 0.84, 0.28)
	var p1_label: String = _local_display_name()
	var p2_label: String = _peer_display_name()
	var win_col: Color = p1_accent if player_won else cpu_accent
	if match_over and _is_online:
		win_col = gold_col if p1_wins > cpu_wins else cpu_accent
	overlay_left_arrow.visible = player_won and not (match_over and _is_online)
	overlay_right_arrow.visible = (not player_won) and not (match_over and _is_online)
	overlay_title.add_theme_color_override("font_color", win_col)
	overlay_title.add_theme_font_size_override("font_size", 32 if match_over else 28)
	if overlay_card_sb != null:
		overlay_card_sb.border_color = Color(win_col.r, win_col.g, win_col.b, 0.92 if match_over else 0.85)
		overlay_card_sb.set_border_width_all(3 if match_over else 2)
	if overlay_winner_wrap != null:
		if _is_online:
			var winner_is_local: bool = (p1_wins > cpu_wins) if match_over else player_won
			var win_id: int = SteamMP.get_local_id() if winner_is_local else SteamMP.peer_id
			var w_tex: ImageTexture = SteamMP.request_avatar(win_id)
			overlay_winner_rect.texture = w_tex
			var av_sz: int = 92 if match_over else 68
			overlay_winner_frame.custom_minimum_size = Vector2(av_sz, av_sz)
			overlay_winner_rect.custom_minimum_size = Vector2(av_sz - 6, av_sz - 6)
			var w_sb: StyleBoxFlat = overlay_winner_frame.get_theme_stylebox("panel") as StyleBoxFlat
			if w_sb != null:
				w_sb.border_color = win_col
				w_sb.set_corner_radius_all(av_sz)
			overlay_winner_wrap.visible = (w_tex != null)
		else:
			overlay_winner_wrap.visible = false
	if overlay_runnerup_row != null:
		overlay_runnerup_row.visible = false
	if match_over:
		if _is_online:
			if not _autopilot:
				SteamManager.unlock_achievement(SteamManager.ACH_VS_FRIEND_ONLINE)
		elif _is_vs_human:
			SteamManager.unlock_achievement(SteamManager.ACH_VS_LOCAL)
		elif p1_wins > cpu_wins and not _autopilot:
			match GameConstants.cpu_difficulty:
				GameConstants.CpuDifficulty.CHILL:
					SteamManager.unlock_achievement(SteamManager.ACH_VS_CPU_CHILL)
				GameConstants.CpuDifficulty.NORMAL:
					SteamManager.unlock_achievement(SteamManager.ACH_VS_CPU_NORMAL)
				GameConstants.CpuDifficulty.AGGRESSIVE:
					SteamManager.unlock_achievement(SteamManager.ACH_VS_CPU_HYPER)
		var local_won_match: bool = (p1_wins > cpu_wins)
		if _victory_sparkle != null:
			_victory_sparkle.set_active(local_won_match)
		if _loser_microscopy != null:
			_loser_microscopy.set_active(not local_won_match, not local_won_match)
		if local_won_match:
			MusicManager.play_stage_clear_interstitial()
			cpu_board.state = GameConstants.State.GAME_OVER
			cpu_board.overflow_fill_timer = 0.0
			cpu_board.overflow_filled = false
			cpu_board.set_process(true)
			cpu_board.set_process_unhandled_input(false)
		else:
			MusicManager.play_game_over_interstitial()
			player_board.state = GameConstants.State.GAME_OVER
			player_board.overflow_fill_timer = 0.0
			player_board.overflow_filled = false
			player_board.set_process(true)
			player_board.set_process_unhandled_input(false)
		if _is_online:
			var winner_name: String = p1_label if local_won_match else p2_label
			var loser_name: String = p2_label if local_won_match else p1_label
			var loser_id: int = SteamMP.peer_id if local_won_match else SteamMP.get_local_id()
			overlay_title.text = Loc.t("ui.online.wins") % winner_name
			overlay_sub.text = reason
			if overlay_runnerup_row != null:
				var l_tex: ImageTexture = SteamMP.request_avatar(loser_id)
				overlay_runnerup_rect.texture = l_tex
				overlay_runnerup_frame.visible = (l_tex != null)
				overlay_runnerup_lbl.text = "vs %s" % loser_name
				overlay_runnerup_row.visible = true
		elif _is_vs_human:
			overlay_title.text = Loc.t("ui.mp.p1_wins") if p1_wins > cpu_wins else Loc.t("ui.mp.p2_wins")
			overlay_sub.text = reason
		else:
			overlay_title.text = Loc.t("ui.mp.match_victory") if p1_wins > cpu_wins else Loc.t("ui.mp.cpu_wins_match")
			overlay_sub.text = reason
		primary_btn.text = Loc.t("ui.online.rematch")
		secondary_btn.visible = false
		if overlay_card != null:
			overlay_card.pivot_offset = overlay_card.size * 0.5
			overlay_card.scale = Vector2(0.88, 0.88)
			var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(overlay_card, "scale", Vector2.ONE, 0.28)
	else:
		if _is_online:
			var r_winner: String = p1_label if player_won else p2_label
			overlay_title.text = Loc.t("ui.mp.round_winner") % [round_idx + 1, r_winner]
		elif _is_vs_human:
			overlay_title.text = Loc.t("ui.mp.round_winner") % [round_idx + 1, Loc.t("ui.mp.p1") if player_won else Loc.t("ui.mp.p2")]
		else:
			overlay_title.text = (Loc.t("ui.mp.round_won") if player_won else Loc.t("ui.mp.round_lost")) % (round_idx + 1)
		overlay_sub.text = reason
		primary_btn.text = Loc.t("ui.online.next_round") % _round_levels()[mini(round_idx + 1, _round_levels().size() - 1)]
		secondary_btn.text = Loc.t("ui.pause.restart_match")
		secondary_btn.visible = true
	primary_btn.grab_focus()


func _record_round_telemetry(player_won: bool, reason: String) -> void:
	var lvl: int = ROUND_LEVELS[clampi(round_idx, 0, ROUND_LEVELS.size() - 1)]
	var p1_spd: float = snappedf(_round_elapsed / maxf(1.0, float(_p1_drops)), 0.01)
	var cpu_spd: float = snappedf(_round_elapsed / maxf(1.0, float(_cpu_drops)), 0.01)
	var rec := {
		"ts": Time.get_datetime_string_from_system(false, true),
		"mode": GameConstants.get_mode_name(GameConstants.run_mode),
		"round": round_idx + 1,
		"level": lvl,
		"cpu_diff": GameConstants.get_cpu_difficulty_name(GameConstants.cpu_difficulty),
		"winner": "YOU" if player_won else "CPU",
		"reason": reason,
		"duration_sec": snappedf(_round_elapsed, 0.1),
		"autopilot": _autopilot,
		"sim_speed": _sim_speed,
		"p1": {
			"drops": _p1_drops,
			"sec_per_drop": p1_spd,
			"viruses_left": player_board.viruses_left,
			"atk_sent": _p1_atk_sent,
			"score": player_board.score,
		},
		"cpu": {
			"drops": _cpu_drops,
			"sec_per_drop": cpu_spd,
			"viruses_left": cpu_board.viruses_left,
			"atk_sent": _cpu_atk_sent,
			"score": cpu_board.score,
		},
	}
	var line: String = JSON.stringify(rec)
	print("VS_TELEMETRY ", line)
	var path: String = "user://vs_telemetry.jsonl"
	var f: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE) if FileAccess.file_exists(path) else FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.seek_end()
		f.store_line(line)
		f.close()


func _make_dir_arrow(dir: int, col: Color) -> Control:
	var arrow := Control.new()
	arrow.custom_minimum_size = Vector2(26, 26)
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow.draw.connect(func() -> void:
		var cy: float = arrow.size.y * 0.5
		var tip_x: float = 4.0 if dir < 0 else arrow.size.x - 4.0
		var tail_x: float = arrow.size.x - 3.0 if dir < 0 else 3.0
		var neck_x: float = tip_x - float(dir) * 10.0
		arrow.draw_line(Vector2(tail_x, cy), Vector2(neck_x, cy), col, 3.5, true)
		arrow.draw_colored_polygon(PackedVector2Array([
			Vector2(tip_x, cy),
			Vector2(neck_x, cy - 7.5),
			Vector2(neck_x, cy + 7.5),
		]), col)
	)
	return arrow


func _unhandled_input(event: InputEvent) -> void:
	var is_pad_start: bool = (event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed and (event as InputEventJoypadButton).button_index == JOY_BUTTON_START)
	if (event.is_action_pressed("pause") or is_pad_start) and round_active:
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	if _is_online and _countdown_active:
		return
	var want_paused: bool = not paused
	_apply_pause_state(want_paused, false)
	if _is_online and SteamMP.has_peer():
		SteamMP.send_msg({"t": "pause", "paused": want_paused}, true)


func _apply_pause_state(want_paused: bool, by_opponent: bool = false) -> void:
	paused = want_paused
	current_state = GameConstants.State.PAUSED if paused else GameConstants.State.FALLING
	var sim_active: bool = (not paused) and (not (_is_online and _countdown_active))
	player_board.set_process(sim_active)
	player_board.set_process_unhandled_input((not _autopilot) and sim_active)
	p1_ai.set_process(_autopilot and sim_active)
	if _is_online:
		# Remote opponent's bottle keeps anim_time & FX running in remote_view_only mode.
		cpu_board.remote_view_only = true
		cpu_board.set_process(not paused)
		cpu_board.set_process_unhandled_input(false)
		cpu_ai.set_process(false)
	else:
		cpu_board.set_process(not paused)
		cpu_board.set_process_unhandled_input(_is_vs_human and (not paused))
		cpu_ai.set_process((not _is_vs_human) and (not paused))
	overlay.visible = paused
	if paused:
		primary_btn.visible = true
		primary_btn.disabled = false
		pause_vbox.visible = true
		debug_vbox.visible = false
		debug_btn.visible = GameConstants.is_debug_menu_enabled()
		overlay_left_arrow.visible = false
		overlay_right_arrow.visible = false
		overlay_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
		if overlay_card_sb != null:
			overlay_card_sb.border_color = Color(0.28, 0.88, 0.84, 0.75)
		if _is_online:
			overlay_title.text = (Loc.t("ui.pause.other") % _peer_display_name()) if by_opponent else Loc.t("ui.pause.you")
			overlay_sub.text = Loc.t("ui.online.round_n") % (round_idx + 1)
		else:
			overlay_title.text = Loc.t("ui.pause.title")
			overlay_sub.text = Loc.t("ui.online.round_n") % (round_idx + 1)
		primary_btn.text = Loc.t("ui.pause.resume")
		secondary_btn.text = Loc.t("ui.pause.restart_match")
		secondary_btn.visible = true
		if _mini_player != null:
			var mp_target: NodePath = _mini_player.get_focus_target().get_path()
			for pbtn in [primary_btn, secondary_btn, debug_btn, menu_btn]:
				pbtn.focus_neighbor_right = mp_target
			_mini_player.set_return_focus(primary_btn)
		primary_btn.grab_focus()


func _on_toggle_autopilot() -> void:
	_autopilot = not _autopilot
	GameConstants.debug_autopilot = _autopilot
	GameConstants.save_settings()
	player_board.accept_local_input = not _autopilot
	player_board.set_process_unhandled_input((not _autopilot) and (not paused))
	if _autopilot:
		p1_ai.reset_plan()
	else:
		player_board.cpu_set_soft_drop(false)
	p1_ai.set_process(_autopilot and (not paused))
	debug_autopilot_btn.text = "Autopilot: %s" % ("ON" if _autopilot else "OFF")


func _open_debug_menu() -> void:
	pause_vbox.visible = false
	debug_vbox.visible = true
	overlay_title.text = "DEBUG"
	overlay_sub.text = "Vs CPU QA tools"
	if debug_vbox.get_child_count() > 0:
		var first_row: Node = debug_vbox.get_child(0)
		if first_row is HBoxContainer and first_row.get_child_count() > 0:
			(first_row.get_child(0) as Control).grab_focus()
		elif first_row is Control:
			(first_row as Control).grab_focus()


func _close_debug_menu() -> void:
	debug_vbox.visible = false
	pause_vbox.visible = true
	overlay_title.text = Loc.t("ui.pause.title")
	overlay_sub.text = Loc.t("ui.online.round_n") % (round_idx + 1)
	debug_btn.grab_focus()


func _on_primary_pressed() -> void:
	if _is_online and _online_waiting:
		if _overlay_invite_opened:
			return
		if SteamMP.invite_friend():
			_overlay_invite_opened = true
			_show_online_wait(Loc.t("ui.online.lobby"), Loc.t("ui.online.waiting"))
	elif paused:
		_toggle_pause()
	elif match_over:
		if _is_online:
			_request_online_rematch("restart", 0)
		else:
			p1_wins = 0
			cpu_wins = 0
			_start_round(0)
	else:
		if _is_online:
			_request_online_rematch("next", round_idx + 1)
		else:
			_start_round(round_idx + 1)


func _on_secondary_pressed() -> void:
	if _is_online and _online_waiting:
		if _overlay_invite_opened:
			_overlay_invite_opened = false
			SteamMP.host_lobby(GameConstants.run_mode, ROUND_LEVELS[0])
			_refresh_online_profiles()
			_show_online_wait("ONLINE LOBBY", "Invite canceled. Creating a fresh lobby...")
			return
		_on_menu_pressed()
		return
	if _is_online:
		_request_online_rematch("restart", 0)
	else:
		p1_wins = 0
		cpu_wins = 0
		_start_round(0)


func _request_online_rematch(action: String, target_round: int) -> void:
	if not SteamMP.has_peer():
		return
	if SteamMP.is_host:
		if action == "restart":
			p1_wins = 0
			cpu_wins = 0
		var new_seed: int = int(Time.get_ticks_usec()) ^ (target_round * 7919)
		var bg_idx: int = posmod(new_seed, 20)
		var track_idx: int = posmod(new_seed >> 4, maxi(1, MusicManager.TRACKS.size()))
		SteamMP.send_rematch(action, new_seed, target_round, bg_idx, track_idx)
		_start_round_with_seed(target_round, new_seed, bg_idx, track_idx)
	else:
		primary_btn.disabled = true
		secondary_btn.visible = false
		overlay_sub.text = Loc.t("ui.mp.starting_rematch") if action == "restart" else Loc.t("ui.mp.starting_next")
		SteamMP.send_msg({"t": "rematch_req", "action": action, "round": target_round}, true)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if _is_online:
		SteamMP.leave_lobby()
		GameConstants.run_mode = _pre_online_mode


func _on_cycle_speed() -> void:
	if is_equal_approx(_sim_speed, 1.0):
		_sim_speed = 3.0
	elif is_equal_approx(_sim_speed, 3.0):
		_sim_speed = 10.0
	else:
		_sim_speed = 1.0
	GameConstants.debug_sim_speed = _sim_speed
	GameConstants.save_settings()
	Engine.time_scale = _sim_speed
	debug_speed_btn.text = "Speed: %dx" % int(_sim_speed)


func _on_cycle_autopilot_diff() -> void:
	var next_diff: int = (int(p1_ai.difficulty) + 1) % 3
	p1_ai.difficulty = next_diff
	GameConstants.cpu_difficulty = next_diff
	GameConstants.save_settings()
	if debug_autopilot_diff_btn != null:
		debug_autopilot_diff_btn.text = "AP Skill: %s" % GameConstants.get_cpu_difficulty_name(next_diff)


func _on_menu_pressed() -> void:
	Engine.time_scale = 1.0
	if _is_online:
		SteamMP.leave_lobby()
	GameConstants.is_vs_cpu = false
	GameConstants.vs_online = false
	get_tree().change_scene_to_file("res://scenes/splash.tscn")


# ---------------------------------------------------------------------------
# Steamworks Online P2P helpers (PC + Steam Deck / Steam Friends)
# ---------------------------------------------------------------------------
func _setup_online() -> void:
	_online_waiting = true
	player_board.set_process(false)
	player_board.set_process_unhandled_input(false)
	cpu_board.set_process(false)
	cpu_board.set_process_unhandled_input(false)
	p1_ai.set_process(false)
	cpu_ai.set_process(false)

	SteamMP.lobby_ready.connect(_on_online_lobby_ready)
	SteamMP.peer_joined.connect(_on_online_peer_joined)
	SteamMP.peer_left.connect(_on_online_peer_left)
	SteamMP.invite_declined.connect(_on_online_invite_declined)
	SteamMP.packet_received.connect(_on_online_packet)
	SteamMP.connection_failed.connect(_on_online_error)
	SteamMP.avatar_loaded.connect(_on_online_avatar_loaded)
	_refresh_online_profiles()

	if SteamMP.pending_join_lobby_id != 0:
		var target_id: int = SteamMP.pending_join_lobby_id
		SteamMP.pending_join_lobby_id = 0
		_show_online_wait(Loc.t("ui.online.joining"), Loc.t("ui.online.connecting"), true)
		SteamMP.join_lobby(target_id)
	else:
		_show_online_wait(Loc.t("ui.online.lobby"), Loc.t("ui.online.creating"), false)
		SteamMP.host_lobby(GameConstants.run_mode, ROUND_LEVELS[0])


func _show_online_wait(title: String, sub: String, hide_invite_btns: bool = false) -> void:
	_online_waiting = true
	if _victory_sparkle != null:
		_victory_sparkle.set_active(false)
	if _loser_microscopy != null:
		_loser_microscopy.set_active(false, false)
	if overlay_winner_wrap != null:
		overlay_winner_wrap.visible = false
	if overlay_runnerup_row != null:
		overlay_runnerup_row.visible = false
	pause_vbox.visible = true
	debug_vbox.visible = false
	debug_btn.visible = false
	overlay_left_arrow.visible = false
	overlay_right_arrow.visible = false
	overlay.visible = true
	overlay_title.text = title
	overlay_sub.text = sub
	if hide_invite_btns:
		primary_btn.visible = false
		secondary_btn.visible = false
		menu_btn.grab_focus()
	elif _overlay_invite_opened:
		primary_btn.visible = true
		primary_btn.disabled = true
		primary_btn.text = Loc.t("ui.online.invite_sent")
		secondary_btn.text = Loc.t("ui.online.cancel_invite")
		secondary_btn.visible = true
		secondary_btn.grab_focus()
	else:
		primary_btn.visible = true
		primary_btn.disabled = false
		primary_btn.text = Loc.t("ui.online.invite_friend")
		secondary_btn.visible = false
		primary_btn.grab_focus()


func _round_levels() -> Array[int]:
	return DEMO_ROUND_LEVELS if GameConstants.is_demo() else ROUND_LEVELS


func _on_online_lobby_ready(_id: int) -> void:
	if SteamMP.has_peer():
		return
	_refresh_online_profiles()
	overlay_sub.text = Loc.t("ui.online.ready")


func _local_display_name() -> String:
	return SteamMP.get_local_name() if _is_online else Loc.t("ui.mp.you")


func _peer_display_name() -> String:
	if _is_online:
		if SteamMP.peer_name != "":
			return SteamMP.peer_name
		if SteamMP.invited_peer_name != "":
			return SteamMP.invited_peer_name
		return Loc.t("ui.mp.waiting")
	return Loc.t("ui.mp.p2") if _is_vs_human else "CPU"


func _make_circle_avatar(sz: int, border_col: Color) -> Dictionary:
	if _circle_shader == null:
		_circle_shader = Shader.new()
		_circle_shader.code = """shader_type canvas_item;
void fragment() {
	vec2 d = UV - vec2(0.5);
	float r = length(d);
	float alpha = 1.0 - smoothstep(0.47, 0.50, r);
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(c.rgb, c.a * alpha);
}
"""
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(sz, sz)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.11, 0.28, 0.95)
	sb.border_color = Color(border_col.r, border_col.g, border_col.b, 0.92)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(sz)
	frame.add_theme_stylebox_override("panel", sb)

	var rect := TextureRect.new()
	rect.custom_minimum_size = Vector2(sz - 6, sz - 6)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var mat := ShaderMaterial.new()
	mat.shader = _circle_shader
	rect.material = mat
	frame.add_child(rect)
	return {"frame": frame, "rect": rect}


func _refresh_online_profiles() -> void:
	if not _is_online:
		return
	if p1_title_lbl != null:
		p1_title_lbl.text = _local_display_name()
	if cpu_title_lbl != null:
		cpu_title_lbl.text = _peer_display_name()
	if p1_avatar_rect != null:
		p1_avatar_rect.texture = SteamMP.request_avatar(SteamMP.get_local_id())
	if cpu_avatar_rect != null:
		if SteamMP.peer_id != 0:
			cpu_avatar_rect.texture = SteamMP.request_avatar(SteamMP.peer_id)
			if cpu_avatar_frame != null:
				cpu_avatar_frame.modulate = Color.WHITE
		elif SteamMP.invited_peer_id != 0:
			cpu_avatar_rect.texture = SteamMP.request_avatar(SteamMP.invited_peer_id)
			if cpu_avatar_frame != null:
				cpu_avatar_frame.modulate = Color(0.55, 0.55, 0.62, 0.65)
		else:
			cpu_avatar_rect.texture = null
			if cpu_avatar_frame != null:
				cpu_avatar_frame.modulate = Color(0.65, 0.65, 0.72, 0.45)


func _on_online_avatar_loaded(steam_id: int, tex: ImageTexture) -> void:
	if steam_id == SteamMP.get_local_id() and p1_avatar_rect != null:
		p1_avatar_rect.texture = tex
	if (steam_id == SteamMP.peer_id or (SteamMP.peer_id == 0 and steam_id == SteamMP.invited_peer_id)) and cpu_avatar_rect != null:
		cpu_avatar_rect.texture = tex


func _on_online_peer_joined(_id: int, p_name: String) -> void:
	_overlay_invite_opened = false
	primary_btn.visible = false
	secondary_btn.visible = false
	MenuSfx.play_match_found()
	_refresh_online_profiles()
	overlay_title.text = Loc.t("ui.online.match_found")
	overlay_sub.text = Loc.t("ui.online.syncing") % p_name
	if SteamMP.is_host:
		_pending_online_start = true
		_waiting_for_start = false
	else:
		_waiting_for_start = true
		_ready_ping_timer = 0.0
		SteamMP.send_msg({"t": "ready"}, true)


func _on_online_invite_declined(decliner_name: String) -> void:
	_overlay_invite_opened = false
	_refresh_online_profiles()
	_show_online_wait(Loc.t("ui.online.invite_declined_title"), Loc.t("ui.online.invite_declined_sub") % decliner_name)


func _on_online_peer_left(_id: int) -> void:
	_pending_online_start = false
	_waiting_for_start = false
	_countdown_active = false
	if _countdown_banner != null:
		_countdown_banner.visible = false
	round_active = false
	player_board.set_process(false)
	_show_online_wait("OPPONENT LEFT", "Your opponent disconnected. Invite another friend or return to menu.")


func _on_online_error(reason: String) -> void:
	_show_online_wait(Loc.t("ui.mp.online_error"), reason)


func _start_round_with_seed(idx: int, match_seed: int, bg_idx: int = -1, track_idx: int = -1) -> void:
	_online_waiting = false
	round_idx = idx
	round_active = true
	match_over = false
	paused = false
	_round_elapsed = 0.0
	_p1_drops = 0
	_cpu_drops = 0
	_p1_atk_sent = 0
	_cpu_atk_sent = 0
	current_state = GameConstants.State.FALLING
	overlay.visible = false
	if _victory_sparkle != null:
		_victory_sparkle.set_active(false)
	if _loser_microscopy != null:
		_loser_microscopy.set_active(false, false)
	var lvl: int = _round_levels()[clampi(idx, 0, _round_levels().size() - 1)]
	round_lbl.text = Loc.t("ui.mp.round_upper") % (idx + 1)
	round_sub_lbl.text = Loc.t("ui.mp.online_bo5_sub") % [lvl, GameConstants.get_mode_name(GameConstants.run_mode)]
	if bg_idx >= 0:
		pattern_bg.set_pattern_index(bg_idx)
	else:
		pattern_bg.set_level(lvl)
	if track_idx >= 0:
		MusicManager.play_track(track_idx)
	_refresh_pips()

	var p1_score: int = player_board.score if idx > 0 else 0
	var opp_score: int = cpu_board.score if idx > 0 else 0
	player_board.start_versus_round(lvl, match_seed, p1_score)
	cpu_board.start_versus_round(lvl, match_seed, opp_score)
	# Keep local physics & input frozen until the 3-2-1-GO countdown finishes so both players start on the same beat.
	cpu_board.remote_view_only = true
	cpu_board.set_process(true)
	cpu_board.set_process_unhandled_input(false)
	cpu_ai.set_process(false)
	player_board.set_process(false)
	player_board.set_process_unhandled_input(false)
	p1_ai.set_process(false)
	_countdown_active = true
	_countdown_step_dur = 1.0 if idx == 0 else 0.7
	_countdown_timer = _countdown_step_dur * 3.0
	_countdown_last_step = -1
	if _countdown_lbl != null:
		_countdown_lbl.text = "3"
		_countdown_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
	if _countdown_banner != null:
		_countdown_banner.visible = true


func _send_online_snapshot() -> void:
	var rows: Array = []
	for r in range(GameConstants.ROWS):
		var row_arr: Array = []
		for c in range(GameConstants.COLS):
			var cell: Dictionary = player_board.grid[r][c]
			var k: int = int(cell["kind"])
			if k == GameConstants.CellKind.EMPTY:
				row_arr.append(0)
			else:
				row_arr.append([k, int(cell["color"]), int(cell.get("pair_id", 0))])
		rows.append(row_arr)
	var snap := {
		"t": "state",
		"score": player_board.score,
		"viruses": player_board.viruses_left,
		"fever": snappedf(player_board.fever, 0.1),
		"cap": [player_board.cap_col, player_board.cap_row, player_board.cap_rot, player_board.cap_color_a, player_board.cap_color_b, player_board.cap_color_c, player_board.cap_is_antibody],
		"next": [player_board.next_color_a, player_board.next_color_b, player_board.next_color_c, player_board.next_is_antibody],
		"grid": rows,
	}
	SteamMP.send_msg(snap, false)


func _on_online_packet(msg: Dictionary) -> void:
	var t: String = String(msg.get("t", ""))
	match t:
		"ready":
			if SteamMP.is_host and _pending_online_start:
				_pending_online_start = false
				var seed_val: int = int(Time.get_ticks_usec())
				var bg_idx: int = posmod(seed_val, 20)
				var track_idx: int = posmod(seed_val >> 4, maxi(1, MusicManager.TRACKS.size()))
				SteamMP.send_start(seed_val, ROUND_LEVELS[0], GameConstants.run_mode, 0, bg_idx, track_idx)
				_start_round_with_seed(0, seed_val, bg_idx, track_idx)
		"start":
			_waiting_for_start = false
			GameConstants.run_mode = int(msg.get("mode", GameConstants.run_mode))
			_start_round_with_seed(int(msg.get("round", 0)), int(msg.get("seed", 1)), int(msg.get("bg", -1)), int(msg.get("track", -1)))
		"state":
			var s: int = int(msg.get("score", 0))
			var v: int = int(msg.get("viruses", 0))
			var f: float = float(msg.get("fever", 0.0))
			cpu_board.score = s
			cpu_board.viruses_left = v
			cpu_board.fever = f
			_on_cpu_stats(s, cpu_board.level, v, f, 0)
			var cap: Array = msg.get("cap", [])
			if cap.size() >= 7:
				cpu_board.state = GameConstants.State.FALLING
				cpu_board.cap_col = int(cap[0])
				cpu_board.cap_row = int(cap[1])
				cpu_board.cap_rot = int(cap[2])
				cpu_board.visual_rot_angle = float(cpu_board.cap_rot) * PI * 0.5
				cpu_board.cap_color_a = int(cap[3])
				cpu_board.cap_color_b = int(cap[4])
				cpu_board.cap_color_c = int(cap[5])
				cpu_board.cap_is_antibody = bool(cap[6])
			var nxt: Array = msg.get("next", [])
			if nxt.size() >= 4:
				cpu_next.set_capsule(int(nxt[0]), int(nxt[1]), int(nxt[2]))
				cpu_next.set_antibody(bool(nxt[3]))
			var rows: Array = msg.get("grid", [])
			if rows.size() == GameConstants.ROWS:
				for r in range(GameConstants.ROWS):
					var row_arr: Array = rows[r]
					for c in range(GameConstants.COLS):
						var enc: Variant = row_arr[c]
						if enc is Array and enc.size() >= 3:
							cpu_board.grid[r][c] = {"kind": int(enc[0]), "color": int(enc[1]), "pair_id": int(enc[2])}
						else:
							cpu_board.grid[r][c] = {"kind": GameConstants.CellKind.EMPTY, "color": -1, "pair_id": 0}
			cpu_board.queue_redraw()
		"hd":
			var old_col: int = cpu_board.cap_col
			var old_rot: int = cpu_board.cap_rot
			var old_a: int = cpu_board.cap_color_a
			var old_b: int = cpu_board.cap_color_b
			var old_c: int = cpu_board.cap_color_c
			cpu_board.cap_col = int(msg.get("c", old_col))
			cpu_board.cap_rot = int(msg.get("r", old_rot))
			cpu_board.cap_color_a = int(msg.get("ca", old_a))
			cpu_board.cap_color_b = int(msg.get("cb", old_b))
			cpu_board.cap_color_c = int(msg.get("cc", old_c))
			cpu_board._spawn_drop_action_lines(int(msg.get("r0", 0)), int(msg.get("r1", 0)))
			cpu_board.shake_strength = maxf(cpu_board.shake_strength, 3.0)
			cpu_board.cap_col = old_col
			cpu_board.cap_rot = old_rot
			cpu_board.cap_color_a = old_a
			cpu_board.cap_color_b = old_b
			cpu_board.cap_color_c = old_c
		"clr":
			var items: Array = msg.get("cells", [])
			var ch: int = int(msg.get("chain", 1))
			var v_hit: int = int(msg.get("v", 0))
			for idx in range(items.size()):
				var it: Array = items[idx]
				if it.size() < 4:
					continue
				var wp: Vector2 = cpu_board._cell_center(int(it[0]), int(it[1]))
				var col_i: int = int(it[2])
				var is_v: bool = (int(it[3]) != 0)
				if idx == 0:
					cpu_board._spawn_pop_particles(wp, col_i, is_v)
					MenuSfx.play_bubble_pop(idx, is_v)
				else:
					cpu_board.delayed_pops.append({
						"delay": float(idx) * 0.048,
						"pos": wp,
						"color": col_i,
						"is_virus": is_v,
						"step": idx,
					})
			if v_hit > 0:
				MenuSfx.play_virus_pop()
			if not items.is_empty():
				cpu_board.shake_strength = maxf(cpu_board.shake_strength, 3.5 + float(ch) * 1.4)
		"garbage":
			player_board.receive_garbage(int(msg.get("amount", 0)))
		"pause":
			if round_active and not _countdown_active:
				_apply_pause_state(bool(msg.get("paused", false)), true)
		"round_over":
			if round_active:
				var opp_won: bool = bool(msg.get("won", false))
				_finish_round(not opp_won, String(msg.get("reason", "Opponent finished first!")))
		"rematch_req":
			if SteamMP.is_host and (not round_active or paused):
				var req_action: String = String(msg.get("action", "next"))
				var req_round: int = int(msg.get("round", 0))
				_request_online_rematch(req_action, req_round)
		"rematch":
			var action: String = String(msg.get("action", "next"))
			if action == "restart":
				p1_wins = 0
				cpu_wins = 0
			primary_btn.disabled = false
			_start_round_with_seed(int(msg.get("round", 0)), int(msg.get("seed", 1)), int(msg.get("bg", -1)), int(msg.get("track", -1)))
		"leave":
			_on_online_peer_left(SteamMP.peer_id)
