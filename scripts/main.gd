extends Control

const SPLASH_SCENE_PATH: String = "res://scenes/splash.tscn"

enum PauseView {
	MENU,
	SETTINGS,
	TRACKLIST,
	CONTROLS,
	DEBUG,
	SPIN_LAB,
}

@onready var pattern_bg: PatternBackground = $Background
@onready var throw_layer: Control = $ThrowLayer
@onready var board: Board = $CenterArea/Board
@onready var next_preview: NextPreview = $MainLayout/RightPanel/NextCard/NextMargin/NextVBox/NextPreview
@onready var petri_dish: PetriDish = $MainLayout/RightPanel/PetriDish
@onready var score_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/ScoreValue
@onready var high_score_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/HighScoreValue
@onready var level_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/LevelValue
@onready var virus_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/VirusValue
@onready var fever_bar: ProgressBar = $MainLayout/LeftPanel/FeverCard/FeverMargin/FeverVBox/FeverBar
@onready var fever_status: Label = $MainLayout/LeftPanel/FeverCard/FeverMargin/FeverVBox/FeverStatus
@onready var left_panel: VBoxContainer = $MainLayout/LeftPanel
@onready var right_panel: VBoxContainer = $MainLayout/RightPanel
@onready var lab_note_card: Control = $MainLayout/LeftPanel/LabNoteCard
@onready var micro_icon: MicroIcon = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/Header/MicroIcon
@onready var note_kicker: Label = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/Header/TitleVBox/Kicker
@onready var note_title: Label = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/Header/TitleVBox/NoteTitle
@onready var note_body: Label = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/NoteBody
@onready var note_science: Label = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/NoteScience
@onready var note_tip: Label = $MainLayout/LeftPanel/LabNoteCard/LabMargin/LabVBox/NoteTipHolder/NoteTip

@onready var overlay: ColorRect = $Overlay
@onready var clear_sparkle: ClearSparkle = $Overlay/ClearSparkle
@onready var pause_microscopy: PauseMicroscopy = $Overlay/PauseMicroscopy
@onready var overlay_title: Label = $Overlay/Center/Card/Margin/VBox/Title
@onready var overlay_subtitle: Label = $Overlay/Center/Card/Margin/VBox/Subtitle
@onready var level_row: HBoxContainer = $Overlay/Center/Card/Margin/VBox/LevelRow
@onready var level_spin: SpinBox = $Overlay/Center/Card/Margin/VBox/LevelRow/LevelSpin
@onready var primary_btn: Button = $Overlay/Center/Card/Margin/VBox/PrimaryButton
@onready var secondary_btn: Button = $Overlay/Center/Card/Margin/VBox/SecondaryButton

@onready var pause_menu_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/PauseMenuBox
@onready var resume_btn: Button = $Overlay/Center/Card/Margin/VBox/PauseMenuBox/ResumeButton
@onready var how_to_play_btn: Button = $Overlay/Center/Card/Margin/VBox/PauseMenuBox/HowToPlayButton
@onready var settings_btn: Button = $Overlay/Center/Card/Margin/VBox/PauseMenuBox/SettingsButton
@onready var debug_btn: Button = $Overlay/Center/Card/Margin/VBox/PauseMenuBox/DebugButton
@onready var main_menu_btn: Button = $Overlay/Center/Card/Margin/VBox/PauseMenuBox/MainMenuButton

@onready var settings_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/SettingsBox
@onready var music_toggle: CheckButton = $Overlay/Center/Card/Margin/VBox/SettingsBox/MusicToggle
@onready var tracklist_btn: Button = $Overlay/Center/Card/Margin/VBox/SettingsBox/TracklistButton
@onready var sfx_toggle: CheckButton = $Overlay/Center/Card/Margin/VBox/SettingsBox/SfxToggle
@onready var graphics_toggle: CheckButton = $Overlay/Center/Card/Margin/VBox/SettingsBox/GraphicsToggle
@onready var fullscreen_toggle: CheckButton = $Overlay/Center/Card/Margin/VBox/SettingsBox/FullscreenToggle
@onready var controls_btn: Button = $Overlay/Center/Card/Margin/VBox/SettingsBox/ControlsButton
@onready var settings_back_btn: Button = $Overlay/Center/Card/Margin/VBox/SettingsBox/SettingsBackButton
@onready var tracklist_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/TracklistBox
@onready var tracklist_scroll: ScrollContainer = $Overlay/Center/Card/Margin/VBox/TracklistBox/TracklistScroll
@onready var tracklist_items: VBoxContainer = $Overlay/Center/Card/Margin/VBox/TracklistBox/TracklistScroll/TracklistPad/TracklistItems
@onready var tracklist_all_on_btn: Button = $Overlay/Center/Card/Margin/VBox/TracklistBox/TracklistBulkRow/AllOnButton
@onready var tracklist_all_off_btn: Button = $Overlay/Center/Card/Margin/VBox/TracklistBox/TracklistBulkRow/AllOffButton
@onready var tracklist_back_btn: Button = $Overlay/Center/Card/Margin/VBox/TracklistBox/TracklistBackButton

@onready var controls_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/ControlsBox
@onready var controls_tabs: TabContainer = $Overlay/Center/Card/Margin/VBox/ControlsBox/ControlsTabs
@onready var controls_back_btn: Button = $Overlay/Center/Card/Margin/VBox/ControlsBox/ControlsBackButton

@onready var debug_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/DebugBox
@onready var debug_level_minus_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/DebugLevelRow/DebugLevelMinus
@onready var debug_level_label: Label = $Overlay/Center/Card/Margin/VBox/DebugBox/DebugLevelRow/DebugLevelLabel
@onready var debug_level_plus_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/DebugLevelRow/DebugLevelPlus
@onready var jump_level_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/DebugLevelRow/JumpLevelButton
@onready var next_level_debug_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/OutcomeRow/NextLevelDebugButton
@onready var win_mode_debug_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/OutcomeRow/WinModeDebugButton
@onready var game_over_debug_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/OutcomeRow/GameOverDebugButton
@onready var fever_0_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/FeverRow/Fever0Button
@onready var fever_25_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/FeverRow/Fever25Button
@onready var fever_50_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/FeverRow/Fever50Button
@onready var fever_75_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/FeverRow/Fever75Button
@onready var fever_100_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/FeverRow/Fever100Button
@onready var spin_lab_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/SpinLabButton
@onready var lock_all_modes_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/LockAllModesButton
@onready var screenshot_debug_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/ScreenshotButton
@onready var force_mobile_toggle: CheckButton = $Overlay/Center/Card/Margin/VBox/DebugBox/ForceMobileToggle
@onready var debug_back_btn: Button = $Overlay/Center/Card/Margin/VBox/DebugBox/DebugBackButton

@onready var spin_lab_box: VBoxContainer = $Overlay/Center/Card/Margin/VBox/SpinLabBox
@onready var overhang_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow1/OverhangBtn
@onready var walls_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow1/WallsBtn
@onready var chimney_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow2/ChimneyBtn
@onready var floor_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow2/FloorBtn
@onready var neck_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow3/NeckBtn
@onready var antibody_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/LabRow3/AntibodyBtn
@onready var spin_lab_back_btn: Button = $Overlay/Center/Card/Margin/VBox/SpinLabBox/SpinLabBackButton

var _blur_pass_h: ColorRect = null
var _blur_copy_h: BackBufferCopy = null
var _blur_copy_v: BackBufferCopy = null
var _clipboard_lifted: bool = false
var _clipboard_spacer: Control
var _petri_spacer: Control = null
var high_score: int = 0
var current_state: GameConstants.State = GameConstants.State.READY
var pause_view: PauseView = PauseView.MENU
var target_fever: float = 0.0
var displayed_fever: float = 0.0
var fever_fill_style: StyleBoxFlat
var fever_bg_style: StyleBoxFlat
var ui_time: float = 0.0
var last_bg_level: int = -1
var debug_selected_level: int = 1
var _toggle_on_tex: Texture2D
var _toggle_off_tex: Texture2D
var _blur_elapsed: float = 0.0
var _blur_base_radius: float = 9.0
var _track_toggles: Array[CheckButton] = []
var _track_title_labels: Array[Label] = []
var _level_flash_label: Label
var _level_flash_tween: Tween
var _mode_blink_tween: Tween
var _manual_overlay: ColorRect
var _manual_back_btn: Button
var _overlay_blur_mat: Material
var _touch_layer: Control
var _mini_player: MiniMusicPlayer


func _ready() -> void:
	var existing_fill: StyleBox = fever_bar.get_theme_stylebox("fill")
	if existing_fill is StyleBoxFlat:
		fever_fill_style = existing_fill.duplicate() as StyleBoxFlat
		fever_bar.add_theme_stylebox_override("fill", fever_fill_style)
	var existing_bg: StyleBox = fever_bar.get_theme_stylebox("background")
	if existing_bg is StyleBoxFlat:
		fever_bg_style = existing_bg.duplicate() as StyleBoxFlat
		fever_bar.add_theme_stylebox_override("background", fever_bg_style)
	_setup_separable_blur()
	_setup_level_flash()
	_apply_fever_visuals(0.0)
	_apply_mode_hud_label()

	# Style the clipboard margin tip with the real Caveat handwriting font in blue ballpoint ink.
	var caveat_font: Font = load("res://assets/fonts/Caveat.ttf")
	if caveat_font != null:
		var hand_font := FontVariation.new()
		hand_font.base_font = caveat_font
		hand_font.variation_opentype = {"wght": 600}
		note_tip.add_theme_font_override("font", hand_font)
	note_tip.add_theme_font_size_override("font_size", 18)
	note_tip.add_theme_color_override("font_color", Color(0.14, 0.28, 0.62, 0.92))
	note_tip.resized.connect(func() -> void: note_tip.pivot_offset = note_tip.size * 0.5)
	note_tip.pivot_offset = note_tip.size * 0.5
	note_tip.rotation = deg_to_rad(-2.5)

	board.stats_changed.connect(_on_stats_changed)
	board.next_capsule_changed.connect(_on_next_capsule_changed)
	board.state_changed.connect(_on_state_changed)
	board.strains_changed.connect(func(strains: Array[Dictionary]) -> void:
		petri_dish.set_strains(strains)
		var note: Dictionary = MicroFacts.get_note_for_level(board.level)
		var featured_slot: int = int(note.get("strain", 0)) % 3
		pause_microscopy.set_round_strains(strains, featured_slot)
	)
	board.strain_eradicated.connect(petri_dish.mark_eradicated)
	board.strain_resurrected.connect(petri_dish.mark_resurrected)
	board.next_antibody_changed.connect(next_preview.set_antibody)
	board.level_started.connect(_flash_level_banner)
	throw_layer.draw.connect(func() -> void: board.draw_thrown_capsule_on(throw_layer))

	primary_btn.pressed.connect(_on_primary_pressed)
	secondary_btn.pressed.connect(_on_secondary_pressed)

	# Pause menu wiring.
	resume_btn.pressed.connect(board.toggle_pause)
	how_to_play_btn.pressed.connect(_open_manual)
	settings_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.SETTINGS))
	main_menu_btn.pressed.connect(_on_main_menu_pressed)

	var manual_ui: Dictionary = GameConstants.create_manual_overlay(self, _close_manual)
	_manual_overlay = manual_ui["overlay"]
	_manual_back_btn = manual_ui["back_btn"]
	_manual_overlay.z_index = 100
	move_child(_manual_overlay, get_child_count() - 1)

	# Top-right music player (visible in Pause menu) + track-change toast
	_mini_player = MiniMusicPlayer.new()
	add_child(_mini_player)
	move_child(_mini_player, overlay.get_index() + 1)

	# Settings & Controls wiring.
	music_toggle.toggled.connect(_on_music_toggled)
	tracklist_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.TRACKLIST))
	tracklist_all_on_btn.pressed.connect(func() -> void: _set_all_tracks(true))
	tracklist_all_off_btn.pressed.connect(func() -> void: _set_all_tracks(false))
	tracklist_back_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.SETTINGS))
	_build_tracklist_ui()
	if MusicManager.has_signal("track_changed"):
		MusicManager.track_changed.connect(func(_track_name: String) -> void: _refresh_tracklist_highlight())
	sfx_toggle.toggled.connect(_on_sfx_toggled)
	graphics_toggle.toggled.connect(_on_graphics_toggled)
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	controls_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.CONTROLS))
	settings_back_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.MENU))
	controls_back_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.SETTINGS))

	# Debug menu is toggled via GameConstants.is_debug_menu_enabled().
	if GameConstants.is_debug_menu_enabled():
		debug_btn.visible = true
		debug_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.DEBUG))
		debug_level_minus_btn.pressed.connect(func() -> void: _step_debug_level(-1))
		debug_level_plus_btn.pressed.connect(func() -> void: _step_debug_level(1))
		jump_level_btn.pressed.connect(_on_debug_jump_level)
		# Explicit horizontal focus chain so Left/Right always move cleanly across DebugLevelRow.
		debug_level_minus_btn.focus_neighbor_right = debug_level_plus_btn.get_path()
		debug_level_minus_btn.focus_neighbor_left = jump_level_btn.get_path()
		debug_level_plus_btn.focus_neighbor_left = debug_level_minus_btn.get_path()
		debug_level_plus_btn.focus_neighbor_right = jump_level_btn.get_path()
		jump_level_btn.focus_neighbor_left = debug_level_plus_btn.get_path()
		jump_level_btn.focus_neighbor_right = debug_level_minus_btn.get_path()
		var fever_btns: Array[Button] = [fever_0_btn, fever_25_btn, fever_50_btn, fever_75_btn, fever_100_btn]
		for fi in range(fever_btns.size()):
			var b: Button = fever_btns[fi]
			b.focus_neighbor_left = fever_btns[(fi - 1 + fever_btns.size()) % fever_btns.size()].get_path()
			b.focus_neighbor_right = fever_btns[(fi + 1) % fever_btns.size()].get_path()
		var outcome_btns: Array[Button] = [next_level_debug_btn, win_mode_debug_btn, game_over_debug_btn]
		for oi in range(outcome_btns.size()):
			var ob: Button = outcome_btns[oi]
			ob.focus_neighbor_left = outcome_btns[(oi - 1 + outcome_btns.size()) % outcome_btns.size()].get_path()
			ob.focus_neighbor_right = outcome_btns[(oi + 1) % outcome_btns.size()].get_path()
		spin_lab_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.SPIN_LAB))
		win_mode_debug_btn.pressed.connect(_on_debug_win_mode)
		lock_all_modes_btn.pressed.connect(_on_lock_all_modes_pressed)
		screenshot_debug_btn.pressed.connect(func() -> void: _on_debug_take_screenshot(true))
		overhang_btn.pressed.connect(func() -> void: _launch_spin_case("overhang", "OVERHANG TUCK", "Rotate horizontal to vertical directly under the yellow shelf.", "Expect: tucks DOWN (0, 1) underneath instead of popping on top."))
		walls_btn.pressed.connect(func() -> void: _launch_spin_case("walls", "WALL KICKS", "Slide beside either pillar and rotate vertical to horizontal.", "Expect: kicks LEFT first, then RIGHT when space is open."))
		chimney_btn.pressed.connect(func() -> void: _launch_spin_case("chimney", "1-WIDE CHIMNEY", "Flip vertical and slide down the 1-wide chute in col 4.", "Expect: cannot flip horizontal inside the narrow chute."))
		floor_btn.pressed.connect(func() -> void: _launch_spin_case("floor", "FLOOR KICK", "Rotate horizontal to vertical while resting on row 15.", "Expect: down is blocked, so it kicks UP (0, -1) cleanly."))
		neck_btn.pressed.connect(func() -> void: _launch_spin_case("neck", "NECK ROTATION", "Rotate vertical in the neck. Red clears; non-match loses!", "Expect: instant Game Over if locked at row -1 with no clear."))
		antibody_btn.pressed.connect(func() -> void: _launch_spin_case("antibody", "ANTIBODY AIM", "Drop the 1x1 orb onto the 3-color cross or empty floor.", "Expect: priority is down, up, left, right. Floor = WHIFF!"))
		spin_lab_back_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.DEBUG))
		next_level_debug_btn.pressed.connect(_on_debug_next_level)
		fever_0_btn.pressed.connect(func() -> void: board.debug_set_fever(0.0))
		fever_25_btn.pressed.connect(func() -> void: board.debug_set_fever(25.0))
		fever_50_btn.pressed.connect(func() -> void: board.debug_set_fever(50.0))
		fever_75_btn.pressed.connect(func() -> void: board.debug_set_fever(75.0))
		fever_100_btn.pressed.connect(func() -> void: board.debug_set_fever(100.0))
		game_over_debug_btn.pressed.connect(board.debug_trigger_game_over)
		force_mobile_toggle.set_pressed_no_signal(GameConstants.debug_force_mobile)
		_style_toggle(force_mobile_toggle, "Force Mobile Controls", GameConstants.debug_force_mobile)
		force_mobile_toggle.toggled.connect(_on_force_mobile_toggled)
		var fps_toggle := CheckButton.new()
		fps_toggle.custom_minimum_size.y = 40.0
		fps_toggle.set_pressed_no_signal(GameConstants.show_fps)
		_style_toggle(fps_toggle, "Show FPS Meter", GameConstants.show_fps)
		fps_toggle.toggled.connect(func(pressed: bool) -> void:
			GameConstants.show_fps = pressed
			GameConstants.save_settings()
			DebugFps.set_enabled(pressed)
			_style_toggle(fps_toggle, "Show FPS Meter", pressed)
		)
		debug_box.add_child(fps_toggle)
		debug_box.move_child(fps_toggle, debug_back_btn.get_index())
		debug_back_btn.pressed.connect(func() -> void: _show_pause_view(PauseView.MENU))
	else:
		debug_btn.visible = false
		debug_box.visible = false

	var save_data: Dictionary = GameConstants.load_save()
	_apply_mode_hud_label()
	high_score = int(save_data["high_score"])
	high_score_value.text = "%d" % high_score
	music_toggle.set_pressed_no_signal(GameConstants.music_enabled)
	sfx_toggle.set_pressed_no_signal(GameConstants.sfx_enabled)
	graphics_toggle.set_pressed_no_signal(GameConstants.high_graphics)
	fullscreen_toggle.set_pressed_no_signal(GameConstants.fullscreen)
	_style_toggle(music_toggle, "Music", GameConstants.music_enabled)
	_style_toggle(sfx_toggle, "SFX", GameConstants.sfx_enabled)
	_style_toggle(graphics_toggle, "High Graphics", GameConstants.high_graphics)
	_style_toggle(fullscreen_toggle, "Fullscreen", GameConstants.fullscreen)
	_sync_blur_visibility()
	var sfx_bus: int = AudioServer.get_bus_index("SFX")
	if sfx_bus >= 0:
		AudioServer.set_bus_mute(sfx_bus, not GameConstants.sfx_enabled)
	MenuSfx.hook_buttons(self)
	# Setup touch pads AFTER MenuSfx.hook_buttons() so gameplay pads never trigger menu clicks.
	_setup_touch_controls()
	_apply_menu_button_sizing()
	_update_touch_visibility()
	MusicManager.play_gameplay_music()

	if GameConstants.pending_start_level > 0:
		var start_level: int = GameConstants.pending_start_level
		var start_score: int = GameConstants.pending_start_score
		GameConstants.pending_start_level = 0
		GameConstants.pending_start_score = 0
		level_spin.value = start_level
		board.start_new_game(start_level, false, start_score)
		GameConstants.save_progress(start_level, high_score, start_score)
	else:
		_on_state_changed(GameConstants.State.READY)


func _process(delta: float) -> void:
	ui_time += delta
	if current_state in [GameConstants.State.THROWING, GameConstants.State.FALLING, GameConstants.State.CLEARING, GameConstants.State.CASCADING]:
		GameConstants.run_elapsed_sec += delta
	var speed: float = 7.5 if target_fever > displayed_fever else 4.5
	displayed_fever = lerpf(displayed_fever, target_fever, clampf(delta * speed, 0.0, 1.0))
	if absf(target_fever - displayed_fever) < 0.05:
		displayed_fever = target_fever
	_apply_fever_visuals(displayed_fever)
	if current_state == GameConstants.State.THROWING:
		throw_layer.queue_redraw()
	if overlay.visible and _blur_pass_h != null:
		_blur_elapsed += delta
		var breathe_r: float = clampf(_blur_base_radius + sin(_blur_elapsed * 0.72) * 2.5, 4.0, 12.0)
		var h_mat: ShaderMaterial = _blur_pass_h.material as ShaderMaterial
		var ov_mat: ShaderMaterial = overlay.material as ShaderMaterial
		if h_mat != null:
			h_mat.set_shader_parameter("blur_radius", breathe_r)
		if ov_mat != null:
			ov_mat.set_shader_parameter("blur_radius", breathe_r)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not GameConstants.touch_detected:
		GameConstants.touch_detected = true
		_update_touch_visibility()
	if GameConstants.is_debug_menu_enabled() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		_on_debug_take_screenshot(false)
		get_viewport().set_input_as_handled()
		return
	if current_state != GameConstants.State.PAUSED:
		return
	if _manual_overlay != null and _manual_overlay.visible:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_close_manual()
			get_viewport().set_input_as_handled()
		return
	if pause_view == PauseView.CONTROLS:
		var prev_tab: bool = event.is_action_pressed("ui_left") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_LEFT_SHOULDER)
		var next_tab: bool = event.is_action_pressed("ui_right") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_RIGHT_SHOULDER)
		if prev_tab or next_tab:
			var count: int = controls_tabs.get_tab_count()
			var dir: int = 1 if next_tab else -1
			controls_tabs.current_tab = (controls_tabs.current_tab + dir + count) % count
			MenuSfx.play_hover()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_show_pause_view(PauseView.SETTINGS)
			get_viewport().set_input_as_handled()
	elif pause_view == PauseView.TRACKLIST:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_show_pause_view(PauseView.SETTINGS)
			get_viewport().set_input_as_handled()
	elif pause_view == PauseView.SETTINGS:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_show_pause_view(PauseView.MENU)
			get_viewport().set_input_as_handled()
	elif pause_view == PauseView.SPIN_LAB:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_show_pause_view(PauseView.DEBUG)
			get_viewport().set_input_as_handled()
	elif pause_view == PauseView.DEBUG:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			_show_pause_view(PauseView.MENU)
			get_viewport().set_input_as_handled()
	elif pause_view == PauseView.MENU:
		if event.is_action_pressed("ui_cancel"):
			MenuSfx.play_back()
			board.toggle_pause()
			get_viewport().set_input_as_handled()


func _on_stats_changed(score: int, level: int, viruses_left: int, fever: float, _chain: int) -> void:
	score_value.text = "%d" % score
	if score > high_score:
		high_score = score
		high_score_value.text = "%d" % high_score
		GameConstants.save_progress(level, high_score)
	level_value.text = "%d" % level
	if level != last_bg_level:
		last_bg_level = level
		pattern_bg.set_level(level)
		var note: Dictionary = MicroFacts.get_note_for_level(level)
		var strain_color: int = int(note.get("color", int(note.get("strain", 0)) % 3))
		var strain_shape: int = int(note.get("shape", 0))
		var strain_idx: int = clampi(int(note.get("strain", 0)), 0, Strains.ROSTER.size() - 1)
		var strain_variant: int = int(Strains.ROSTER[strain_idx].get("variant", 0))
		micro_icon.set_specimen(strain_shape, strain_color, strain_variant)
		note_kicker.text = "LAB NOTE  |  LVL %d" % level
		note_title.text = String(note["title"])
		note_title.add_theme_color_override("font_color", GameConstants.COLORS_DARK[strain_color])
		note_body.text = String(note["fact"])
		note_science.text = MicroFacts.get_science_for_level(level)
		note_tip.text = MicroFacts.get_tip_for_level(level, GameConstants.run_mode)
	virus_value.text = "%d" % viruses_left
	target_fever = clampf(fever, 0.0, 100.0)
	MusicManager.set_fever_intensity(target_fever / 100.0)
	_apply_mode_hud_label()


func _apply_fever_visuals(value: float) -> void:
	var col: Color = GameConstants.apply_fever_bar_visuals(fever_bar, value, ui_time, fever_bg_style, fever_fill_style)

	if value >= 75.0:
		fever_status.text = "BURNING UP! (2x Score)"
		fever_status.modulate = col.lerp(Color.WHITE, 0.15)
	elif value >= 50.0:
		fever_status.text = "FEVER PITCH! (2x Score)"
		fever_status.modulate = col
	elif value >= 20.0:
		fever_status.text = "Warming up..."
		fever_status.modulate = col
	else:
		fever_status.text = "Cool"
		fever_status.modulate = Color(0.65, 0.82, 0.96)


func _emit_touch_action(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _setup_touch_controls() -> void:
	_touch_layer = Control.new()
	_touch_layer.name = "TouchControls"
	_touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_touch_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_layer.visible = false
	add_child(_touch_layer)
	move_child(_touch_layer, overlay.get_index())

	var make_arrow_tex := func(dir: String) -> Texture2D:
		var pts: String
		match dir:
			"left": pts = "26,6 8,18 26,30"
			"right": pts = "10,6 28,18 10,30"
			"down": pts = "6,10 18,28 30,10"
			_: pts = "6,26 18,8 30,26"
		var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36" viewBox="0 0 36 36"><polygon points="%s" fill="#f4f8ff"/></svg>' % pts
		var dpi_tex := DPITexture.create_from_string(svg, 1.0)
		if dpi_tex != null:
			return dpi_tex
		var img := Image.new()
		img.load_svg_from_string(svg, 2.0)
		return ImageTexture.create_from_image(img)

	var make_pad := func(label: String, pos: Vector2, sz: Vector2, anchor_right: bool, action: String, accent: Color, fsize: int = 30, icon_dir: String = "") -> Button:
		var b := Button.new()
		b.text = label
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", fsize)
		if icon_dir != "":
			b.icon = make_arrow_tex.call(icon_dir)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if anchor_right else Control.PRESET_BOTTOM_LEFT)
		b.offset_left = pos.x
		b.offset_top = pos.y
		b.offset_right = pos.x + sz.x
		b.offset_bottom = pos.y + sz.y
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.07, 0.16, 0.68)
		sb.border_color = accent
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(999)
		sb.corner_detail = 24
		var pr := sb.duplicate() as StyleBoxFlat
		pr.bg_color = Color(accent.r, accent.g, accent.b, 0.38)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", pr)
		if action != "":
			b.button_down.connect(func() -> void: _emit_touch_action(action, true))
			b.button_up.connect(func() -> void: _emit_touch_action(action, false))
		_touch_layer.add_child(b)
		return b

	var cyan := Color(0.20, 0.86, 0.80, 0.78)
	var coral := Color(1.0, 0.34, 0.46, 0.82)
	var gold := Color(1.0, 0.82, 0.24, 0.82)
	# Large thumb-friendly D-pad with crisp SVG triangle arrow icons (bottom-left).
	make_pad.call("", Vector2(18, -264), Vector2(126, 126), false, "move_left", cyan, 32, "left")
	make_pad.call("", Vector2(282, -264), Vector2(126, 126), false, "move_right", cyan, 32, "right")
	make_pad.call("", Vector2(150, -138), Vector2(126, 126), false, "soft_drop", cyan, 32, "down")
	make_pad.call("", Vector2(150, -390), Vector2(126, 126), false, "hard_drop", gold, 32, "up")

	# Classic 45-degree B (CCW) / A (CW) mirroring Down/Right D-pad spacing.
	make_pad.call("B", Vector2(-282, -138), Vector2(126, 126), true, "rotate_ccw", coral, 36)
	make_pad.call("A", Vector2(-150, -264), Vector2(126, 126), true, "rotate_cw", coral, 36)
	var pause_touch: Button = make_pad.call("II", Vector2(-146, 20), Vector2(126, 126), true, "", cyan, 34)
	pause_touch.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_touch.offset_left = -146.0
	pause_touch.offset_top = 20.0
	pause_touch.offset_right = -20.0
	pause_touch.offset_bottom = 146.0
	pause_touch.pressed.connect(board.toggle_pause)


func _apply_menu_button_sizing() -> void:
	var is_mobile: bool = GameConstants.should_show_touch_controls()
	var btn_h: float = 58.0 if is_mobile else 46.0
	var font_sz: int = 19 if is_mobile else 17
	_resize_menu_buttons_recursive($Overlay/Center/Card/Margin/VBox, btn_h, font_sz)


func _resize_menu_buttons_recursive(node: Node, btn_h: float, font_sz: int) -> void:
	for child in node.get_children():
		if child is BaseButton:
			var b: BaseButton = child
			# Skip small inline chips inside multi-button debug/bulk rows.
			var p_name: String = node.name
			if not (p_name in ["DebugLevelRow", "FeverRow", "OutcomeRow", "TracklistBulkRow", "FlexTabBar"]):
				b.custom_minimum_size.y = btn_h
				if b is Button:
					(b as Button).add_theme_font_size_override("font_size", font_sz)
		elif child.get_child_count() > 0:
			_resize_menu_buttons_recursive(child, btn_h, font_sz)


func _update_touch_visibility() -> void:
	if _touch_layer == null:
		return
	var playing: bool = current_state in [
		GameConstants.State.THROWING,
		GameConstants.State.FALLING,
		GameConstants.State.CLEARING,
		GameConstants.State.CASCADING,
	]
	_touch_layer.visible = playing and GameConstants.should_show_touch_controls()


func _setup_level_flash() -> void:
	_level_flash_label = Label.new()
	_level_flash_label.name = "LevelFlashLabel"
	_level_flash_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_level_flash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_flash_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level_flash_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_flash_label.visible = false
	var thin_font: Font = load("res://assets/fonts/Poppins-Medium.ttf")
	if thin_font != null:
		_level_flash_label.add_theme_font_override("font", thin_font)
	_level_flash_label.add_theme_font_size_override("font_size", 52)
	_level_flash_label.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0, 1.0))
	_level_flash_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.08, 0.72))
	_level_flash_label.add_theme_constant_override("shadow_offset_x", 0)
	_level_flash_label.add_theme_constant_override("shadow_offset_y", 4)
	_level_flash_label.resized.connect(func() -> void:
		_level_flash_label.pivot_offset = _level_flash_label.size * 0.5
	)
	add_child(_level_flash_label)
	move_child(_level_flash_label, overlay.get_index())


func _flash_level_banner(lvl: int) -> void:
	if _level_flash_label == null:
		return
	if _level_flash_tween != null and _level_flash_tween.is_valid():
		_level_flash_tween.kill()
	_level_flash_label.text = "Level %d" % lvl
	_level_flash_label.visible = true
	_level_flash_label.pivot_offset = _level_flash_label.size * 0.5
	_level_flash_label.modulate = Color.WHITE
	_level_flash_label.scale = Vector2.ONE
	_level_flash_tween = create_tween()
	_level_flash_tween.tween_interval(0.50)
	_level_flash_tween.tween_callback(func() -> void: _level_flash_label.visible = false)
	_level_flash_tween.tween_interval(0.11)
	_level_flash_tween.tween_callback(func() -> void: _level_flash_label.visible = true)
	_level_flash_tween.tween_interval(0.13)
	_level_flash_tween.tween_callback(func() -> void: _level_flash_label.visible = false)
	if lvl == 1 and GameConstants.run_mode != GameConstants.RunMode.STANDARD:
		_blink_mode_hud_label()


func _ensure_mode_hud_row() -> Dictionary:
	var left: Node = get_node_or_null("MainLayout/LeftPanel")
	if left == null:
		return {}
	var existing_row: PanelContainer = left.get_node_or_null("SubTitleRow") as PanelContainer
	if existing_row != null:
		return {
			"row": existing_row,
			"icon": existing_row.get_node_or_null("HBox/ModeIcon") as TextureRect,
			"label": existing_row.get_node_or_null("HBox/SubTitle") as Label,
		}
	var sub: Label = left.get_node_or_null("SubTitle") as Label
	if sub == null:
		return {}
	var idx: int = sub.get_index()
	var row := PanelContainer.new()
	row.name = "SubTitleRow"
	var empty_sb := StyleBoxFlat.new()
	empty_sb.set_content_margin_all(0.0)
	empty_sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	empty_sb.border_color = Color(0.0, 0.0, 0.0, 0.0)
	row.add_theme_stylebox_override("panel", empty_sb)
	left.add_child(row)
	left.move_child(row, idx)

	var hbox := HBoxContainer.new()
	hbox.name = "HBox"
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	row.add_child(hbox)

	var icon := TextureRect.new()
	icon.name = "ModeIcon"
	icon.custom_minimum_size = Vector2(15, 15)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(icon)

	sub.reparent(hbox)
	return {"row": row, "icon": icon, "label": sub}


func _blink_mode_hud_label() -> void:
	var parts: Dictionary = _ensure_mode_hud_row()
	var row: PanelContainer = parts.get("row") as PanelContainer
	if row == null:
		return
	if _mode_blink_tween != null and _mode_blink_tween.is_valid():
		_mode_blink_tween.kill()
	row.modulate = Color.WHITE
	var pill_style := StyleBoxFlat.new()
	pill_style.set_corner_radius_all(999)
	pill_style.set_border_width_all(2)
	pill_style.set_content_margin_all(0.0)
	pill_style.expand_margin_top = 5.0
	pill_style.expand_margin_bottom = 5.0
	pill_style.bg_color = Color(0.95, 0.78, 0.22, 0.0)
	pill_style.border_color = Color(0.98, 0.86, 0.35, 0.0)
	row.add_theme_stylebox_override("panel", pill_style)
	_mode_blink_tween = create_tween()
	_mode_blink_tween.tween_interval(1.8)
	for _i in range(6):
		_mode_blink_tween.tween_property(row, "modulate", Color(1.30, 1.22, 0.85, 1.0), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_mode_blink_tween.parallel().tween_property(pill_style, "bg_color", Color(0.95, 0.78, 0.22, 0.16), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_mode_blink_tween.parallel().tween_property(pill_style, "border_color", Color(0.98, 0.86, 0.35, 0.92), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_mode_blink_tween.tween_property(row, "modulate", Color.WHITE, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_mode_blink_tween.parallel().tween_property(pill_style, "bg_color", Color(0.95, 0.78, 0.22, 0.03), 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_mode_blink_tween.parallel().tween_property(pill_style, "border_color", Color(0.98, 0.86, 0.35, 0.15), 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mode_blink_tween.tween_property(pill_style, "bg_color", Color(0.95, 0.78, 0.22, 0.0), 0.35).set_trans(Tween.TRANS_SINE)
	_mode_blink_tween.parallel().tween_property(pill_style, "border_color", Color(0.98, 0.86, 0.35, 0.0), 0.35).set_trans(Tween.TRANS_SINE)
	_mode_blink_tween.tween_callback(func() -> void:
		var rest := StyleBoxFlat.new()
		rest.set_content_margin_all(0.0)
		rest.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		rest.border_color = Color(0.0, 0.0, 0.0, 0.0)
		row.add_theme_stylebox_override("panel", rest)
	)


func _open_manual() -> void:
	if _manual_overlay == null:
		return
	lab_note_card.visible = false
	petri_dish.visible = false
	_manual_overlay.visible = true
	if _manual_back_btn != null:
		_manual_back_btn.grab_focus()


func _close_manual() -> void:
	if _manual_overlay == null:
		return
	_manual_overlay.visible = false
	lab_note_card.visible = true
	petri_dish.visible = true
	how_to_play_btn.grab_focus()


func _on_next_capsule_changed(color_a: int, color_b: int, color_c: int = 0) -> void:
	next_preview.set_capsule(color_a, color_b, color_c)


func _lift_to_overlay(ctrl: Control, home_parent: Control, lifted: bool, spacer: Control, fallback_idx: int) -> Control:
	if lifted:
		var g_rect: Rect2 = ctrl.get_global_rect()
		var slot_idx: int = ctrl.get_index()
		var sp := Control.new()
		sp.custom_minimum_size = g_rect.size
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		home_parent.add_child(sp)
		home_parent.move_child(sp, slot_idx)

		ctrl.reparent(overlay, false)
		overlay.move_child(ctrl, 0)
		ctrl.top_level = true
		ctrl.global_position = g_rect.position
		ctrl.size = g_rect.size
		return sp
	else:
		var restore_idx: int = mini(fallback_idx, home_parent.get_child_count())
		if spacer != null and is_instance_valid(spacer):
			restore_idx = spacer.get_index()
			spacer.queue_free()
		ctrl.top_level = false
		ctrl.reparent(home_parent, false)
		home_parent.move_child(ctrl, restore_idx)
		return null


func _set_clipboard_lifted(lifted: bool) -> void:
	if lifted == _clipboard_lifted:
		return
	_clipboard_lifted = lifted
	_clipboard_spacer = _lift_to_overlay(lab_note_card, left_panel, lifted, _clipboard_spacer, 3)
	_petri_spacer = _lift_to_overlay(petri_dish, right_panel, lifted, _petri_spacer, 2)


func _on_state_changed(new_state: GameConstants.State) -> void:
	current_state = new_state
	if new_state == GameConstants.State.GAME_OVER:
		var remaining: Array[Dictionary] = []
		for s in board.active_strains:
			var c_idx: int = int(s["color_idx"])
			if c_idx >= 0 and c_idx < board.eradicated_colors.size() and not board.eradicated_colors[c_idx]:
				remaining.append(s)
		if remaining.is_empty():
			remaining = board.active_strains
		pause_microscopy.set_round_strains(remaining, 0)
	var overlay_active: bool = (new_state == GameConstants.State.PAUSED or new_state == GameConstants.State.GAME_OVER)
	pause_microscopy.set_active(overlay_active, new_state == GameConstants.State.GAME_OVER)
	_update_touch_visibility()
	throw_layer.queue_redraw()
	clear_sparkle.set_active(new_state == GameConstants.State.STAGE_CLEAR)
	_set_clipboard_lifted(new_state == GameConstants.State.PAUSED or new_state == GameConstants.State.STAGE_CLEAR)
	if new_state == GameConstants.State.STAGE_CLEAR:
		MusicManager.play_stage_clear_interstitial()
	elif new_state == GameConstants.State.GAME_OVER:
		MusicManager.play_game_over_interstitial()
	elif new_state in [GameConstants.State.THROWING, GameConstants.State.FALLING]:
		MusicManager.play_gameplay_music()
	pause_menu_box.visible = false
	settings_box.visible = false
	controls_box.visible = false
	debug_box.visible = false
	spin_lab_box.visible = false

	match new_state:
		GameConstants.State.READY:
			overlay.visible = true
			overlay_title.remove_theme_color_override("font_color")
			overlay_title.text = "FEVER PITCH"
			if GameConstants.run_mode == GameConstants.RunMode.CLUSTER_PURGE:
				overlay_subtitle.text = "Match any 4+ connected cluster to clear the bottle."
			elif GameConstants.run_mode == GameConstants.RunMode.RISING_CULTURE:
				overlay_subtitle.text = "Match 4+ in a row before the rising tide overflows!"
			elif GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
				overlay_subtitle.text = "Pack 3-cell L-capsules to clear 4+ in a row!"
			elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_OVERDOSE:
				overlay_subtitle.text = "6 strains & denser bottles; charge Antibody Orbs 2x faster!"
			elif GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP:
				overlay_subtitle.text = "Rotating a capsule also cycles its colors!"
			elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE:
				overlay_subtitle.text = "Armored, dividing & Antibody-immune strains!"
			else:
				overlay_subtitle.text = "Match 4+ capsules & viruses in a row to clear the bottle."
			level_row.visible = false
			primary_btn.visible = true
			primary_btn.text = "PLAY"
			secondary_btn.visible = false
			primary_btn.grab_focus()
		GameConstants.State.PAUSED:
			overlay.visible = true
			overlay_title.remove_theme_color_override("font_color")
			level_row.visible = false
			primary_btn.visible = false
			secondary_btn.visible = false
			_show_pause_view(PauseView.MENU)
		GameConstants.State.STAGE_CLEAR:
			var beat_game: bool = (board.level >= GameConstants.get_max_level())
			if beat_game:
				GameConstants.last_victory_mode = GameConstants.run_mode
				GameConstants.clear_active_run(high_score)
				GameConstants.mark_game_cleared()
				GameConstants.last_victory_score = board.score
				GameConstants.last_victory_best = high_score
				get_tree().change_scene_to_file("res://scenes/victory.tscn")
			else:
				GameConstants.save_progress(mini(GameConstants.get_max_level(), board.level + 1), high_score, board.score)
				overlay.visible = true
				overlay_title.remove_theme_color_override("font_color")
				overlay_title.text = MicroFacts.get_clear_title(board.level)
				overlay_subtitle.text = "Level %d cleared! Score: %d" % [board.level, board.score]
				level_row.visible = false
				primary_btn.visible = true
				primary_btn.text = "NEXT LEVEL"
				secondary_btn.visible = true
				secondary_btn.text = "REPLAY"
				primary_btn.grab_focus()
		GameConstants.State.GAME_OVER:
			overlay.visible = true
			overlay_title.remove_theme_color_override("font_color")
			overlay_title.text = "OVERFLOW!"
			overlay_subtitle.text = "Level %d overflowed! Try again." % board.level
			level_row.visible = false
			primary_btn.visible = true
			primary_btn.text = "TRY AGAIN"
			secondary_btn.visible = (board.debug_spin_case == "")
			secondary_btn.text = "MAIN MENU"
			primary_btn.grab_focus()
		_:
			overlay.visible = false


func _show_pause_view(view: PauseView) -> void:
	if (view == PauseView.DEBUG or view == PauseView.SPIN_LAB) and not GameConstants.is_debug_menu_enabled():
		view = PauseView.MENU
	pause_view = view

	pause_menu_box.visible = (view == PauseView.MENU)
	settings_box.visible = (view == PauseView.SETTINGS)
	tracklist_box.visible = (view == PauseView.TRACKLIST)
	controls_box.visible = (view == PauseView.CONTROLS)
	debug_box.visible = (view == PauseView.DEBUG and GameConstants.is_debug_menu_enabled())
	spin_lab_box.visible = (view == PauseView.SPIN_LAB and GameConstants.is_debug_menu_enabled())

	overlay_subtitle.visible = (view != PauseView.TRACKLIST)
	match view:
		PauseView.MENU:
			overlay_title.text = "PAUSED"
			overlay_subtitle.text = "Take a breather."
			if _mini_player != null:
				var mp_target: NodePath = _mini_player.get_focus_target().get_path()
				for pbtn in [resume_btn, how_to_play_btn, settings_btn, debug_btn, main_menu_btn]:
					pbtn.focus_neighbor_right = mp_target
				_mini_player.set_return_focus(resume_btn)
			resume_btn.grab_focus()
		PauseView.SETTINGS:
			overlay_title.text = "SETTINGS"
			overlay_subtitle.text = "Saved automatically."
			if _mini_player != null:
				var mp_target: NodePath = _mini_player.get_focus_target().get_path()
				for sbtn in [music_toggle, tracklist_btn, sfx_toggle, graphics_toggle, fullscreen_toggle, controls_btn, settings_back_btn]:
					sbtn.focus_neighbor_right = mp_target
				_mini_player.set_return_focus(music_toggle)
			music_toggle.grab_focus()
		PauseView.TRACKLIST:
			overlay_title.text = "TRACKLIST"
			_refresh_tracklist_highlight()
			if tracklist_scroll != null:
				tracklist_scroll.scroll_vertical = 0
			if not _track_toggles.is_empty():
				if _mini_player != null:
					var mp_target: NodePath = _mini_player.get_focus_target().get_path()
					for tbtn in _track_toggles:
						tbtn.focus_neighbor_right = mp_target
					tracklist_all_off_btn.focus_neighbor_right = mp_target
					tracklist_back_btn.focus_neighbor_right = mp_target
					_mini_player.set_return_focus(_track_toggles[0])
				_track_toggles[0].grab_focus()
			else:
				tracklist_back_btn.grab_focus()
		PauseView.CONTROLS:
			overlay_title.text = "CONTROLS"
			overlay_subtitle.text = "Keyboard & gamepad bindings."
			controls_tabs.current_tab = 0
			controls_back_btn.grab_focus()
		PauseView.DEBUG:
			overlay_title.text = "DEBUG"
			overlay_subtitle.text = "QA tools (enabled for testing)."
			debug_selected_level = board.level
			debug_level_label.text = "Level %d" % debug_selected_level
			lock_all_modes_btn.disabled = (GameConstants.unlocked_modes <= 1 and not GameConstants.cleared_game)
			lock_all_modes_btn.text = "Lock Modes & Clear Progress" if not lock_all_modes_btn.disabled else "Modes Locked (Mode 1 Only)"
			debug_level_plus_btn.grab_focus()
		PauseView.SPIN_LAB:
			overlay_title.text = "SPIN LAB"
			overlay_subtitle.text = "Slow fall (1.8s/row) test cases."
			overhang_btn.grab_focus()


func _step_debug_level(delta_lvl: int) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	debug_selected_level = clampi(debug_selected_level + delta_lvl, 1, 20)
	debug_level_label.text = "Level %d" % debug_selected_level


func _on_debug_jump_level() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	board.start_new_game(debug_selected_level)
	GameConstants.save_progress(board.level, high_score)


func _launch_spin_case(case_id: String, qa_title: String, qa_body: String, qa_tip: String) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	board.debug_load_spin_case(case_id)
	note_kicker.text = "QA TEST  |  SLOW FALL"
	note_title.text = qa_title
	note_title.add_theme_color_override("font_color", Color(0.55, 0.14, 0.22, 1.0))
	note_body.text = qa_body
	note_science.text = "Slow fall mode active (1.8s/row)."
	note_tip.text = qa_tip


func _on_debug_next_level() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	board.debug_clear_all_viruses()


func _on_debug_take_screenshot(hide_overlay: bool) -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	var was_paused: bool = (overlay != null and overlay.visible)
	if hide_overlay and was_paused:
		overlay.visible = false
		_sync_blur_visibility()
	await get_tree().process_frame
	await get_tree().process_frame
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		if img.get_width() < 1920 or img.get_height() < 1080:
			img.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
		var out_dir: String = ProjectSettings.globalize_path("res://marketing/screenshots")
		DirAccess.make_dir_recursive_absolute(out_dir)
		var ts: String = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
		var lvl: int = board.level if board != null else 0
		var fname: String = "screenshot_level%02d_%s.png" % [lvl, ts]
		var out_path: String = out_dir.path_join(fname)
		var err: Error = img.save_png(out_path)
		if err == OK:
			print("Saved 1080p screenshot: %s" % out_path)
		else:
			push_warning("Failed to save screenshot (%d): %s" % [err, out_path])
	if hide_overlay and was_paused and current_state == GameConstants.State.PAUSED:
		overlay.visible = true
		_sync_blur_visibility()


func _on_debug_win_mode() -> void:
	if not GameConstants.is_debug_menu_enabled():
		return
	board.level = GameConstants.get_max_level()
	GameConstants.last_victory_mode = GameConstants.run_mode
	GameConstants.clear_active_run(high_score)
	GameConstants.mark_game_cleared()
	GameConstants.last_victory_score = board.score
	GameConstants.last_victory_best = high_score
	get_tree().change_scene_to_file("res://scenes/victory.tscn")


func _apply_mode_hud_label() -> void:
	var parts: Dictionary = _ensure_mode_hud_row()
	var sub: Label = parts.get("label") as Label
	if sub == null:
		return
	var icon: TextureRect = parts.get("icon") as TextureRect
	if icon != null:
		icon.texture = GameConstants.get_mode_icon_texture(GameConstants.run_mode)
		icon.visible = (icon.texture != null)
	if GameConstants.run_mode == GameConstants.RunMode.CLUSTER_PURGE:
		sub.text = "Cluster Purge: Any 4+ cluster clears"
		sub.add_theme_color_override("font_color", Color(1.0, 0.84, 0.42, 0.95))
	elif GameConstants.run_mode == GameConstants.RunMode.RISING_CULTURE:
		if board != null and board.drops_until_rise <= 1:
			sub.text = "Rising Culture: SURGE NEXT!"
			sub.add_theme_color_override("font_color", Color(1.0, 0.44, 0.50, 0.98))
		else:
			var left_drops: int = board.drops_until_rise if board != null else 10
			sub.text = "Rising Culture: Tide in %d" % left_drops
			sub.add_theme_color_override("font_color", Color(0.68, 0.94, 0.92, 0.9))
	elif GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		sub.text = "Tri-Capsules: 3-cell L-capsules"
		sub.add_theme_color_override("font_color", Color(0.68, 0.94, 0.92, 0.9))
	elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_OVERDOSE:
		sub.text = "Antibody Overdose: 6 strains, 2x Antibody"
		sub.add_theme_color_override("font_color", Color(1.0, 0.84, 0.42, 0.95))
	elif GameConstants.run_mode == GameConstants.RunMode.STRAIN_SWAP:
		sub.text = "Strain Swap: Rotating cycles colors"
		sub.add_theme_color_override("font_color", Color(0.78, 0.64, 1.0, 0.95))
	elif GameConstants.run_mode == GameConstants.RunMode.ANTIBODY_RESISTANCE:
		sub.text = "Antibody Resistance: Armor, Divide, Immune"
		sub.add_theme_color_override("font_color", Color(1.0, 0.55, 0.40, 0.95))
	else:
		sub.text = "Standard: Clear 4+ in a row"
		sub.add_theme_color_override("font_color", Color(0.68, 0.94, 0.92, 0.9))


func _setup_separable_blur() -> void:
	var ov_mat: ShaderMaterial = overlay.material as ShaderMaterial
	if ov_mat == null or ov_mat.shader == null:
		return
	var base_r: Variant = ov_mat.get_shader_parameter("blur_radius")
	if base_r != null:
		_blur_base_radius = float(base_r)
	var idx: int = overlay.get_index()

	# Horizontal pass copies everything behind Overlay and blurs left-right (no tint yet).
	_blur_copy_h = BackBufferCopy.new()
	_blur_copy_h.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_blur_copy_h)
	move_child(_blur_copy_h, idx)

	_blur_pass_h = ColorRect.new()
	_blur_pass_h.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blur_pass_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blur_pass_h.color = Color(1.0, 1.0, 1.0, 1.0)
	var h_mat := ShaderMaterial.new()
	h_mat.shader = ov_mat.shader
	h_mat.set_shader_parameter("direction", Vector2(1.0, 0.0))
	h_mat.set_shader_parameter("blur_radius", _blur_base_radius)
	h_mat.set_shader_parameter("tint_amount", 0.0)
	_blur_pass_h.material = h_mat
	add_child(_blur_pass_h)
	move_child(_blur_pass_h, idx + 1)

	# Second copy feeds the horizontally blurred buffer into Overlay's vertical pass + tint.
	_blur_copy_v = BackBufferCopy.new()
	_blur_copy_v.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_blur_copy_v)
	move_child(_blur_copy_v, idx + 2)

	ov_mat.set_shader_parameter("direction", Vector2(0.0, 1.0))
	ov_mat.set_shader_parameter("tint_amount", 1.0)
	_overlay_blur_mat = ov_mat

	overlay.visibility_changed.connect(_sync_blur_visibility)
	_sync_blur_visibility()


func _sync_blur_visibility() -> void:
	var use_blur: bool = overlay.visible and GameConstants.high_graphics
	if _blur_copy_h != null:
		_blur_copy_h.visible = use_blur
	if _blur_pass_h != null:
		_blur_pass_h.visible = use_blur
	if _blur_copy_v != null:
		_blur_copy_v.visible = use_blur
	if _overlay_blur_mat != null:
		overlay.material = _overlay_blur_mat if GameConstants.high_graphics else null
	overlay.color = Color(0.05, 0.04, 0.11, 0.84) if not GameConstants.high_graphics else Color(1.0, 1.0, 1.0, 1.0)


func _make_toggle_texture(is_on: bool) -> Texture2D:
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


func _style_toggle(btn: CheckButton, label_text: String, enabled: bool, flat_row: bool = false) -> void:
	if _toggle_on_tex == null:
		_toggle_on_tex = _make_toggle_texture(true)
		_toggle_off_tex = _make_toggle_texture(false)

	btn.text = label_text
	btn.add_theme_icon_override("checked", _toggle_on_tex)
	btn.add_theme_icon_override("unchecked", _toggle_off_tex)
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


func _build_tracklist_ui() -> void:
	for child in tracklist_items.get_children():
		child.queue_free()
	_track_toggles.clear()
	_track_title_labels.clear()
	var scroll: ScrollContainer = tracklist_scroll
	if scroll != null:
		scroll.custom_minimum_size = Vector2(440, 274)
		scroll.follow_focus = true
		_style_tracklist_scroll(scroll)
	for i in range(MusicManager.TRACKS.size()):
		var track_name: String = String(MusicManager.TRACKS[i]["name"])
		var track_desc: String = String(MusicManager.TRACKS[i].get("desc", ""))
		var btn := CheckButton.new()
		btn.custom_minimum_size = Vector2(0, 64 if not track_desc.is_empty() else 46)
		btn.tooltip_text = track_desc
		var is_on: bool = GameConstants.enabled_bgm_tracks[i]
		btn.set_pressed_no_signal(is_on)
		_style_toggle(btn, "", is_on, true)
		btn.toggled.connect(func(enabled: bool) -> void: _on_track_toggled(i, btn, track_name, enabled))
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
		_track_title_labels.append(title_lbl)

		if not track_desc.is_empty():
			var desc_lbl := Label.new()
			desc_lbl.text = track_desc
			desc_lbl.clip_text = true
			desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			desc_lbl.add_theme_font_size_override("font_size", 11)
			desc_lbl.add_theme_color_override("font_color", Color(0.66, 0.74, 0.86, 0.88))
			text_vbox.add_child(desc_lbl)

		tracklist_items.add_child(btn)
		_track_toggles.append(btn)

	# Wire explicit vertical focus neighbors so gamepad navigation scrolls through all 20 tracks
	# instead of jumping to Back at the bottom of the visible viewport.
	if not _track_toggles.is_empty():
		var count: int = _track_toggles.size()
		for i in range(count):
			var cur: CheckButton = _track_toggles[i]
			cur.focus_neighbor_top = _track_toggles[i - 1].get_path() if i > 0 else cur.get_path()
			cur.focus_neighbor_bottom = _track_toggles[i + 1].get_path() if i < count - 1 else tracklist_all_on_btn.get_path()
		tracklist_all_on_btn.focus_neighbor_top = _track_toggles[count - 1].get_path()
		tracklist_all_off_btn.focus_neighbor_top = _track_toggles[count - 1].get_path()
		tracklist_all_on_btn.focus_neighbor_right = tracklist_all_off_btn.get_path()
		tracklist_all_off_btn.focus_neighbor_left = tracklist_all_on_btn.get_path()
		tracklist_all_on_btn.focus_neighbor_bottom = tracklist_back_btn.get_path()
		tracklist_all_off_btn.focus_neighbor_bottom = tracklist_back_btn.get_path()
		tracklist_back_btn.focus_neighbor_top = tracklist_all_on_btn.get_path()
		tracklist_back_btn.focus_neighbor_bottom = tracklist_back_btn.get_path()


func _style_tracklist_scroll(scroll: ScrollContainer) -> void:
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


func _set_all_tracks(enabled: bool) -> void:
	MusicManager.set_all_tracks_enabled(enabled)
	for i in range(_track_toggles.size()):
		var btn: CheckButton = _track_toggles[i]
		btn.set_pressed_no_signal(enabled)
		_style_toggle(btn, "", enabled, true)
	_refresh_tracklist_highlight()


func _on_track_toggled(idx: int, btn: CheckButton, _track_name: String, enabled: bool) -> void:
	MusicManager.on_track_toggled(idx, enabled)
	_style_toggle(btn, "", enabled, true)
	_refresh_tracklist_highlight()


func _refresh_tracklist_highlight() -> void:
	var current_name: String = MusicManager.get_current_track_name()
	var bold_font: Font = ResourceLoader.load("res://assets/fonts/Poppins-Bold.ttf") as Font
	for i in range(_track_title_labels.size()):
		if i >= MusicManager.TRACKS.size():
			break
		var lbl: Label = _track_title_labels[i]
		var is_current: bool = String(MusicManager.TRACKS[i]["name"]) == current_name and not current_name.is_empty()
		if is_current:
			lbl.add_theme_color_override("font_color", Color(0.28, 0.90, 0.56))
			if bold_font != null:
				lbl.add_theme_font_override("font", bold_font)
		else:
			lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
			lbl.remove_theme_font_override("font")


func _on_graphics_toggled(enabled: bool) -> void:
	GameConstants.high_graphics = enabled
	_style_toggle(graphics_toggle, "High Graphics", enabled)
	_sync_blur_visibility()
	GameConstants.save_settings()


func _on_fullscreen_toggled(enabled: bool) -> void:
	GameConstants.fullscreen = enabled
	_style_toggle(fullscreen_toggle, "Fullscreen", enabled)
	GameConstants.apply_fullscreen()
	GameConstants.save_settings()


func _on_music_toggled(enabled: bool) -> void:
	GameConstants.music_enabled = enabled
	_style_toggle(music_toggle, "Music", enabled)
	var bus_idx: int = AudioServer.get_bus_index("Music")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, not enabled)
	GameConstants.save_settings()


func _on_sfx_toggled(enabled: bool) -> void:
	GameConstants.sfx_enabled = enabled
	_style_toggle(sfx_toggle, "SFX", enabled)
	var bus_idx: int = AudioServer.get_bus_index("SFX")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, not enabled)
	GameConstants.save_settings()


func _on_force_mobile_toggled(enabled: bool) -> void:
	GameConstants.debug_force_mobile = enabled
	_style_toggle(force_mobile_toggle, "Force Mobile Controls", enabled)
	_apply_menu_button_sizing()
	_update_touch_visibility()


func _on_lock_all_modes_pressed() -> void:
	GameConstants.lock_all_modes()
	lock_all_modes_btn.text = "Modes Locked & Progress Cleared"
	lock_all_modes_btn.disabled = true
	_apply_mode_hud_label()


func _on_main_menu_pressed() -> void:
	GameConstants.save_progress(board.level, high_score, board.level_start_score)
	get_tree().change_scene_to_file(SPLASH_SCENE_PATH)


func _on_primary_pressed() -> void:
	if current_state in [GameConstants.State.GAME_OVER, GameConstants.State.STAGE_CLEAR] and board.debug_spin_case != "":
		board.debug_load_spin_case(board.debug_spin_case)
		return
	match current_state:
		GameConstants.State.READY:
			board.start_new_game(1)
		GameConstants.State.GAME_OVER:
			board.start_new_game(board.level, true, board.level_start_score)
		GameConstants.State.PAUSED:
			board.toggle_pause()
		GameConstants.State.STAGE_CLEAR:
			if board.level >= GameConstants.get_max_level():
				board.start_new_game(1)
			else:
				board.start_next_level()


func _on_secondary_pressed() -> void:
	if current_state in [GameConstants.State.PAUSED, GameConstants.State.STAGE_CLEAR] and board.debug_spin_case != "":
		board.debug_load_spin_case(board.debug_spin_case)
		return
	match current_state:
		GameConstants.State.PAUSED:
			board.start_new_game(board.level, true, board.level_start_score)
		GameConstants.State.GAME_OVER:
			_on_main_menu_pressed()
		GameConstants.State.STAGE_CLEAR:
			if board.level >= GameConstants.get_max_level():
				get_tree().change_scene_to_file("res://scenes/splash.tscn")
			else:
				board.start_new_game(board.level, true, board.level_start_score)
