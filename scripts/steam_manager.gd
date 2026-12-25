extends Node
## Safe Steamworks wrapper autoload for Desktop builds (GodotSteam v4.24 GDExtension).
## Falls back silently on WebGL, mobile, or when the Steam client is not running.

signal initialized(ok: bool, status_text: String)

const APP_ID_BASE: int = 5949680
const APP_ID_DEMO: int = 5949730

# One Steam Leaderboard per single-player mode (RunMode 0..6).
# Multiplayer (vs CPU / vs Player) and Demo builds never upload scores.
const LEADERBOARD_NAMES: Dictionary = {
	GameConstants.RunMode.STANDARD: "score_standard",
	GameConstants.RunMode.CLUSTER_PURGE: "score_cluster_purge",
	GameConstants.RunMode.RISING_CULTURE: "score_rising_culture",
	GameConstants.RunMode.TRI_CAPSULES: "score_tri_capsules",
	GameConstants.RunMode.ANTIBODY_OVERDOSE: "score_antibody_overdose",
	GameConstants.RunMode.STRAIN_SWAP: "score_strain_swap",
	GameConstants.RunMode.ANTIBODY_RESISTANCE: "score_antibody_resistance",
}
const MODE_ACHIEVEMENTS: Dictionary = {
	GameConstants.RunMode.STANDARD: "ach_clear_standard",
	GameConstants.RunMode.STRAIN_SWAP: "ach_clear_strain_swap",
	GameConstants.RunMode.ANTIBODY_OVERDOSE: "ach_clear_antibody_overdose",
	GameConstants.RunMode.CLUSTER_PURGE: "ach_clear_cluster_purge",
	GameConstants.RunMode.RISING_CULTURE: "ach_clear_rising_culture",
	GameConstants.RunMode.TRI_CAPSULES: "ach_clear_tri_capsules",
	GameConstants.RunMode.ANTIBODY_RESISTANCE: "ach_clear_antibody_resistance",
}
const ACH_ALL_MODES: String = "ach_clear_all_modes"
const ACH_VS_CPU_CHILL: String = "ach_vs_cpu_chill"
const ACH_VS_CPU_NORMAL: String = "ach_vs_cpu_normal"
const ACH_VS_CPU_HYPER: String = "ach_vs_cpu_hyper"
const ACH_VS_LOCAL: String = "ach_vs_local"
const ACH_VS_FRIEND_ONLINE: String = "ach_vs_friend_online"
const LEADERBOARD_SORT_DESCENDING: int = 2
const LEADERBOARD_DISPLAY_NUMERIC: int = 1

var is_ready: bool = false
var is_owned: bool = false
var is_overlay_enabled: bool = false
var steam_id: int = 0
var persona_name: String = ""
var init_status_text: String = "disabled"

var _steam: Object = null
var _leaderboard_handles: Dictionary = {}   # leaderboard_name -> int handle
var _pending_uploads: Dictionary = {}       # leaderboard_name -> int best pending score
var _find_queue: Array[String] = []         # serialized findOrCreateLeaderboard queue
var _find_in_flight: String = ""


func _ready() -> void:
	if not OS.has_feature("pc"):
		init_status_text = "non-pc platform"
		initialized.emit(false, init_status_text)
		return
	if not Engine.has_singleton("Steam"):
		init_status_text = "Steam singleton unavailable"
		push_warning("SteamManager: GodotSteam singleton not found; running without Steamworks.")
		initialized.emit(false, init_status_text)
		return

	_steam = Engine.get_singleton("Steam")
	var app_id: int = APP_ID_DEMO if GameConstants.is_demo() else APP_ID_BASE
	var res: Dictionary = _steam.call("steamInitEx", app_id, false)
	var status: int = int(res.get("status", -1))
	init_status_text = String(res.get("verbal", "unknown"))

	if status == 0:
		is_ready = true
		steam_id = int(_steam.call("getSteamID"))
		persona_name = String(_steam.call("getPersonaName"))
		is_owned = bool(_steam.call("isSubscribed"))
		is_overlay_enabled = bool(_steam.call("isOverlayEnabled"))
		_steam.connect("leaderboard_find_result", _on_leaderboard_find_result)
		_steam.connect("leaderboard_score_uploaded", _on_leaderboard_score_uploaded)
		print("SteamManager: initialized (app_id=%d, user=%s, owned=%s, overlay=%s)" % [
			app_id, persona_name, str(is_owned), str(is_overlay_enabled)
		])
		sync_mode_clear_achievements()
		initialized.emit(true, init_status_text)
	else:
		is_ready = false
		print("SteamManager: not connected (status=%d: %s)" % [status, init_status_text])
		initialized.emit(false, init_status_text)


func _process(_delta: float) -> void:
	if is_ready and _steam != null:
		_steam.call("run_callbacks")


func open_store_page(app_id: int = APP_ID_BASE) -> bool:
	if is_ready and _steam != null and is_overlay_enabled:
		_steam.call("activateGameOverlayToStore", app_id, 0)
		return true
	var err: Error = OS.shell_open("https://store.steampowered.com/app/%d/" % app_id)
	return err == OK


func unlock_achievement(api_name: String) -> bool:
	if not is_ready or _steam == null or api_name.is_empty():
		return false
	if GameConstants.is_demo():
		return false
	var ok: bool = bool(_steam.call("setAchievement", api_name))
	if ok:
		_steam.call("storeStats")
	return ok


func unlock_mode_clear(mode: int) -> void:
	if not is_ready or _steam == null or GameConstants.is_demo():
		return
	var api_name: String = String(MODE_ACHIEVEMENTS.get(mode, ""))
	var changed: bool = false
	if not api_name.is_empty():
		if bool(_steam.call("setAchievement", api_name)):
			changed = true
	if _has_cleared_all_modes():
		if bool(_steam.call("setAchievement", ACH_ALL_MODES)):
			changed = true
	if changed:
		_steam.call("storeStats")


## Retroactively grants Steam Achievements for any modes already cleared in save.cfg.
func sync_mode_clear_achievements() -> void:
	if not is_ready or _steam == null or GameConstants.is_demo():
		return
	var changed: bool = false
	for mode in MODE_ACHIEVEMENTS.keys():
		if GameConstants.is_mode_cleared(int(mode)):
			if bool(_steam.call("setAchievement", String(MODE_ACHIEVEMENTS[mode]))):
				changed = true
	if _has_cleared_all_modes():
		if bool(_steam.call("setAchievement", ACH_ALL_MODES)):
			changed = true
	if changed:
		_steam.call("storeStats")


func _has_cleared_all_modes() -> bool:
	for mode in MODE_ACHIEVEMENTS.keys():
		if not GameConstants.is_mode_cleared(int(mode)):
			return false
	return true


func get_leaderboard_name(mode: int) -> String:
	return String(LEADERBOARD_NAMES.get(mode, ""))


## Silently uploads a completed single-player run score to Steamworks.
## Uses the player's Steam persona automatically (no initials UI).
## Skips WebGL/offline, Demo builds, multiplayer (vs CPU / vs Player), and non-positive scores.
func submit_run_score(mode: int, score: int) -> bool:
	if not is_ready or _steam == null:
		return false
	if GameConstants.is_demo() or GameConstants.is_vs_cpu or score <= 0:
		return false
	var lb_name: String = get_leaderboard_name(mode)
	if lb_name.is_empty():
		return false

	if _leaderboard_handles.has(lb_name):
		var handle: int = int(_leaderboard_handles[lb_name])
		_steam.call("uploadLeaderboardScore", score, true, PackedInt32Array(), handle)
		return true

	# Keep highest pending score until findOrCreateLeaderboard resolves.
	var prev_pending: int = int(_pending_uploads.get(lb_name, 0))
	if score > prev_pending:
		_pending_uploads[lb_name] = score
	if _find_in_flight != lb_name and not _find_queue.has(lb_name):
		_find_queue.append(lb_name)
	_pump_find_queue()
	return true


func _pump_find_queue() -> void:
	if _find_in_flight != "" or _find_queue.is_empty() or _steam == null or not is_ready:
		return
	_find_in_flight = _find_queue.pop_front()
	_steam.call("findOrCreateLeaderboard", _find_in_flight, LEADERBOARD_SORT_DESCENDING, LEADERBOARD_DISPLAY_NUMERIC)


func _on_leaderboard_find_result(leaderboard_handle: int, found: int) -> void:
	var finished_name: String = _find_in_flight
	_find_in_flight = ""
	if _steam == null or found == 0 or leaderboard_handle == 0:
		_pump_find_queue()
		return
	var lb_name: String = String(_steam.call("getLeaderboardName", leaderboard_handle))
	if lb_name.is_empty():
		lb_name = finished_name
	if not lb_name.is_empty():
		_leaderboard_handles[lb_name] = leaderboard_handle
		if _pending_uploads.has(lb_name):
			var score: int = int(_pending_uploads[lb_name])
			_pending_uploads.erase(lb_name)
			_steam.call("uploadLeaderboardScore", score, true, PackedInt32Array(), leaderboard_handle)
	_pump_find_queue()


func _on_leaderboard_score_uploaded(success: bool, this_handle: int, this_score: Dictionary) -> void:
	if _steam == null:
		return
	var lb_name: String = String(_steam.call("getLeaderboardName", this_handle))
	var val: int = int(this_score.get("score", 0))
	var changed: bool = bool(this_score.get("score_changed", false))
	print("SteamManager: leaderboard upload (%s, score=%d, ok=%s, new_best=%s)" % [
		lb_name, val, str(success), str(changed)
	])
