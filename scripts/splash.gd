extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const VS_CPU_SCENE_PATH: String = "res://scenes/vs_cpu.tscn"
const STEAM_STORE_URL: String = "https://store.steampowered.com/app/5949680/"
const FADE_IN_TIME: float = 0.35
const HERO_ENTRY_DELAY: float = 0.95
const HERO_ENTRY_TIME: float = 1.0
const TRAIL_COUNT: int = 4

const TRI_LEFT_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="14" height="14"><polygon points="11,2 4,8 11,14" fill="#9EF0EB"/></svg>'
const TRI_RIGHT_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="14" height="14"><polygon points="5,2 12,8 5,14" fill="#9EF0EB"/></svg>'
const LOCK_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="15" height="15" fill="none" stroke="#9AA8C7" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="7" width="10" height="7" rx="2"/><path d="M5 7V5a3 3 0 0 1 6 0v2"/></svg>'
const NEW_SPARKLE_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="14" height="14" fill="#5CE67E"><path d="M8 1L9.8 6.2L15 8L9.8 9.8L8 15L6.2 9.8L1 8L6.2 6.2Z"/></svg>'
const STEAM_ICON_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="20" height="20" fill="#FFFFFF"><path d="M11.979 0C5.678 0 .511 4.86.022 11.037l6.432 2.658c.545-.371 1.203-.59 1.912-.59.063 0 .125.004.188.006l2.861-4.142V8.91c0-2.495 2.028-4.524 4.524-4.524 2.494 0 4.524 2.031 4.524 4.527s-2.03 4.525-4.524 4.525h-.105l-4.076 2.911c0 .052.004.105.004.159 0 1.875-1.515 3.396-3.39 3.396-1.635 0-3.016-1.173-3.331-2.727L.436 15.27C1.862 20.307 6.486 24 11.979 24c6.627 0 11.999-5.373 11.999-12S18.605 0 11.979 0zM7.54 18.21l-1.473-.61c.262.543.714.999 1.314 1.25 1.297.539 2.793-.076 3.332-1.375.263-.63.264-1.319.005-1.949s-.75-1.121-1.377-1.383c-.624-.26-1.29-.249-1.878-.03l1.523.63c.956.4 1.409 1.5 1.009 2.455-.397.957-1.497 1.41-2.454 1.012H7.54zm11.415-9.303c0-1.662-1.353-3.015-3.015-3.015-1.665 0-3.015 1.353-3.015 3.015 0 1.665 1.35 3.015 3.015 3.015 1.663 0 3.015-1.35 3.015-3.015zm-5.273-.005c0-1.252 1.013-2.266 2.265-2.266 1.249 0 2.266 1.014 2.266 2.266 0 1.251-1.017 2.265-2.266 2.265-1.253 0-2.265-1.014-2.265-2.265z"/></svg>'

@onready var content: HBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/BrandCol/Emblem
@onready var hero_tex: TextureRect = $Center/Content/BrandCol/Emblem/HeroTex
@onready var logo_tex: TextureRect = $Center/Content/BrandCol/LogoHolder/LogoTex
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var new_game_btn: Button = $Center/Content/MenuButtons/NewGameButton
@onready var new_game_title_lbl: Label = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/NewGameTitle
@onready var mode_prev_btn: Button = $Center/Content/MenuButtons/NewGameButton/ModePrevBtn
@onready var mode_icon: TextureRect = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeIcon
@onready var mode_value_lbl: Label = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeValueLabel
@onready var mode_status_chip: PanelContainer = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeStatusChip
@onready var mode_status_row: HBoxContainer = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeStatusChip/ModeStatusRow
@onready var mode_lock_icon: TextureRect = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeStatusChip/ModeStatusRow/ModeLockIcon
@onready var mode_cleared_orb: Control = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeStatusChip/ModeStatusRow/ModeClearedOrb
@onready var mode_cleared_lbl: Label = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeValueRow/ModeStatusChip/ModeStatusRow/ModeClearedLabel
@onready var mode_next_btn: Button = $Center/Content/MenuButtons/NewGameButton/ModeNextBtn
@onready var mode_desc_lbl: Label = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/ModeDescLabel
@onready var continue_btn: Button = $Center/Content/MenuButtons/ContinueButton
@onready var continue_pad: MarginContainer = $Center/Content/MenuButtons/ContinueButton/ContinuePad
@onready var continue_title_lbl: Label = $Center/Content/MenuButtons/ContinueButton/ContinuePad/ContinueVBox/ContinueTitle
@onready var continue_mode_icon: TextureRect = $Center/Content/MenuButtons/ContinueButton/ContinuePad/ContinueVBox/ContinueMetaRow/ContinueModeIcon
@onready var continue_meta_lbl: Label = $Center/Content/MenuButtons/ContinueButton/ContinuePad/ContinueVBox/ContinueMetaRow/ContinueMetaLabel
@onready var continue_status_chip: PanelContainer = $Center/Content/MenuButtons/ContinueButton/ContinuePad/ContinueVBox/ContinueMetaRow/ContinueStatusChip
@onready var continue_status_lbl: Label = $Center/Content/MenuButtons/ContinueButton/ContinuePad/ContinueVBox/ContinueMetaRow/ContinueStatusChip/ContinueStatusLabel
@onready var exit_btn: Button = $Center/Content/MenuButtons/ExitButton

var elapsed: float = 0.0
var save_level: int = 1
var save_score: int = 0
var save_elapsed_sec: float = 0.0
var _entry_started: bool = false
var _trail_sprites: Array[TextureRect] = []
var _trail_mats: Array[ShaderMaterial] = []
var _confirm_overlay: ColorRect = null
var _confirm_body_lbl: Label = null
var _confirm_cancel_btn: Button = null
var _confirm_start_btn: Button = null
var _mode_icon_textures: Array[Texture2D] = []
var _lock_tex: Texture2D = null
var _sparkle_tex: Texture2D = null
var _new_game_card_styles: Array[Dictionary] = []
var _new_game_halo_style: StyleBoxFlat = null
var _is_mode_unplayed: bool = false
var _vs_cpu_btn: Button = null
var _vs_prev_btn: Button = null
var _vs_next_btn: Button = null


func _ready() -> void:
	if SteamManager.is_ready and not GameConstants.vs_human:
		GameConstants.vs_online = true
	if SteamMP.pending_join_lobby_id != 0:
		GameConstants.vs_online = true
		GameConstants.vs_human = false
		GameConstants.is_vs_cpu = true
		get_tree().change_scene_to_file.call_deferred(VS_CPU_SCENE_PATH)
		return
	content.modulate.a = 1.0
	fade_overlay.modulate.a = 1.0
	fade_overlay.visible = true

	new_game_btn.pressed.connect(_on_new_game_pressed)
	mode_prev_btn.pressed.connect(_on_cycle_mode.bind(-1))
	mode_next_btn.pressed.connect(_on_cycle_mode.bind(1))
	continue_btn.pressed.connect(_on_continue_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)
	Loc.ensure_init()
	exit_btn.text = Loc.t("ui.menu.exit")
	var ng_title: Label = $Center/Content/MenuButtons/NewGameButton/NewGamePad/NewGameVBox/NewGameTitle as Label
	if ng_title != null:
		ng_title.text = Loc.t("ui.menu.new_game")

	if GameConstants.has_save():
		var data: Dictionary = GameConstants.load_save()
		save_level = int(data["level"])
		save_score = int(data.get("run_score", 0))
		save_elapsed_sec = float(data.get("run_elapsed_sec", 0.0))
		if bool(data.get("active_run", false)):
			continue_btn.disabled = false
			continue_btn.text = ""
			continue_pad.visible = true
			continue_btn.grab_focus()
		else:
			continue_btn.disabled = true
			continue_btn.text = Loc.t("ui.menu.continue")
			continue_pad.visible = false
			new_game_btn.grab_focus()
	else:
		continue_btn.disabled = true
		continue_btn.text = Loc.t("ui.menu.continue")
		continue_pad.visible = false
		new_game_btn.grab_focus()
	_refresh_mode_ui()
	mode_cleared_orb.draw.connect(_draw_badge_antibody.bind(mode_cleared_orb, 0.6))
	_setup_hero_trail()
	hero_tex.visible = false
	_build_confirm_overlay()
	_setup_vs_cpu_menu()
	_setup_wishlist_button()
	MenuSfx.hook_buttons(self)
	_apply_menu_button_sizing()
	var ver_lbl := Label.new()
	var build_ver: String = preload("res://scripts/build_info.gd").VERSION
	ver_lbl.text = "%s Demo" % build_ver if GameConstants.is_demo() else build_ver
	ver_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ver_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver_lbl.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ver_lbl.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ver_lbl.offset_right = -12.0
	ver_lbl.offset_bottom = -8.0
	ver_lbl.add_theme_font_size_override("font_size", 11)
	ver_lbl.add_theme_color_override("font_color", Color(0.85, 0.82, 0.90, 0.24))
	add_child(ver_lbl)
	MusicManager.play_title_theme()


func _setup_wishlist_button() -> void:
	if not GameConstants.is_demo():
		return
	var menu_box: VBoxContainer = $Center/Content/MenuButtons as VBoxContainer
	if menu_box == null:
		return
	var is_mobile: bool = GameConstants.should_show_touch_controls()
	var btn_h: float = 52.0 if is_mobile else 44.0
	var btn := Button.new()
	btn.name = "WishlistButton"
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size.y = btn_h
	var content_row := HBoxContainer.new()
	content_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_row.alignment = BoxContainer.ALIGNMENT_CENTER
	content_row.add_theme_constant_override("separation", 8)
	content_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var icon_rect := TextureRect.new()
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_rect.texture = _make_svg_texture(STEAM_ICON_SVG)
	icon_rect.custom_minimum_size = Vector2(20, 20)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content_row.add_child(icon_rect)
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = Loc.t("ui.menu.wishlist")
	lbl.add_theme_font_size_override("font_size", 19 if is_mobile else 17)
	lbl.add_theme_color_override("font_color", Color(0.95, 1.0, 1.0, 1.0))
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	content_row.add_child(lbl)
	btn.add_child(content_row)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.44, 0.50, 0.96)
	normal.border_color = Color(0.32, 0.92, 0.92, 0.95)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(int(btn_h * 0.5))
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.11, 0.56, 0.62, 1.0)
	hover.border_color = Color(0.70, 1.0, 1.0, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.05, 0.34, 0.40, 1.0)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.pressed.connect(func() -> void: OS.shell_open(STEAM_STORE_URL))
	menu_box.add_child(btn)
	menu_box.move_child(btn, exit_btn.get_index())


func _setup_vs_cpu_menu() -> void:
	if GameConstants.should_show_touch_controls():
		return
	var menu_box: VBoxContainer = $Center/Content/MenuButtons as VBoxContainer
	if menu_box == null:
		return
	var is_mobile: bool = GameConstants.should_show_touch_controls()
	var btn_h: float = 56.0 if is_mobile else 46.0
	var font_sz: int = 20 if is_mobile else 18

	_vs_cpu_btn = Button.new()
	_vs_cpu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vs_cpu_btn.custom_minimum_size.y = btn_h
	_vs_cpu_btn.add_theme_font_size_override("font_size", font_sz)
	_vs_cpu_btn.pressed.connect(_on_vs_cpu_pressed)
	menu_box.add_child(_vs_cpu_btn)
	menu_box.move_child(_vs_cpu_btn, exit_btn.get_index())

	var online_row := HBoxContainer.new()
	online_row.name = "OnlineRow"
	online_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	online_row.alignment = BoxContainer.ALIGNMENT_CENTER
	online_row.add_theme_constant_override("separation", 8)
	online_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var steam_rect := TextureRect.new()
	steam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	steam_rect.texture = _make_svg_texture(STEAM_ICON_SVG)
	steam_rect.custom_minimum_size = Vector2(19, 19)
	steam_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	steam_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	steam_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	online_row.add_child(steam_rect)
	var online_lbl := Label.new()
	online_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	online_lbl.text = Loc.t("ui.menu.vs_friend")
	online_lbl.add_theme_font_size_override("font_size", font_sz)
	online_lbl.add_theme_color_override("font_color", Color(0.95, 1.0, 1.0, 1.0))
	online_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bold_f: Font = ResourceLoader.load("res://assets/fonts/Poppins-Bold.ttf") as Font
	if bold_f != null:
		online_lbl.add_theme_font_override("font", bold_f)
	online_row.add_child(online_lbl)
	_vs_cpu_btn.add_child(online_row)

	_vs_prev_btn = Button.new()
	_vs_prev_btn.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_vs_prev_btn.offset_right = 48.0
	_vs_prev_btn.focus_mode = Control.FOCUS_NONE
	_vs_prev_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_prev_btn.icon = _make_svg_texture(TRI_LEFT_SVG)
	_style_edge_arrow_btn(_vs_prev_btn, true)
	_vs_prev_btn.pressed.connect(_on_cycle_cpu_diff.bind(-1))
	_vs_cpu_btn.add_child(_vs_prev_btn)

	_vs_next_btn = Button.new()
	_vs_next_btn.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_vs_next_btn.offset_left = -48.0
	_vs_next_btn.focus_mode = Control.FOCUS_NONE
	_vs_next_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_next_btn.icon = _make_svg_texture(TRI_RIGHT_SVG)
	_style_edge_arrow_btn(_vs_next_btn, false)
	_vs_next_btn.pressed.connect(_on_cycle_cpu_diff.bind(1))
	_vs_cpu_btn.add_child(_vs_next_btn)

	_refresh_vs_diff_btn()


func _refresh_vs_diff_btn() -> void:
	if _vs_cpu_btn != null:
		var online_row: Control = _vs_cpu_btn.get_node_or_null("OnlineRow") as Control
		_vs_cpu_btn.icon = null
		if GameConstants.vs_online:
			_vs_cpu_btn.text = ""
			if online_row != null:
				online_row.visible = true
		elif GameConstants.vs_human:
			if online_row != null:
				online_row.visible = false
			_vs_cpu_btn.text = Loc.t("ui.menu.vs_player")
		else:
			if online_row != null:
				online_row.visible = false
			_vs_cpu_btn.text = Loc.t("ui.menu.vs_cpu") % GameConstants.get_cpu_difficulty_name(GameConstants.cpu_difficulty)


func _on_cycle_cpu_diff(delta: int = 1) -> void:
	var has_online: bool = SteamManager.is_ready
	if GameConstants.vs_online:
		GameConstants.vs_online = false
		if delta > 0:
			GameConstants.vs_human = true
		else:
			GameConstants.vs_human = false
			GameConstants.cpu_difficulty = 2
	elif GameConstants.vs_human:
		GameConstants.vs_human = false
		if delta > 0:
			GameConstants.cpu_difficulty = 0
		elif has_online:
			GameConstants.vs_online = true
		else:
			GameConstants.cpu_difficulty = 2
	else:
		var nxt: int = GameConstants.cpu_difficulty + delta
		if nxt < 0:
			GameConstants.vs_human = true
		elif nxt >= 3:
			if has_online:
				GameConstants.vs_online = true
			else:
				GameConstants.vs_human = true
		else:
			GameConstants.cpu_difficulty = nxt
	_refresh_vs_diff_btn()


func _on_vs_cpu_pressed() -> void:
	if GameConstants.run_mode >= GameConstants.unlocked_modes:
		GameConstants.run_mode = GameConstants.RunMode.STANDARD
	GameConstants.save_settings()
	GameConstants.is_vs_cpu = not GameConstants.vs_human
	MenuSfx.stop_fire_ambience()
	get_tree().change_scene_to_file(VS_CPU_SCENE_PATH)


func _make_svg_texture(svg: String) -> Texture2D:
	if ClassDB.class_exists("DPITexture"):
		var tex: Variant = ClassDB.class_call_static("DPITexture", "create_from_string", svg, 1.5)
		if tex is Texture2D:
			return tex
	var img := Image.new()
	if img.load_svg_from_string(svg, 2.0) == OK:
		return ImageTexture.create_from_image(img)
	return null


func _apply_menu_button_sizing() -> void:
	var is_mobile: bool = GameConstants.should_show_touch_controls()
	var btn_h: float = 56.0 if is_mobile else 46.0
	var font_sz: int = 20 if is_mobile else 18
	for btn in [exit_btn]:
		btn.custom_minimum_size.y = btn_h
		btn.add_theme_font_size_override("font_size", font_sz)
	new_game_btn.custom_minimum_size.y = 114.0 if is_mobile else 104.0
	var bold_font: Font = ResourceLoader.load("res://assets/fonts/Poppins-Bold.ttf") as Font
	if bold_font != null:
		new_game_title_lbl.add_theme_font_override("font", bold_font)
		mode_value_lbl.add_theme_font_override("font", bold_font)
		mode_cleared_lbl.add_theme_font_override("font", bold_font)
		continue_title_lbl.add_theme_font_override("font", bold_font)
		continue_status_lbl.add_theme_font_override("font", bold_font)
	new_game_title_lbl.add_theme_font_size_override("font_size", font_sz)
	continue_title_lbl.add_theme_font_size_override("font_size", font_sz)

	# Full-height left/right edge hit zones with crisp triangle icons.
	mode_prev_btn.text = ""
	mode_next_btn.text = ""
	mode_prev_btn.icon = _make_svg_texture(TRI_LEFT_SVG)
	mode_next_btn.icon = _make_svg_texture(TRI_RIGHT_SVG)
	_lock_tex = _make_svg_texture(LOCK_SVG)
	_sparkle_tex = _make_svg_texture(NEW_SPARKLE_SVG)
	mode_lock_icon.texture = _lock_tex
	_mode_icon_textures.clear()
	for m_i in range(GameConstants.TOTAL_MODES):
		_mode_icon_textures.append(GameConstants.get_mode_icon_texture(m_i))

	if not continue_btn.disabled:
		continue_title_lbl.text = Loc.t("ui.menu.continue")
		continue_btn.custom_minimum_size.y = 84.0 if is_mobile else 74.0
		var m_idx: int = GameConstants.saved_run_mode
		if m_idx >= 0 and m_idx < _mode_icon_textures.size():
			continue_mode_icon.texture = _mode_icon_textures[m_idx]
			continue_mode_icon.visible = true
		else:
			continue_mode_icon.visible = false
		var m_name: String = GameConstants.get_mode_name(m_idx)
		continue_meta_lbl.text = m_name
		continue_meta_lbl.add_theme_color_override("font_color", Color(0.86, 0.98, 0.98, 0.95))
		continue_status_lbl.text = "LVL %d" % save_level
		var c_chip := StyleBoxFlat.new()
		c_chip.bg_color = Color(0.05, 0.16, 0.20, 0.92)
		c_chip.set_corner_radius_all(999)
		c_chip.content_margin_left = 8
		c_chip.content_margin_right = 8
		c_chip.content_margin_top = 2
		c_chip.content_margin_bottom = 2
		continue_status_chip.add_theme_stylebox_override("panel", c_chip)
		var c_norm := StyleBoxFlat.new()
		c_norm.bg_color = Color(0.08, 0.26, 0.30, 0.96)
		c_norm.border_color = Color(0.28, 0.90, 0.84, 0.95)
		c_norm.set_border_width_all(2)
		c_norm.set_corner_radius_all(24)
		var c_hover := c_norm.duplicate() as StyleBoxFlat
		c_hover.bg_color = Color(0.11, 0.33, 0.38, 0.98)
		c_hover.border_color = Color(0.45, 0.96, 0.92, 1.0)
		var c_focus := c_hover.duplicate() as StyleBoxFlat
		c_focus.border_color = Color(1.0, 0.88, 0.42, 1.0)
		c_focus.set_border_width_all(3)
		continue_btn.add_theme_stylebox_override("normal", c_norm)
		continue_btn.add_theme_stylebox_override("hover", c_hover)
		continue_btn.add_theme_stylebox_override("pressed", c_hover)
		continue_btn.add_theme_stylebox_override("focus", c_focus)
	else:
		continue_btn.custom_minimum_size.y = btn_h
		continue_btn.add_theme_font_size_override("font_size", font_sz)
	for side_i in range(2):
		var abtn: Button = mode_prev_btn if side_i == 0 else mode_next_btn
		_style_edge_arrow_btn(abtn, side_i == 0)

	# Give the fat New Game card a rounded-rect radius so it holds 3 lines cleanly.
	_new_game_card_styles.clear()
	for state_name in ["normal", "hover", "pressed", "focus"]:
		var sb: StyleBox = new_game_btn.get_theme_stylebox(state_name)
		if sb is StyleBoxFlat:
			var card_sb := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			card_sb.set_corner_radius_all(24)
			new_game_btn.add_theme_stylebox_override(state_name, card_sb)
			_new_game_card_styles.append({"style": card_sb, "base_border": card_sb.border_color})
	_new_game_halo_style = StyleBoxFlat.new()
	_new_game_halo_style.draw_center = false
	_new_game_halo_style.set_border_width_all(3)
	_new_game_halo_style.set_corner_radius_all(29)
	new_game_btn.pivot_offset = new_game_btn.size * 0.5
	if not new_game_btn.resized.is_connected(_on_new_game_resized):
		new_game_btn.resized.connect(_on_new_game_resized)
	if not new_game_btn.draw.is_connected(_draw_new_game_halo):
		new_game_btn.draw.connect(_draw_new_game_halo)
	_refresh_mode_ui()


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

	if mode_cleared_orb.visible:
		mode_cleared_orb.queue_redraw()
	_update_new_game_pulse()


func _on_new_game_resized() -> void:
	new_game_btn.pivot_offset = new_game_btn.size * 0.5


func _draw_new_game_halo() -> void:
	if not _is_mode_unplayed or _new_game_halo_style == null:
		return
	var pulse: float = 0.5 + 0.5 * sin(elapsed * 5.2)
	var expand: float = 2.0 + 4.0 * pulse
	_new_game_halo_style.set_border_width_all(int(ceilf(expand)) + 1)
	_new_game_halo_style.set_corner_radius_all(24 + int(ceilf(expand)))
	_new_game_halo_style.border_color = Color(0.38, 0.92, 0.52, 0.25 + 0.55 * pulse)
	new_game_btn.draw_style_box(_new_game_halo_style, Rect2(-expand, -expand, new_game_btn.size.x + expand * 2.0, new_game_btn.size.y + expand * 2.0))


func _update_new_game_pulse() -> void:
	var pulse: float = 0.5 + 0.5 * sin(elapsed * 5.2)
	var glow_col := Color(0.38, 0.92, 0.52, 1.0)
	for entry in _new_game_card_styles:
		var sb: StyleBoxFlat = entry["style"] as StyleBoxFlat
		var base_col: Color = entry["base_border"] as Color
		sb.shadow_size = 0
		if _is_mode_unplayed:
			sb.border_color = base_col.lerp(glow_col, 0.35 + 0.65 * pulse)
		else:
			sb.border_color = base_col
	if new_game_btn.scale != Vector2.ONE:
		new_game_btn.scale = Vector2.ONE
	if _is_mode_unplayed:
		new_game_btn.queue_redraw()


func _style_status_chip(bg_col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 7
	sb.content_margin_right = 8
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	mode_status_chip.add_theme_stylebox_override("panel", sb)


func _refresh_mode_ui() -> void:
	var mode_name: String = GameConstants.get_mode_name(GameConstants.run_mode)
	var is_locked: bool = GameConstants.run_mode >= GameConstants.unlocked_modes
	mode_value_lbl.text = mode_name
	if GameConstants.run_mode >= 0 and GameConstants.run_mode < _mode_icon_textures.size():
		mode_icon.texture = _mode_icon_textures[GameConstants.run_mode]
		mode_icon.visible = true
	else:
		mode_icon.visible = false
	mode_icon.modulate = Color(0.70, 0.76, 0.88, 0.65) if is_locked else Color.WHITE
	var can_cycle: bool = GameConstants.TOTAL_MODES > 1
	mode_prev_btn.disabled = not can_cycle
	mode_next_btn.disabled = not can_cycle
	mode_lock_icon.visible = is_locked
	if is_locked:
		_is_mode_unplayed = false
		new_game_title_lbl.add_theme_color_override("font_color", Color(0.60, 0.66, 0.78, 0.85))
		mode_value_lbl.add_theme_color_override("font_color", Color(0.64, 0.70, 0.82, 0.92))
		var prev_name: String = GameConstants.get_mode_name(maxi(0, GameConstants.run_mode - 1))
		var full_game_only: bool = GameConstants.is_demo() and GameConstants.run_mode >= GameConstants.DEMO_MAX_MODES
		if full_game_only:
			mode_desc_lbl.text = Loc.t("ui.demo.full_only")
		elif GameConstants.run_mode >= GameConstants.IMPLEMENTED_MODES:
			mode_desc_lbl.text = "Coming Soon  |  Clear %s" % prev_name
		elif GameConstants.is_demo():
			mode_desc_lbl.text = "Clear Standard Lvl %d to unlock" % GameConstants.DEMO_MAX_LEVEL
		else:
			mode_desc_lbl.text = "Clear %s to unlock" % prev_name
		mode_status_chip.visible = true
		mode_status_row.visible = true
		mode_lock_icon.texture = _lock_tex
		mode_lock_icon.visible = true
		mode_cleared_orb.visible = false
		mode_cleared_lbl.visible = true
		mode_cleared_lbl.text = "FULL GAME" if full_game_only else Loc.t("ui.badge.locked")
		mode_cleared_lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.86, 0.95))
		_style_status_chip(Color(0.16, 0.18, 0.28, 0.92))
	else:
		new_game_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0, 1.0))
		mode_desc_lbl.text = GameConstants.get_mode_desc(GameConstants.run_mode)
		var is_cleared: bool = GameConstants.is_mode_cleared(GameConstants.run_mode)
		var is_unplayed: bool = not GameConstants.is_mode_played(GameConstants.run_mode)
		if is_unplayed and not is_cleared:
			mode_value_lbl.add_theme_color_override("font_color", Color(0.46, 0.94, 0.58, 1.0))
		else:
			mode_value_lbl.add_theme_color_override("font_color", Color(0.62, 0.94, 0.92, 1.0))
		_is_mode_unplayed = is_unplayed
		mode_cleared_orb.visible = is_cleared
		if is_cleared:
			mode_status_chip.visible = true
			mode_status_row.visible = true
			mode_lock_icon.visible = false
			mode_cleared_lbl.visible = true
			mode_cleared_lbl.text = Loc.t("ui.badge.cleared")
			mode_cleared_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42, 1.0))
			_style_status_chip(Color(0.24, 0.19, 0.08, 0.92))
		elif is_unplayed:
			mode_status_chip.visible = true
			mode_status_row.visible = true
			mode_lock_icon.texture = _sparkle_tex
			mode_lock_icon.visible = true
			mode_cleared_lbl.visible = true
			mode_cleared_lbl.text = Loc.t("ui.badge.new")
			mode_cleared_lbl.add_theme_color_override("font_color", Color(0.38, 0.92, 0.52, 1.0))
			_style_status_chip(Color(0.08, 0.24, 0.14, 0.95))
		else:
			mode_status_chip.visible = false
			mode_status_row.visible = false
			mode_lock_icon.visible = false
			mode_cleared_lbl.visible = false
	_update_new_game_pulse()


func _on_cycle_mode(step: int) -> void:
	if GameConstants.TOTAL_MODES <= 1:
		return
	GameConstants.run_mode = posmod(GameConstants.run_mode + step, GameConstants.TOTAL_MODES)
	if GameConstants.run_mode < GameConstants.unlocked_modes:
		GameConstants.save_settings()
	_refresh_mode_ui()


func _on_new_game_pressed() -> void:
	if GameConstants.run_mode >= GameConstants.unlocked_modes:
		MenuSfx.play_back()
		return
	if not continue_btn.disabled and _confirm_overlay != null:
		if save_level > 1:
			_confirm_body_lbl.text = Loc.t("ui.menu.overwrite_run") % save_level
		elif save_score > 0:
			_confirm_body_lbl.text = "Starting a new game will overwrite your current run (Score: %d)." % save_score
		else:
			_confirm_body_lbl.text = "Starting a new game will overwrite your current Level 1 run."
		_confirm_overlay.visible = true
		_confirm_cancel_btn.grab_focus()
		return
	_start_new_game()


func _start_new_game() -> void:
	GameConstants.saved_run_mode = GameConstants.run_mode
	GameConstants.run_elapsed_sec = 0.0
	GameConstants.mark_mode_played(GameConstants.run_mode)
	GameConstants.pending_start_level = 1
	GameConstants.pending_start_score = 0
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _build_confirm_overlay() -> void:
	_confirm_overlay = ColorRect.new()
	_confirm_overlay.visible = false
	_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.color = Color(0.04, 0.03, 0.09, 0.78)
	_confirm_overlay.z_index = 50
	add_child(_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(400, 0)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.09, 0.07, 0.17, 0.98)
	card_style.border_color = Color(0.98, 0.34, 0.44, 0.95)
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(24)
	card_style.content_margin_left = 26
	card_style.content_margin_right = 26
	card_style.content_margin_top = 22
	card_style.content_margin_bottom = 22
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "OVERWRITE RUN?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42, 1.0))
	var bold_font: Font = ResourceLoader.load("res://assets/fonts/Poppins-Bold.ttf") as Font
	if bold_font != null:
		title.add_theme_font_override("font", bold_font)
	vbox.add_child(title)

	_confirm_body_lbl = Label.new()
	_confirm_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body_lbl.add_theme_font_size_override("font_size", 15)
	_confirm_body_lbl.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98, 0.95))
	vbox.add_child(_confirm_body_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	_confirm_cancel_btn = Button.new()
	_confirm_cancel_btn.text = "Cancel"
	_confirm_cancel_btn.custom_minimum_size = Vector2(144, 44)
	_confirm_cancel_btn.add_theme_font_size_override("font_size", 16)
	_confirm_cancel_btn.pressed.connect(_close_confirm_overlay)
	btn_row.add_child(_confirm_cancel_btn)

	_confirm_start_btn = Button.new()
	_confirm_start_btn.text = "Start New"
	_confirm_start_btn.custom_minimum_size = Vector2(144, 44)
	_confirm_start_btn.add_theme_font_size_override("font_size", 16)
	_confirm_start_btn.pressed.connect(_start_new_game)
	btn_row.add_child(_confirm_start_btn)

	_confirm_cancel_btn.focus_neighbor_right = _confirm_start_btn.get_path()
	_confirm_start_btn.focus_neighbor_left = _confirm_cancel_btn.get_path()


func _close_confirm_overlay() -> void:
	if _confirm_overlay != null:
		_confirm_overlay.visible = false
	new_game_btn.grab_focus()


func _on_continue_pressed() -> void:
	GameConstants.run_mode = GameConstants.saved_run_mode
	GameConstants.run_elapsed_sec = save_elapsed_sec
	GameConstants.pending_start_level = save_level
	GameConstants.pending_start_score = save_score
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _input(event: InputEvent) -> void:
	if _confirm_overlay != null and _confirm_overlay.visible:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_close_confirm_overlay()
			get_viewport().set_input_as_handled()
		return
	if get_viewport().gui_get_focus_owner() == new_game_btn:
		if event.is_action_pressed("ui_left"):
			MenuSfx.play_move()
			_on_cycle_mode(-1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right"):
			MenuSfx.play_move()
			_on_cycle_mode(1)
			get_viewport().set_input_as_handled()
	elif _vs_cpu_btn != null and get_viewport().gui_get_focus_owner() == _vs_cpu_btn:
		if event.is_action_pressed("ui_left"):
			MenuSfx.play_move()
			_on_cycle_cpu_diff(-1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right"):
			MenuSfx.play_move()
			_on_cycle_cpu_diff(1)
			get_viewport().set_input_as_handled()


func _style_edge_arrow_btn(abtn: Button, is_left: bool) -> void:
	var edge_normal := StyleBoxFlat.new()
	edge_normal.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	edge_normal.set_content_margin_all(0)
	if is_left:
		edge_normal.corner_radius_top_left = 22
		edge_normal.corner_radius_bottom_left = 22
	else:
		edge_normal.corner_radius_top_right = 22
		edge_normal.corner_radius_bottom_right = 22
	var edge_hover := edge_normal.duplicate() as StyleBoxFlat
	edge_hover.bg_color = Color(0.24, 0.82, 0.88, 0.16)
	var edge_pressed := edge_normal.duplicate() as StyleBoxFlat
	edge_pressed.bg_color = Color(0.24, 0.82, 0.88, 0.28)
	abtn.add_theme_stylebox_override("normal", edge_normal)
	abtn.add_theme_stylebox_override("hover", edge_hover)
	abtn.add_theme_stylebox_override("pressed", edge_pressed)
	abtn.add_theme_stylebox_override("focus", edge_normal)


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
