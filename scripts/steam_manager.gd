extends Node
## Safe Steamworks wrapper autoload for Desktop builds (GodotSteam v4.24 GDExtension).
## Falls back silently on WebGL, mobile, or when the Steam client is not running.

signal initialized(ok: bool, status_text: String)

const APP_ID_BASE: int = 5949680
const APP_ID_DEMO: int = 5949730

var is_ready: bool = false
var is_owned: bool = false
var is_overlay_enabled: bool = false
var steam_id: int = 0
var persona_name: String = ""
var init_status_text: String = "disabled"

var _steam: Object = null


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
		print("SteamManager: initialized (app_id=%d, user=%s, owned=%s, overlay=%s)" % [
			app_id, persona_name, str(is_owned), str(is_overlay_enabled)
		])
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
	var ok: bool = bool(_steam.call("setAchievement", api_name))
	if ok:
		_steam.call("storeStats")
	return ok
