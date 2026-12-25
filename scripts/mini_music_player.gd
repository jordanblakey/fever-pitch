class_name MiniMusicPlayer
extends Control
## Top-right music player shown expanded in the Pause menu, plus track-change toasts on track switch.

const NOTE_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="#52D9F2" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M13 17V4"/><circle cx="9.5" cy="17" r="3.5" fill="#52D9F2"/></svg>'
const PLAY_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16" fill="#FFFFFF"><polygon points="6 4 20 12 6 20 6 4"/></svg>'
const PAUSE_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16" fill="#FFFFFF"><rect x="6" y="4" width="4" height="16" rx="1"/><rect x="14" y="4" width="4" height="16" rx="1"/></svg>'
const PREV_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polygon points="19 20 9 12 19 4 19 20" fill="#FFFFFF"/><line x1="5" y1="19" x2="5" y2="5"/></svg>'
const NEXT_SVG := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polygon points="5 4 15 12 5 20 5 4" fill="#FFFFFF"/><line x1="19" y1="5" x2="19" y2="19"/></svg>'

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

var _expanded_panel: PanelContainer
var _track_label: Label
var _prev_btn: Button
var _play_pause_btn: Button
var _next_btn: Button

var _note_tex: Texture2D
var _play_tex: Texture2D
var _pause_tex: Texture2D
var _prev_tex: Texture2D
var _next_tex: Texture2D
var _overlay_node: Control = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 25
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -360.0
	offset_top = 14.0
	offset_right = -14.0
	offset_bottom = 120.0

	_overlay_node = get_parent().get_node_or_null("Overlay") as Control
	_build_ui()
	_refresh_labels()

	if MusicManager.has_signal("track_changed"):
		MusicManager.track_changed.connect(_on_track_changed)
	if MusicManager.has_signal("playback_toggled"):
		MusicManager.playback_toggled.connect(_on_playback_toggled)


func _make_svg_texture(svg: String) -> Texture2D:
	if ClassDB.class_exists("DPITexture"):
		var tex: Variant = ClassDB.class_call_static("DPITexture", "create_from_string", svg, 1.5)
		if tex is Texture2D:
			return tex
	var img := Image.new()
	if img.load_svg_from_string(svg, 2.0) == OK:
		return ImageTexture.create_from_image(img)
	return null


func _build_ui() -> void:
	_note_tex = _make_svg_texture(NOTE_SVG)
	_play_tex = _make_svg_texture(PLAY_SVG)
	_pause_tex = _make_svg_texture(PAUSE_SVG)
	_prev_tex = _make_svg_texture(PREV_SVG)
	_next_tex = _make_svg_texture(NEXT_SVG)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	vbox.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	vbox.grow_vertical = Control.GROW_DIRECTION_END
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	# Expanded player card (visible only when Pause overlay is open)
	_expanded_panel = PanelContainer.new()
	_expanded_panel.visible = false
	_expanded_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.08, 0.06, 0.14, 0.94)
	card_style.border_color = Color(0.32, 0.85, 0.95, 0.6)
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(14)
	card_style.content_margin_left = 12
	card_style.content_margin_right = 10
	card_style.content_margin_top = 8
	card_style.content_margin_bottom = 8
	_expanded_panel.add_theme_stylebox_override("panel", card_style)
	vbox.add_child(_expanded_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	_expanded_panel.add_child(hbox)

	_track_label = Label.new()
	_track_label.custom_minimum_size = Vector2(140, 0)
	_track_label.clip_text = true
	_track_label.add_theme_font_size_override("font_size", 13)
	_track_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	hbox.add_child(_track_label)

	_prev_btn = Button.new()
	_prev_btn.text = "" if _prev_tex != null else "<<"
	_prev_btn.icon = _prev_tex
	_prev_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prev_btn.focus_mode = Control.FOCUS_ALL
	_prev_btn.custom_minimum_size = Vector2(32, 30)
	_prev_btn.tooltip_text = "Previous Track"
	_prev_btn.pressed.connect(func() -> void: MusicManager.prev_track())
	hbox.add_child(_prev_btn)

	_play_pause_btn = Button.new()
	_play_pause_btn.text = ""
	_play_pause_btn.icon = _pause_tex
	_play_pause_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_play_pause_btn.focus_mode = Control.FOCUS_ALL
	_play_pause_btn.custom_minimum_size = Vector2(32, 30)
	_play_pause_btn.tooltip_text = "Play / Pause"
	_play_pause_btn.pressed.connect(func() -> void: MusicManager.toggle_playback())
	hbox.add_child(_play_pause_btn)

	_next_btn = Button.new()
	_next_btn.text = "" if _next_tex != null else ">>"
	_next_btn.icon = _next_tex
	_next_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_next_btn.focus_mode = Control.FOCUS_ALL
	_next_btn.custom_minimum_size = Vector2(32, 30)
	_next_btn.tooltip_text = "Next Track"
	_next_btn.pressed.connect(func() -> void: MusicManager.skip_track())
	hbox.add_child(_next_btn)

	_prev_btn.focus_neighbor_right = _play_pause_btn.get_path()
	_play_pause_btn.focus_neighbor_left = _prev_btn.get_path()
	_play_pause_btn.focus_neighbor_right = _next_btn.get_path()
	_next_btn.focus_neighbor_left = _play_pause_btn.get_path()
	_next_btn.focus_neighbor_right = _next_btn.get_path()

	# Track-change toast (top-right)
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.modulate.a = 0.0
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.08, 0.06, 0.14, 0.92)
	toast_style.border_color = Color(0.32, 0.85, 0.95, 0.35)
	toast_style.set_border_width_all(2)
	toast_style.set_corner_radius_all(12)
	toast_style.content_margin_left = 12
	toast_style.content_margin_right = 12
	toast_style.content_margin_top = 6
	toast_style.content_margin_bottom = 6
	_toast_panel.add_theme_stylebox_override("panel", toast_style)
	vbox.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.add_theme_font_size_override("font_size", 13)
	_toast_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_toast_panel.add_child(_toast_label)


func get_focus_target() -> Control:
	return _prev_btn


func set_return_focus(target: Control) -> void:
	if target == null:
		return
	var tp: NodePath = target.get_path()
	_prev_btn.focus_neighbor_left = tp
	_prev_btn.focus_neighbor_bottom = tp
	_play_pause_btn.focus_neighbor_bottom = tp
	_next_btn.focus_neighbor_bottom = tp


func _refresh_labels() -> void:
	var track_name: String = MusicManager.get_current_track_name()
	if track_name.is_empty():
		track_name = "No Track"
	if _track_label != null:
		_track_label.text = track_name
	var paused: bool = MusicManager.is_music_paused()
	if _play_pause_btn != null:
		var target_tex: Texture2D = _play_tex if paused else _pause_tex
		_play_pause_btn.icon = target_tex
		_play_pause_btn.text = "" if target_tex != null else ("Play" if paused else "Pause")
		_play_pause_btn.tooltip_text = "Play" if paused else "Pause"


func _on_track_changed(track_name: String) -> void:
	_refresh_labels()
	if track_name.is_empty():
		return
	_toast_label.text = Loc.t("ui.music.now_playing") % track_name
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	_toast_timer = 2.8


func _on_playback_toggled(_is_playing: bool) -> void:
	_refresh_labels()


func _process(delta: float) -> void:
	var is_pause_menu: bool = (
		_overlay_node != null
		and _overlay_node.visible
		and get_parent().get("current_state") == GameConstants.State.PAUSED
	)
	_expanded_panel.visible = is_pause_menu

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.5:
			_toast_panel.modulate.a = clampf(_toast_timer / 0.5, 0.0, 1.0)
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
			_toast_panel.modulate.a = 0.0
