extends Control

@onready var board: Board = $CenterArea/Board
@onready var next_preview: NextPreview = $MainLayout/RightPanel/NextCard/NextMargin/NextVBox/NextPreview
@onready var score_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/ScoreValue
@onready var high_score_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/HighScoreValue
@onready var level_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/LevelValue
@onready var virus_value: Label = $MainLayout/RightPanel/StatsCard/StatsMargin/StatsVBox/VirusValue
@onready var fever_bar: ProgressBar = $MainLayout/LeftPanel/FeverCard/FeverMargin/FeverVBox/FeverBar
@onready var fever_status: Label = $MainLayout/LeftPanel/FeverCard/FeverMargin/FeverVBox/FeverStatus

@onready var overlay: ColorRect = $Overlay
@onready var overlay_title: Label = $Overlay/Center/Card/Margin/VBox/Title
@onready var overlay_subtitle: Label = $Overlay/Center/Card/Margin/VBox/Subtitle
@onready var level_row: HBoxContainer = $Overlay/Center/Card/Margin/VBox/LevelRow
@onready var level_spin: SpinBox = $Overlay/Center/Card/Margin/VBox/LevelRow/LevelSpin
@onready var primary_btn: Button = $Overlay/Center/Card/Margin/VBox/PrimaryButton
@onready var secondary_btn: Button = $Overlay/Center/Card/Margin/VBox/SecondaryButton

@onready var pause_btn: Button = $MainLayout/RightPanel/ButtonsRow/PauseButton
@onready var restart_btn: Button = $MainLayout/RightPanel/ButtonsRow/RestartButton

var high_score: int = 0
var current_state: GameConstants.State = GameConstants.State.READY


func _ready() -> void:
	board.stats_changed.connect(_on_stats_changed)
	board.next_capsule_changed.connect(_on_next_capsule_changed)
	board.state_changed.connect(_on_state_changed)

	primary_btn.pressed.connect(_on_primary_pressed)
	secondary_btn.pressed.connect(_on_secondary_pressed)
	pause_btn.pressed.connect(board.toggle_pause)
	restart_btn.pressed.connect(func() -> void: board.start_new_game(int(level_spin.value)))

	var save_data: Dictionary = GameConstants.load_save()
	high_score = int(save_data["high_score"])
	high_score_value.text = "%d" % high_score

	if GameConstants.pending_start_level > 0:
		var start_level: int = GameConstants.pending_start_level
		GameConstants.pending_start_level = 0
		level_spin.value = start_level
		board.start_new_game(start_level)
		GameConstants.save_progress(start_level, high_score)
	else:
		_on_state_changed(GameConstants.State.READY)


func _on_stats_changed(score: int, level: int, viruses_left: int, fever: float, _chain: int) -> void:
	score_value.text = "%d" % score
	if score > high_score:
		high_score = score
		high_score_value.text = "%d" % high_score
		GameConstants.save_progress(level, high_score)
	level_value.text = "%d" % level
	virus_value.text = "%d" % viruses_left
	fever_bar.value = fever

	if fever >= 75.0:
		fever_status.text = "BURNING UP!"
		fever_status.modulate = Color(1.0, 0.35, 0.35)
	elif fever >= 50.0:
		fever_status.text = "FEVER PITCH! (+Speed)"
		fever_status.modulate = Color(1.0, 0.68, 0.25)
	elif fever >= 20.0:
		fever_status.text = "Warming up..."
		fever_status.modulate = Color(1.0, 0.88, 0.55)
	else:
		fever_status.text = "Cool"
		fever_status.modulate = Color(0.65, 0.82, 0.96)


func _on_next_capsule_changed(color_a: int, color_b: int) -> void:
	next_preview.set_capsule(color_a, color_b)


func _on_state_changed(new_state: GameConstants.State) -> void:
	current_state = new_state
	match new_state:
		GameConstants.State.READY:
			overlay.visible = true
			overlay_title.text = "FEVER PITCH"
			overlay_subtitle.text = "Match 4+ capsules & viruses in a row to clear the bottle."
			level_row.visible = true
			primary_btn.text = "PLAY"
			secondary_btn.visible = false
		GameConstants.State.PAUSED:
			overlay.visible = true
			overlay_title.text = "PAUSED"
			overlay_subtitle.text = "Take a breather."
			level_row.visible = false
			primary_btn.text = "RESUME"
			secondary_btn.visible = true
			secondary_btn.text = "RESTART"
		GameConstants.State.STAGE_CLEAR:
			GameConstants.save_progress(mini(20, board.level + 1), high_score)
			overlay.visible = true
			overlay_title.text = "BOTTLE CLEAR!"
			overlay_subtitle.text = "Level %d cleared! Score: %d" % [board.level, board.score]
			level_row.visible = false
			primary_btn.text = "NEXT LEVEL"
			secondary_btn.visible = true
			secondary_btn.text = "REPLAY"
		GameConstants.State.GAME_OVER:
			overlay.visible = true
			overlay_title.text = "OVERFLOW!"
			overlay_subtitle.text = "Final score: %d  |  Level %d" % [board.score, board.level]
			level_row.visible = true
			level_spin.value = board.level
			primary_btn.text = "TRY AGAIN"
			secondary_btn.visible = false
		_:
			overlay.visible = false


func _on_primary_pressed() -> void:
	match current_state:
		GameConstants.State.READY, GameConstants.State.GAME_OVER:
			board.start_new_game(int(level_spin.value))
		GameConstants.State.PAUSED:
			board.toggle_pause()
		GameConstants.State.STAGE_CLEAR:
			board.start_next_level()


func _on_secondary_pressed() -> void:
	match current_state:
		GameConstants.State.PAUSED, GameConstants.State.STAGE_CLEAR:
			board.start_new_game(board.level)
