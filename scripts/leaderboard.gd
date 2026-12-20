class_name Leaderboard
extends RefCounted

const LEADERBOARD_PATH: String = "user://leaderboard.json"
const MAX_ENTRIES: int = 10
const MAX_NAME_LEN: int = 12
const DEFAULT_NAME: String = "PLAYER"
const DEFAULT_MODE: String = "standard"
const RUN_MODES: Array[Dictionary] = [
	{"id": "standard", "label": "Standard"},
	{"id": "hyper_culture", "label": "Hyper Culture"},
	{"id": "overdose", "label": "Overdose"},
	{"id": "resistance", "label": "Resistance"},
]


static func normalize_mode(mode: String) -> String:
	for m in RUN_MODES:
		if String(m["id"]) == mode:
			return mode
	return DEFAULT_MODE


static func get_mode_label(mode: String) -> String:
	var norm: String = normalize_mode(mode)
	for m in RUN_MODES:
		if String(m["id"]) == norm:
			return String(m["label"])
	return "Standard"


static func _empty_boards() -> Dictionary:
	var boards: Dictionary = {}
	for m in RUN_MODES:
		boards[String(m["id"])] = []
	return boards


static func sanitize_name(raw: String) -> String:
	var trimmed: String = raw.strip_edges()
	var out: String = ""
	for i in range(trimmed.length()):
		var code: int = trimmed.unicode_at(i)
		if code >= 32 and code <= 126:
			out += trimmed.substr(i, 1)
			if out.length() >= MAX_NAME_LEN:
				break
	out = out.strip_edges()
	return out if out != "" else DEFAULT_NAME


static func _load_raw_data() -> Dictionary:
	var default_data: Dictionary = {"last_name": DEFAULT_NAME, "boards": _empty_boards()}
	if not FileAccess.file_exists(LEADERBOARD_PATH):
		return default_data
	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.READ)
	if file == null:
		return default_data
	var text: String = file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return default_data
	var data: Dictionary = json.data as Dictionary
	var boards: Dictionary = _empty_boards()
	if data.has("boards") and data["boards"] is Dictionary:
		var raw_boards: Dictionary = data["boards"] as Dictionary
		for m in RUN_MODES:
			var mid: String = String(m["id"])
			if raw_boards.has(mid) and raw_boards[mid] is Array:
				boards[mid] = raw_boards[mid]
	elif data.has("entries") and data["entries"] is Array:
		# Migrate legacy flat leaderboard entries into the standard board.
		boards[DEFAULT_MODE] = data["entries"]
	return {
		"last_name": sanitize_name(String(data.get("last_name", DEFAULT_NAME))),
		"boards": boards,
	}


static func _save_raw_data(data: Dictionary) -> void:
	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


static func _sort_entries(a: Dictionary, b: Dictionary) -> bool:
	var sa: int = int(a.get("score", 0))
	var sb: int = int(b.get("score", 0))
	if sa != sb:
		return sa > sb
	var la: int = int(a.get("level", 1))
	var lb: int = int(b.get("level", 1))
	if la != lb:
		return la > lb
	return bool(a.get("cleared", false)) and not bool(b.get("cleared", false))


static func _sanitize_entries(raw_entries: Variant) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if raw_entries is Array:
		for item in raw_entries:
			if item is Dictionary:
				var score_val: int = maxi(0, int(item.get("score", 0)))
				if score_val <= 0:
					continue
				entries.append({
					"name": sanitize_name(String(item.get("name", DEFAULT_NAME))),
					"score": score_val,
					"level": maxi(1, int(item.get("level", 1))),
					"cleared": bool(item.get("cleared", false)),
					"date": String(item.get("date", "")),
				})
	entries.sort_custom(_sort_entries)
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)
	return entries


static func load_entries(mode: String = DEFAULT_MODE) -> Array[Dictionary]:
	var norm: String = normalize_mode(mode)
	var data: Dictionary = _load_raw_data()
	var boards: Dictionary = data.get("boards", _empty_boards()) as Dictionary
	return _sanitize_entries(boards.get(norm, []))


static func get_last_player_name() -> String:
	var data: Dictionary = _load_raw_data()
	return sanitize_name(String(data.get("last_name", DEFAULT_NAME)))


static func set_last_player_name(player_name: String) -> void:
	var data: Dictionary = _load_raw_data()
	data["last_name"] = sanitize_name(player_name)
	_save_raw_data(data)


static func qualifies(score: int, mode: String = DEFAULT_MODE) -> bool:
	if score <= 0:
		return false
	var entries: Array[Dictionary] = load_entries(mode)
	if entries.size() < MAX_ENTRIES:
		return true
	return score > int(entries[entries.size() - 1]["score"])


static func submit_score(player_name: String, score: int, level: int, cleared: bool = false, mode: String = DEFAULT_MODE) -> int:
	if score <= 0:
		return -1
	var norm: String = normalize_mode(mode)
	var clean_name: String = sanitize_name(player_name)
	var data: Dictionary = _load_raw_data()
	var boards: Dictionary = data.get("boards", _empty_boards()) as Dictionary
	var entries: Array[Dictionary] = _sanitize_entries(boards.get(norm, []))
	var new_entry: Dictionary = {
		"name": clean_name,
		"score": score,
		"level": maxi(1, level),
		"cleared": cleared,
		"date": Time.get_date_string_from_system(),
	}
	entries.append(new_entry)
	entries.sort_custom(_sort_entries)
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)

	var rank: int = -1
	for i in range(entries.size()):
		if entries[i] == new_entry:
			rank = i + 1
			break

	boards[norm] = entries
	_save_raw_data({
		"last_name": clean_name,
		"boards": boards,
	})
	return rank


static func clear_entries(mode: String = "") -> void:
	var data: Dictionary = _load_raw_data()
	var last_name: String = sanitize_name(String(data.get("last_name", DEFAULT_NAME)))
	if mode == "":
		_save_raw_data({
			"last_name": last_name,
			"boards": _empty_boards(),
		})
		return
	var norm: String = normalize_mode(mode)
	var boards: Dictionary = data.get("boards", _empty_boards()) as Dictionary
	boards[norm] = []
	_save_raw_data({
		"last_name": last_name,
		"boards": boards,
	})


static func seed_sample_runs(mode: String = "") -> void:
	var data: Dictionary = _load_raw_data()
	var last_name: String = sanitize_name(String(data.get("last_name", DEFAULT_NAME)))
	var boards: Dictionary = data.get("boards", _empty_boards()) as Dictionary
	var today: String = Time.get_date_string_from_system()
	var templates: Dictionary = {
		"standard": [
			{"name": "PASTEUR", "score": 48200, "level": 20, "cleared": true, "date": today},
			{"name": "FLEMING", "score": 39400, "level": 20, "cleared": true, "date": today},
			{"name": "CURIE", "score": 31850, "level": 17, "cleared": false, "date": today},
		],
		"hyper_culture": [
			{"name": "FEVER_X", "score": 142500, "level": 20, "cleared": true, "date": today},
			{"name": "CHAIN_99", "score": 118200, "level": 20, "cleared": true, "date": today},
			{"name": "CAPSULE", "score": 87400, "level": 16, "cleared": false, "date": today},
			{"name": "BLITZ", "score": 54900, "level": 11, "cleared": false, "date": today},
		],
		"overdose": [
			{"name": "SURGEON", "score": 61400, "level": 20, "cleared": true, "date": today},
			{"name": "PURGE", "score": 44800, "level": 15, "cleared": false, "date": today},
			{"name": "ORB_PRO", "score": 29300, "level": 11, "cleared": false, "date": today},
		],
		"resistance": [
			{"name": "WARD_20", "score": 73600, "level": 20, "cleared": true, "date": today},
			{"name": "IMMUNE", "score": 51200, "level": 16, "cleared": false, "date": today},
			{"name": "ARMOR_X", "score": 33900, "level": 12, "cleared": false, "date": today},
		],
	}
	if mode == "":
		for m in RUN_MODES:
			var mid: String = String(m["id"])
			boards[mid] = _sanitize_entries(templates.get(mid, []))
	else:
		var norm: String = normalize_mode(mode)
		boards[norm] = _sanitize_entries(templates.get(norm, []))
	_save_raw_data({
		"last_name": last_name,
		"boards": boards,
	})


static func create_leaderboard_overlay(parent: Control, on_close: Callable) -> Dictionary:
	var scrim := ColorRect.new()
	scrim.name = "LeaderboardOverlay"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.03, 0.08, 0.88)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.visible = false
	parent.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 520)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.07, 0.05, 0.14, 0.96)
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card_style.border_color = Color(0.18, 0.86, 0.80, 0.78)
	card_style.corner_radius_top_left = 18
	card_style.corner_radius_top_right = 18
	card_style.corner_radius_bottom_right = 18
	card_style.corner_radius_bottom_left = 18
	card_style.shadow_color = Color(0.01, 0.01, 0.04, 0.92)
	card_style.shadow_size = 16
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "LEADERBOARD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28, 1.0))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Top 10 Standard High Scores"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color(0.75, 0.84, 0.92, 0.88))
	vbox.add_child(subtitle)

	var tabs_row := HBoxContainer.new()
	tabs_row.name = "ModeTabs"
	tabs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs_row.add_theme_constant_override("separation", 8)
	vbox.add_child(tabs_row)

	var header := _make_row("#", "PLAYER", "LVL", "SCORE", "DATE", Color(0.65, 0.88, 0.90, 0.85), 13)
	vbox.add_child(header)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	var rows_box := VBoxContainer.new()
	rows_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_box.add_theme_constant_override("separation", 5)
	vbox.add_child(rows_box)

	var back_btn := Button.new()
	back_btn.name = "LeaderboardBackButton"
	back_btn.custom_minimum_size = Vector2(200, 44)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.text = "Back"
	back_btn.pressed.connect(on_close)
	vbox.add_child(back_btn)

	var ui: Dictionary = {
		"overlay": scrim,
		"subtitle": subtitle,
		"mode_btns": {},
		"rows_box": rows_box,
		"back_btn": back_btn,
		"active_mode": DEFAULT_MODE,
		"highlight_mode": "",
		"highlight_rank": - 1,
	}

	var mode_btns: Dictionary = ui["mode_btns"] as Dictionary
	for m in RUN_MODES:
		var mid: String = String(m["id"])
		var btn := Button.new()
		btn.text = String(m["label"])
		btn.toggle_mode = true
		btn.custom_minimum_size = Vector2(126, 34)
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(func() -> void:
			ui["active_mode"] = mid
			refresh_leaderboard_overlay(ui, int(ui["highlight_rank"]), mid, String(ui["highlight_mode"]))
		)
		tabs_row.add_child(btn)
		mode_btns[mid] = btn

	return ui


static func refresh_leaderboard_overlay(
	ui: Dictionary,
	highlight_rank: int = -1,
	mode: String = "",
	highlight_mode: String = ""
) -> void:
	var rows_box: VBoxContainer = ui.get("rows_box") as VBoxContainer
	if rows_box == null:
		return
	var active_mode: String = normalize_mode(mode if mode != "" else String(ui.get("active_mode", DEFAULT_MODE)))
	var hi_mode: String = normalize_mode(highlight_mode) if highlight_mode != "" else (active_mode if highlight_rank > 0 else "")
	ui["active_mode"] = active_mode
	ui["highlight_rank"] = highlight_rank
	ui["highlight_mode"] = hi_mode

	var subtitle: Label = ui.get("subtitle") as Label
	if subtitle != null:
		subtitle.text = "Top 10 %s High Scores" % get_mode_label(active_mode)

	var mode_btns: Dictionary = ui.get("mode_btns", {}) as Dictionary
	for mid in mode_btns.keys():
		var btn: Button = mode_btns[mid] as Button
		if btn != null:
			var is_active: bool = (String(mid) == active_mode)
			btn.set_pressed_no_signal(is_active)
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_active else Color(0.72, 0.78, 0.88, 0.78)

	for child in rows_box.get_children():
		child.queue_free()

	var entries: Array[Dictionary] = load_entries(active_mode)
	if entries.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No %s scores recorded yet.\nFinish a run to claim #1!" % get_mode_label(active_mode)
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_lbl.add_theme_font_size_override("font_size", 16)
		empty_lbl.add_theme_color_override("font_color", Color(0.75, 0.78, 0.88, 0.75))
		rows_box.add_child(empty_lbl)
		return

	var show_highlight: bool = (highlight_rank > 0 and active_mode == hi_mode)

	for i in range(entries.size()):
		var rank: int = i + 1
		var entry: Dictionary = entries[i]
		var col := Color(0.92, 0.94, 0.98, 0.95)
		if rank == 1:
			col = Color(1.0, 0.84, 0.28, 1.0)
		elif rank == 2:
			col = Color(0.45, 0.92, 0.90, 1.0)
		elif rank == 3:
			col = Color(1.0, 0.56, 0.48, 1.0)

		var name_str: String = String(entry["name"])
		if bool(entry.get("cleared", false)):
			name_str += " [CLEAR]"
		var lvl_str: String = "L%d" % int(entry["level"])
		var score_str: String = "%d" % int(entry["score"])
		var date_str: String = String(entry.get("date", ""))
		var row := _make_row("%d." % rank, name_str, lvl_str, score_str, date_str, col, 15)

		if show_highlight and rank == highlight_rank:
			var hi_panel := PanelContainer.new()
			var hi_style := StyleBoxFlat.new()
			hi_style.bg_color = Color(1.0, 0.84, 0.28, 0.16)
			hi_style.border_width_left = 1
			hi_style.border_width_top = 1
			hi_style.border_width_right = 1
			hi_style.border_width_bottom = 1
			hi_style.border_color = Color(1.0, 0.84, 0.28, 0.55)
			hi_style.corner_radius_top_left = 6
			hi_style.corner_radius_top_right = 6
			hi_style.corner_radius_bottom_right = 6
			hi_style.corner_radius_bottom_left = 6
			hi_style.content_margin_left = 6
			hi_style.content_margin_right = 6
			hi_style.content_margin_top = 2
			hi_style.content_margin_bottom = 2
			hi_panel.add_theme_stylebox_override("panel", hi_style)
			hi_panel.add_child(row)
			rows_box.add_child(hi_panel)
		else:
			rows_box.add_child(row)


static func _make_row(
	rank_text: String,
	name_text: String,
	lvl_text: String,
	score_text: String,
	date_text: String,
	color: Color,
	font_size: int
) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var r_lbl := Label.new()
	r_lbl.text = rank_text
	r_lbl.custom_minimum_size = Vector2(36, 0)
	r_lbl.add_theme_font_size_override("font_size", font_size)
	r_lbl.add_theme_color_override("font_color", color)
	row.add_child(r_lbl)

	var n_lbl := Label.new()
	n_lbl.text = name_text
	n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n_lbl.clip_text = true
	n_lbl.add_theme_font_size_override("font_size", font_size)
	n_lbl.add_theme_color_override("font_color", color)
	row.add_child(n_lbl)

	var l_lbl := Label.new()
	l_lbl.text = lvl_text
	l_lbl.custom_minimum_size = Vector2(48, 0)
	l_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l_lbl.add_theme_font_size_override("font_size", font_size)
	l_lbl.add_theme_color_override("font_color", color)
	row.add_child(l_lbl)

	var s_lbl := Label.new()
	s_lbl.text = score_text
	s_lbl.custom_minimum_size = Vector2(110, 0)
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	s_lbl.add_theme_font_size_override("font_size", font_size)
	s_lbl.add_theme_color_override("font_color", color)
	row.add_child(s_lbl)

	var d_lbl := Label.new()
	d_lbl.text = date_text
	d_lbl.custom_minimum_size = Vector2(105, 0)
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	d_lbl.add_theme_font_size_override("font_size", font_size - 1)
	d_lbl.add_theme_color_override("font_color", Color(color.r, color.g, color.b, color.a * 0.78))
	row.add_child(d_lbl)

	return row
