@tool
extends EditorPlugin

const MENU_LABEL := "Push & Launch PC + Deck (Devkit)"
const BAT_PATH := "res://tools/dev_sync_deck.bat"

var _toolbar_btn: Button


func _enter_tree() -> void:
	add_tool_menu_item(MENU_LABEL, Callable(self, "_on_sync_pressed"))

	_toolbar_btn = Button.new()
	_toolbar_btn.text = "Sync Deck"
	_toolbar_btn.tooltip_text = "Export Windows build, push to Steam Deck via Devkit rsync, and launch on both PC and Deck."
	_toolbar_btn.flat = true
	_toolbar_btn.pressed.connect(_on_sync_pressed)
	add_control_to_container(CONTAINER_TOOLBAR, _toolbar_btn)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU_LABEL)
	if is_instance_valid(_toolbar_btn):
		remove_control_from_container(CONTAINER_TOOLBAR, _toolbar_btn)
		_toolbar_btn.queue_free()
		_toolbar_btn = null


func _on_sync_pressed() -> void:
	var abs_bat := ProjectSettings.globalize_path(BAT_PATH)
	if not FileAccess.file_exists(abs_bat):
		push_error("Devkit Sync: script not found at %s" % abs_bat)
		return
	print("Devkit Sync: launching %s" % abs_bat)
	# Open in a separate console window so export/rsync output is visible and the editor stays responsive.
	OS.create_process("cmd.exe", PackedStringArray(["/c", "start", "Fever Pitch Devkit Sync", "cmd", "/c", abs_bat + " & pause"]))
