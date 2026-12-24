extends Node
## Steamworks Lobbies + P2P networking autoload for 2-player online matches.
## Uses dynamic Engine.get_singleton("Steam") calls so WebGL builds parse cleanly.

signal lobby_ready(lobby_id: int)
signal peer_joined(peer_id: int, peer_name: String)
signal peer_left(peer_id: int)
signal packet_received(msg: Dictionary)
signal connection_failed(reason: String)

const LOBBY_TYPE_FRIENDS_ONLY: int = 1
const P2P_UNRELIABLE: int = 0
const P2P_RELIABLE: int = 2
const P2P_CHANNEL: int = 0
const GAME_TAG: String = "fever_pitch_v1"

var lobby_id: int = 0
var is_host: bool = false
var peer_id: int = 0
var peer_name: String = ""
var pending_join_lobby_id: int = 0

var _steam: Object = null
var _signals_connected: bool = false
var _invite_layer: CanvasLayer = null
var _invite_label: Label = null
var _invite_accept_btn: Button = null
var _invite_lobby_id: int = 0
var _invite_timer: float = 0.0


func _ready() -> void:
	_parse_connect_lobby_cmdline()
	_try_bind_steam()
	if not _signals_connected:
		SteamManager.initialized.connect(func(ok: bool, _s: String) -> void:
			if ok:
				_try_bind_steam()
		)


func _parse_connect_lobby_cmdline() -> void:
	var args: PackedStringArray = OS.get_cmdline_args()
	for i in range(args.size() - 1):
		if args[i] == "+connect_lobby":
			var id_str: String = args[i + 1]
			if id_str.is_valid_int():
				pending_join_lobby_id = int(id_str)
				GameConstants.vs_online = true
				GameConstants.vs_human = false
				GameConstants.is_vs_cpu = true
				print("SteamMP: cold-launch +connect_lobby %d" % pending_join_lobby_id)
			break


func _try_bind_steam() -> void:
	if _signals_connected or not SteamManager.is_ready:
		return
	if not Engine.has_singleton("Steam"):
		return
	_steam = Engine.get_singleton("Steam")
	_steam.connect("lobby_created", _on_lobby_created)
	_steam.connect("lobby_joined", _on_lobby_joined)
	_steam.connect("lobby_chat_update", _on_lobby_chat_update)
	_steam.connect("lobby_invite", _on_lobby_invite)
	_steam.connect("join_requested", _on_join_requested)
	_steam.connect("p2p_session_request", _on_p2p_session_request)
	_steam.connect("p2p_session_connect_fail", _on_p2p_session_connect_fail)
	_signals_connected = true


func is_available() -> bool:
	return _signals_connected and _steam != null and SteamManager.is_ready


func has_peer() -> bool:
	return peer_id != 0


func host_lobby(mode: int, level: int) -> bool:
	if not is_available():
		connection_failed.emit("Steam is not connected.")
		return false
	leave_lobby()
	is_host = true
	_steam.call("createLobby", LOBBY_TYPE_FRIENDS_ONLY, 2)
	set_meta("host_mode", mode)
	set_meta("host_level", level)
	return true


func join_lobby(target_lobby_id: int) -> bool:
	if not is_available() or target_lobby_id == 0:
		return false
	leave_lobby()
	is_host = false
	_steam.call("joinLobby", target_lobby_id)
	return true


func invite_friend() -> bool:
	if not is_available() or lobby_id == 0:
		return false
	_steam.call("activateGameOverlayInviteDialog", lobby_id)
	return true


func leave_lobby() -> void:
	if _steam != null and peer_id != 0:
		send_msg({"t": "leave"}, true)
		_steam.call("closeP2PSessionWithUser", peer_id)
	if _steam != null and lobby_id != 0:
		_steam.call("leaveLobby", lobby_id)
	lobby_id = 0
	peer_id = 0
	peer_name = ""
	is_host = false


func send_msg(msg: Dictionary, reliable: bool = true) -> bool:
	if not is_available() or peer_id == 0:
		return false
	var bytes: PackedByteArray = JSON.stringify(msg).to_utf8_buffer()
	var send_type: int = P2P_RELIABLE if reliable else P2P_UNRELIABLE
	return bool(_steam.call("sendP2PPacket", peer_id, bytes, send_type, P2P_CHANNEL))


func send_start(match_seed: int, level: int, mode: int, round_idx: int, bg_idx: int = -1, track_idx: int = -1) -> void:
	send_msg({"t": "start", "seed": match_seed, "level": level, "mode": mode, "round": round_idx, "bg": bg_idx, "track": track_idx}, true)


func send_garbage(amount: int) -> void:
	if amount > 0:
		send_msg({"t": "garbage", "amount": amount}, true)


func send_round_over(sender_won: bool, reason: String) -> void:
	send_msg({"t": "round_over", "won": sender_won, "reason": reason}, true)


func send_rematch(action: String, match_seed: int, round_idx: int, bg_idx: int = -1, track_idx: int = -1) -> void:
	send_msg({"t": "rematch", "action": action, "seed": match_seed, "round": round_idx, "bg": bg_idx, "track": track_idx}, true)


func _process(delta: float) -> void:
	if _invite_layer != null and _invite_layer.visible:
		_invite_timer -= delta
		if _invite_timer <= 0.0:
			_hide_invite_modal()
	if not is_available():
		return
	var guard: int = 0
	while guard < 32:
		guard += 1
		var pkt_size: int = int(_steam.call("getAvailableP2PPacketSize", P2P_CHANNEL))
		if pkt_size <= 0:
			break
		var pkt: Dictionary = _steam.call("readP2PPacket", pkt_size, P2P_CHANNEL)
		if pkt.is_empty():
			break
		var data: PackedByteArray = pkt.get("data", PackedByteArray())
		if data.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(data.get_string_from_utf8())
		if parsed is Dictionary:
			packet_received.emit(parsed)


func _on_lobby_created(result: int, new_lobby_id: int) -> void:
	if result != 1 or new_lobby_id == 0:
		is_host = false
		connection_failed.emit("Failed to create Steam lobby (code %d)." % result)
		return
	lobby_id = new_lobby_id
	_steam.call("setLobbyData", lobby_id, "game", GAME_TAG)
	_steam.call("setLobbyData", lobby_id, "mode", str(int(get_meta("host_mode", 0))))
	_steam.call("setLobbyData", lobby_id, "level", str(int(get_meta("host_level", 5))))
	print("SteamMP: hosted lobby %d" % lobby_id)
	lobby_ready.emit(lobby_id)


func _on_lobby_joined(joined_lobby_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if response != 1 or joined_lobby_id == 0:
		connection_failed.emit("Failed to join Steam lobby (code %d)." % response)
		return
	lobby_id = joined_lobby_id
	var owner_id: int = int(_steam.call("getLobbyOwner", lobby_id))
	is_host = (owner_id == SteamManager.steam_id)
	print("SteamMP: joined lobby %d (is_host=%s)" % [lobby_id, str(is_host)])
	lobby_ready.emit(lobby_id)
	_refresh_peer_from_lobby()


func _on_lobby_chat_update(upd_lobby_id: int, changed_id: int, _making_id: int, _chat_state: int) -> void:
	if upd_lobby_id != lobby_id:
		return
	if changed_id == SteamManager.steam_id:
		return
	_refresh_peer_from_lobby()


func _refresh_peer_from_lobby() -> void:
	if not is_available() or lobby_id == 0:
		return
	var count: int = int(_steam.call("getNumLobbyMembers", lobby_id))
	var found_peer: int = 0
	for i in range(count):
		var member_id: int = int(_steam.call("getLobbyMemberByIndex", lobby_id, i))
		if member_id != 0 and member_id != SteamManager.steam_id:
			found_peer = member_id
			break
	if found_peer != 0 and found_peer != peer_id:
		peer_id = found_peer
		peer_name = String(_steam.call("getFriendPersonaName", peer_id))
		if peer_name.is_empty():
			peer_name = "Player 2"
		print("SteamMP: peer joined %d (%s)" % [peer_id, peer_name])
		peer_joined.emit(peer_id, peer_name)
	elif found_peer == 0 and peer_id != 0:
		var old_id: int = peer_id
		peer_id = 0
		peer_name = ""
		print("SteamMP: peer left %d" % old_id)
		peer_left.emit(old_id)


func _on_lobby_invite(inviter_id: int, req_lobby_id: int, _game_id: int) -> void:
	if req_lobby_id == 0 or req_lobby_id == lobby_id:
		return
	var inviter_name: String = String(_steam.call("getFriendPersonaName", inviter_id)) if _steam != null else ""
	if inviter_name.is_empty():
		inviter_name = "A friend"
	_invite_lobby_id = req_lobby_id
	_invite_timer = 20.0
	_ensure_invite_modal()
	_invite_label.text = "%s invited you to play!" % inviter_name
	_invite_layer.visible = true
	if _invite_accept_btn != null:
		_invite_accept_btn.grab_focus()


func _ensure_invite_modal() -> void:
	if _invite_layer != null:
		return
	_invite_layer = CanvasLayer.new()
	_invite_layer.layer = 100
	_invite_layer.visible = false
	add_child(_invite_layer)

	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	anchor.offset_left = -360.0
	anchor.offset_right = -20.0
	anchor.offset_top = 20.0
	anchor.offset_bottom = 170.0
	_invite_layer.add_child(anchor)

	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.07, 0.17, 0.96)
	sb.border_color = Color(0.28, 0.88, 0.84, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	card.add_theme_stylebox_override("panel", sb)
	anchor.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "GAME INVITE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.36))
	vbox.add_child(title)

	_invite_label = Label.new()
	_invite_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_invite_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_invite_label.add_theme_font_size_override("font_size", 14)
	_invite_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	vbox.add_child(_invite_label)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	vbox.add_child(row)

	_invite_accept_btn = Button.new()
	_invite_accept_btn.text = "Accept"
	_invite_accept_btn.custom_minimum_size = Vector2(118, 36)
	_invite_accept_btn.pressed.connect(_on_accept_invite_pressed)
	row.add_child(_invite_accept_btn)

	var decline_btn := Button.new()
	decline_btn.text = "Decline"
	decline_btn.custom_minimum_size = Vector2(102, 36)
	decline_btn.pressed.connect(_hide_invite_modal)
	row.add_child(decline_btn)


func _on_accept_invite_pressed() -> void:
	var target_lobby: int = _invite_lobby_id
	_hide_invite_modal()
	if target_lobby == 0:
		return
	pending_join_lobby_id = target_lobby
	GameConstants.vs_online = true
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	MenuSfx.stop_fire_ambience()
	get_tree().change_scene_to_file("res://scenes/vs_cpu.tscn")


func _hide_invite_modal() -> void:
	_invite_lobby_id = 0
	if _invite_layer != null:
		_invite_layer.visible = false


func _on_join_requested(req_lobby_id: int, _steam_id: int) -> void:
	if req_lobby_id == 0:
		return
	_hide_invite_modal()
	pending_join_lobby_id = req_lobby_id
	GameConstants.vs_online = true
	GameConstants.vs_human = false
	GameConstants.is_vs_cpu = true
	MenuSfx.stop_fire_ambience()
	get_tree().change_scene_to_file("res://scenes/vs_cpu.tscn")


func _on_p2p_session_request(remote_id: int) -> void:
	if _steam != null and remote_id != 0:
		_steam.call("acceptP2PSessionWithUser", remote_id)


func _on_p2p_session_connect_fail(remote_id: int, session_error: int) -> void:
	print("SteamMP: P2P connect fail peer=%d err=%d" % [remote_id, session_error])
	if remote_id == peer_id:
		connection_failed.emit("P2P connection failed (code %d)." % session_error)
