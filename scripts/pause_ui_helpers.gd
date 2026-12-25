extends RefCounted
## Toggle switch and Tracklist UI styling/construction helpers extracted from main.gd.

static func make_toggle_texture(is_on: bool) -> Texture2D:
	var track: String = "#38c770" if is_on else "#5c6170"
	var border: String = "#229650" if is_on else "#3e424d"
	var knob_x: String = "43" if is_on else "15"
	var svg: String = """<svg xmlns="http://www.w3.org/2000/svg" width="58" height="30" viewBox="0 0 58 30">
<rect x="1" y="1" width="56" height="28" rx="14" ry="14" fill="%s" stroke="%s" stroke-width="2"/>
<circle cx="%s" cy="15" r="10.5" fill="#fafcff"/>
</svg>""" % [track, border, knob_x]
	var dpi_tex := DPITexture.create_from_string(svg, 1.0)
	if dpi_tex != null:
		return dpi_tex
	var img := Image.new()
	img.load_svg_from_string(svg, 2.0)
	return ImageTexture.create_from_image(img)


static func style_toggle(
	btn: CheckButton,
	label_text: String,
	enabled: bool,
	on_tex: Texture2D,
	off_tex: Texture2D,
	flat_row: bool = false
) -> void:
	btn.text = label_text
	btn.add_theme_icon_override("checked", on_tex)
	btn.add_theme_icon_override("unchecked", off_tex)
	btn.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0) if enabled else Color(0.72, 0.76, 0.84))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)

	var normal := StyleBoxFlat.new()
	if flat_row:
		normal.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		normal.set_border_width_all(0)
		normal.set_corner_radius_all(12)
		normal.content_margin_left = 14.0
		normal.content_margin_right = 12.0
		normal.content_margin_top = 7.0
		normal.content_margin_bottom = 7.0
	else:
		# Calm, subtle row background so the chunky green/grey toggle switch is the star.
		normal.bg_color = Color(0.14, 0.12, 0.22, 0.88)
		normal.border_color = Color(0.32, 0.36, 0.50, 0.45)
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(999)
		normal.corner_detail = 16
		normal.content_margin_left = 20.0
		normal.content_margin_right = 16.0
		normal.content_margin_top = 8.0
		normal.content_margin_bottom = 8.0

	var hover := normal.duplicate() as StyleBoxFlat
	if flat_row:
		hover.bg_color = Color(0.18, 0.20, 0.34, 0.45)
	else:
		hover.bg_color = normal.bg_color.lightened(0.09)
		hover.border_color = normal.border_color.lightened(0.20)

	var focus := hover.duplicate() as StyleBoxFlat
	if flat_row:
		focus.bg_color = Color(0.20, 0.18, 0.32, 0.55)
		focus.border_color = Color(1.0, 0.84, 0.42, 0.95)
		focus.set_border_width_all(2)
	else:
		focus.border_color = Color(1.0, 0.84, 0.42, 0.95)
		focus.set_border_width_all(3)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("hover_pressed", hover)
	btn.add_theme_stylebox_override("focus", focus)


static func style_tracklist_scroll(scroll: ScrollContainer) -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.05, 0.04, 0.10, 0.55)
	panel.border_color = Color(0.20, 0.72, 0.74, 0.32)
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(16)
	panel.set_content_margin_all(8)
	scroll.add_theme_stylebox_override("panel", panel)

	var vbar: VScrollBar = scroll.get_v_scroll_bar()
	if vbar == null:
		return
	vbar.custom_minimum_size = Vector2(10, 0)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.08, 0.07, 0.16, 0.85)
	track.set_corner_radius_all(999)
	track.content_margin_left = 4.0
	track.content_margin_right = 4.0

	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color(0.20, 0.82, 0.78, 0.70)
	grabber.set_corner_radius_all(999)

	var grabber_hi := grabber.duplicate() as StyleBoxFlat
	grabber_hi.bg_color = Color(0.32, 0.94, 0.88, 0.94)

	var grabber_press := grabber.duplicate() as StyleBoxFlat
	grabber_press.bg_color = Color(1.0, 0.84, 0.32, 0.95)

	vbar.add_theme_stylebox_override("scroll", track)
	vbar.add_theme_stylebox_override("grabber", grabber)
	vbar.add_theme_stylebox_override("grabber_highlight", grabber_hi)
	vbar.add_theme_stylebox_override("grabber_pressed", grabber_press)


static func build_tracklist_ui(main) -> void:
	for child in main.tracklist_items.get_children():
		child.queue_free()
	main._track_toggles.clear()
	main._track_title_labels.clear()
	var scroll: ScrollContainer = main.tracklist_scroll
	if scroll != null:
		scroll.custom_minimum_size = Vector2(440, 274)
		scroll.follow_focus = true
		style_tracklist_scroll(scroll)
	for i in range(MusicManager.TRACKS.size()):
		var track_name: String = String(MusicManager.TRACKS[i]["name"])
		var track_slug: String = String(MusicManager.TRACKS[i].get("slug", ""))
		var track_desc: String = Loc.t("track.%s.desc" % track_slug) if not track_slug.is_empty() else String(MusicManager.TRACKS[i].get("desc", ""))
		var btn := CheckButton.new()
		btn.custom_minimum_size = Vector2(0, 64 if not track_desc.is_empty() else 46)
		btn.tooltip_text = track_desc
		var is_on: bool = GameConstants.enabled_bgm_tracks[i]
		btn.set_pressed_no_signal(is_on)
		main._style_toggle(btn, "", is_on, true)
		btn.toggled.connect(func(enabled: bool) -> void: main._on_track_toggled(i, btn, track_name, enabled))
		if scroll != null:
			btn.focus_entered.connect(func() -> void: scroll.ensure_control_visible.call_deferred(btn))

		var play_area := Button.new()
		play_area.flat = true
		play_area.focus_mode = Control.FOCUS_NONE
		play_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		play_area.tooltip_text = track_desc
		play_area.set_anchors_preset(Control.PRESET_FULL_RECT)
		play_area.offset_right = -78.0
		var pa_normal := StyleBoxFlat.new()
		pa_normal.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		pa_normal.set_corner_radius_all(12)
		var pa_hover := StyleBoxFlat.new()
		pa_hover.bg_color = Color(0.24, 0.28, 0.44, 0.30)
		pa_hover.set_corner_radius_all(12)
		var pa_pressed := StyleBoxFlat.new()
		pa_pressed.bg_color = Color(0.20, 0.82, 0.78, 0.20)
		pa_pressed.set_corner_radius_all(12)
		play_area.add_theme_stylebox_override("normal", pa_normal)
		play_area.add_theme_stylebox_override("hover", pa_hover)
		play_area.add_theme_stylebox_override("pressed", pa_pressed)
		play_area.pressed.connect(func() -> void: MusicManager.play_track(i))
		btn.add_child(play_area)

		var row_pad := MarginContainer.new()
		row_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
		row_pad.add_theme_constant_override("margin_left", 20)
		row_pad.add_theme_constant_override("margin_right", 80)
		row_pad.add_theme_constant_override("margin_top", 0)
		row_pad.add_theme_constant_override("margin_bottom", 2)
		btn.add_child(row_pad)

		var text_vbox := VBoxContainer.new()
		text_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		text_vbox.add_theme_constant_override("separation", 0)
		row_pad.add_child(text_vbox)

		var title_lbl := Label.new()
		title_lbl.text = track_name
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.add_theme_font_size_override("font_size", 15)
		title_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
		text_vbox.add_child(title_lbl)
		main._track_title_labels.append(title_lbl)

		if not track_desc.is_empty():
			var desc_lbl := Label.new()
			desc_lbl.text = track_desc
			desc_lbl.clip_text = true
			desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			desc_lbl.add_theme_font_size_override("font_size", 11)
			desc_lbl.add_theme_color_override("font_color", Color(0.66, 0.74, 0.86, 0.88))
			text_vbox.add_child(desc_lbl)

		main.tracklist_items.add_child(btn)
		main._track_toggles.append(btn)

	# Wire explicit vertical focus neighbors so gamepad navigation scrolls through all 20 tracks
	# instead of jumping to Back at the bottom of the visible viewport.
	if not main._track_toggles.is_empty():
		var count: int = main._track_toggles.size()
		for i in range(count):
			var cur: CheckButton = main._track_toggles[i]
			cur.focus_neighbor_top = main._track_toggles[i - 1].get_path() if i > 0 else cur.get_path()
			cur.focus_neighbor_bottom = main._track_toggles[i + 1].get_path() if i < count - 1 else main.tracklist_all_on_btn.get_path()
		main.tracklist_all_on_btn.focus_neighbor_top = main._track_toggles[count - 1].get_path()
		main.tracklist_all_off_btn.focus_neighbor_top = main._track_toggles[count - 1].get_path()
		main.tracklist_all_on_btn.focus_neighbor_right = main.tracklist_all_off_btn.get_path()
		main.tracklist_all_off_btn.focus_neighbor_left = main.tracklist_all_on_btn.get_path()
		main.tracklist_all_on_btn.focus_neighbor_bottom = main.tracklist_back_btn.get_path()
		main.tracklist_all_off_btn.focus_neighbor_bottom = main.tracklist_back_btn.get_path()
		main.tracklist_back_btn.focus_neighbor_top = main.tracklist_all_on_btn.get_path()
		main.tracklist_back_btn.focus_neighbor_bottom = main.tracklist_back_btn.get_path()
