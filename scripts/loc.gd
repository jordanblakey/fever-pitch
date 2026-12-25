class_name Loc
extends Object
## Lightweight localization helper (follows Pico Golf's Steamworks hierarchy).
## Supported locales: en, zh_CN, ja, pt_BR.

const SUPPORTED_LOCALES: Array[String] = ["en", "zh_CN", "ja", "pt_BR"]

const STEAM_TO_LOCALE: Dictionary = {
	"english": "en",
	"schinese": "zh_CN",
	"japanese": "ja",
	"brazilian": "pt_BR",
	"portuguese": "pt_BR",
}

const STRINGS: Dictionary = {
	# Splash / Main Menu
	"ui.menu.continue": {
		"en": "Continue",
		"zh_CN": "继续",
		"ja": "つづきから",
		"pt_BR": "Continuar",
	},
	"ui.menu.new_game": {
		"en": "New Game",
		"zh_CN": "新游戏",
		"ja": "ニューゲーム",
		"pt_BR": "Novo Jogo",
	},
	"ui.menu.exit": {
		"en": "Exit Game",
		"zh_CN": "退出游戏",
		"ja": "終了",
		"pt_BR": "Sair",
	},
	"ui.menu.wishlist": {
		"en": "Wishlist",
		"zh_CN": "加入愿望单",
		"ja": "ウィッシュリスト",
		"pt_BR": "Lista de Desejos",
	},
	"ui.menu.vs_friend": {
		"en": "vs Friend",
		"zh_CN": "好友对战",
		"ja": "フレンド対戦",
		"pt_BR": "vs Amigo",
	},
	"ui.menu.vs_player": {
		"en": "vs Player",
		"zh_CN": "本地对战",
		"ja": "2P対戦",
		"pt_BR": "vs Jogador",
	},
	"ui.menu.vs_cpu": {
		"en": "vs CPU (%s)",
		"zh_CN": "人机对战 (%s)",
		"ja": "CPU対戦 (%s)",
		"pt_BR": "vs CPU (%s)",
	},
	"ui.cpu.chill": {
		"en": "Chill",
		"zh_CN": "轻松",
		"ja": "かんたん",
		"pt_BR": "Leve",
	},
	"ui.cpu.normal": {
		"en": "Normal",
		"zh_CN": "普通",
		"ja": "ふつう",
		"pt_BR": "Normal",
	},
	"ui.cpu.hyper": {
		"en": "Hyper",
		"zh_CN": "狂热",
		"ja": "ハイパー",
		"pt_BR": "Hiper",
	},
	"ui.badge.new": {
		"en": "NEW",
		"zh_CN": "新",
		"ja": "新",
		"pt_BR": "NOVO",
	},
	"ui.badge.cleared": {
		"en": "CLEARED",
		"zh_CN": "已通关",
		"ja": "クリア",
		"pt_BR": "CONCLUÍDO",
	},
	"ui.badge.locked": {
		"en": "LOCKED",
		"zh_CN": "未解锁",
		"ja": "ロック",
		"pt_BR": "BLOQUEADO",
	},
	"ui.demo.full_only": {
		"en": "Full Game Only  |  Wishlist on Steam",
		"zh_CN": "完整版专享  |  在 Steam 加入愿望单",
		"ja": "製品版限定  |  Steamでウィッシュリスト登録",
		"pt_BR": "Apenas no Jogo Completo  |  Deseje no Steam",
	},
	# Modes
	"mode.0.name": {
		"en": "Standard",
		"zh_CN": "标准模式",
		"ja": "スタンダード",
		"pt_BR": "Padrão",
	},
	"mode.1.name": {
		"en": "Strain Swap",
		"zh_CN": "菌株互换",
		"ja": "ストレインスワップ",
		"pt_BR": "Troca de Cepa",
	},
	"mode.2.name": {
		"en": "Antibody Overdose",
		"zh_CN": "抗体过量",
		"ja": "抗体オーバードーズ",
		"pt_BR": "Overdose de Anticorpos",
	},
	"mode.3.name": {
		"en": "Cluster Purge",
		"zh_CN": "集群清除",
		"ja": "クラスターパージ",
		"pt_BR": "Expurgo em Grupo",
	},
	"mode.4.name": {
		"en": "Rising Culture",
		"zh_CN": "菌潮上升",
		"ja": "ライジングカルチャー",
		"pt_BR": "Cultura Crescente",
	},
	"mode.5.name": {
		"en": "Tri-Capsules",
		"zh_CN": "三连胶囊",
		"ja": "トライカプセル",
		"pt_BR": "Tricápsulas",
	},
	"mode.6.name": {
		"en": "Antibody Resistance",
		"zh_CN": "抗体抗性",
		"ja": "抗体レジスタンス",
		"pt_BR": "Resistência",
	},
	"mode.0.desc": {
		"en": "Classic 4-in-a-row clears",
		"zh_CN": "经典四连消除",
		"ja": "王道の4つ揃えクリア",
		"pt_BR": "Clássico: combine 4 em linha",
	},
	"mode.1.desc": {
		"en": "Rotating cycles capsule colors",
		"zh_CN": "旋转会循环切换胶囊颜色",
		"ja": "回転でカプセルの色が変化",
		"pt_BR": "Girar troca as cores da cápsula",
	},
	"mode.2.desc": {
		"en": "6 strains; fast Antibody charges",
		"zh_CN": "6种病毒；抗体充能加速",
		"ja": "6色ウイルス＆高速抗体チャージ",
		"pt_BR": "6 cepas; carga rápida de anticorpo",
	},
	"mode.3.desc": {
		"en": "4+ connected clusters; denser bottles",
		"zh_CN": "4个以上相连即消除；密度更高",
		"ja": "4つ以上連結で消去＆高密度",
		"pt_BR": "Grupos de 4+; frascos mais cheios",
	},
	"mode.4.desc": {
		"en": "Pathogens rise from below every 10 drops",
		"zh_CN": "每10次投放，病毒从底部上涌",
		"ja": "10手ごとにウイルスが下から上昇",
		"pt_BR": "Patógenos sobem a cada 10 jogadas",
	},
	"mode.5.desc": {
		"en": "3-cell L-shaped capsules",
		"zh_CN": "3格L形胶囊",
		"ja": "3マスのL字カプセル",
		"pt_BR": "Cápsulas em L de 3 blocos",
	},
	"mode.6.desc": {
		"en": "Armored, dividing & immune strains",
		"zh_CN": "装甲、分裂与免疫病毒",
		"ja": "装甲・分裂・耐性ウイルス登場",
		"pt_BR": "Cepas blindadas, divisíveis e imunes",
	},
	# Pause & Online Lobby & Invites
	"ui.pause.title": {
		"en": "PAUSED",
		"zh_CN": "已暂停",
		"ja": "ポーズ",
		"pt_BR": "PAUSADO",
	},
	"ui.pause.you": {
		"en": "YOU PAUSED",
		"zh_CN": "你已暂停",
		"ja": "あなたがポーズ",
		"pt_BR": "VOCÊ PAUSOU",
	},
	"ui.pause.other": {
		"en": "%s PAUSED",
		"zh_CN": "%s 已暂停",
		"ja": "%s がポーズ中",
		"pt_BR": "%s PAUSOU",
	},
	"ui.pause.resume": {
		"en": "Resume",
		"zh_CN": "继续游戏",
		"ja": "再開",
		"pt_BR": "Continuar",
	},
	"ui.pause.restart_match": {
		"en": "Restart Match",
		"zh_CN": "重新开始对局",
		"ja": "リスタート",
		"pt_BR": "Reiniciar Partida",
	},
	"ui.pause.main_menu": {
		"en": "Main Menu",
		"zh_CN": "主菜单",
		"ja": "メインメニュー",
		"pt_BR": "Menu Principal",
	},
	"ui.online.lobby": {
		"en": "ONLINE LOBBY",
		"zh_CN": "联机大厅",
		"ja": "オンラインロビー",
		"pt_BR": "SALA ONLINE",
	},
	"ui.online.creating": {
		"en": "Creating Steam lobby...",
		"zh_CN": "正在创建 Steam 大厅...",
		"ja": "Steamロビーを作成中...",
		"pt_BR": "Criando sala Steam...",
	},
	"ui.online.joining": {
		"en": "JOINING MATCH",
		"zh_CN": "正在加入对局",
		"ja": "マッチに参加中",
		"pt_BR": "ENTRANDO NA PARTIDA",
	},
	"ui.online.connecting": {
		"en": "Connecting to lobby...",
		"zh_CN": "正在连接大厅...",
		"ja": "ロビーに接続中...",
		"pt_BR": "Conectando à sala...",
	},
	"ui.online.ready": {
		"en": "Lobby ready! Invite a Steam friend to start.",
		"zh_CN": "大厅已就绪！邀请 Steam 好友开始。",
		"ja": "準備完了！Steamフレンドを招待しましょう。",
		"pt_BR": "Sala pronta! Convide um amigo Steam.",
	},
	"ui.online.waiting": {
		"en": "Waiting for your friend to respond...",
		"zh_CN": "等待好友回应...",
		"ja": "フレンドの返答を待っています...",
		"pt_BR": "Aguardando seu amigo responder...",
	},
	"ui.online.invite_friend": {
		"en": "Invite Friend",
		"zh_CN": "邀请好友",
		"ja": "フレンドを招待",
		"pt_BR": "Convidar Amigo",
	},
	"ui.online.invite_sent": {
		"en": "Invite Sent",
		"zh_CN": "已发送邀请",
		"ja": "招待送信済み",
		"pt_BR": "Convite Enviado",
	},
	"ui.online.cancel_invite": {
		"en": "Cancel Invite",
		"zh_CN": "取消邀请",
		"ja": "招待をキャンセル",
		"pt_BR": "Cancelar Convite",
	},
	"ui.online.match_found": {
		"en": "MATCH FOUND",
		"zh_CN": "已匹配",
		"ja": "マッチ成立",
		"pt_BR": "PARTIDA ENCONTRADA",
	},
	"ui.online.syncing": {
		"en": "%s joined! Syncing...",
		"zh_CN": "%s 已加入！正在同步...",
		"ja": "%s が参加！同期中...",
		"pt_BR": "%s entrou! Sincronizando...",
	},
	"ui.online.invite_declined_title": {
		"en": "INVITE DECLINED",
		"zh_CN": "邀请被拒绝",
		"ja": "招待が辞退されました",
		"pt_BR": "CONVITE RECUSADO",
	},
	"ui.online.invite_declined_sub": {
		"en": "%s declined the invite. Invite another friend?",
		"zh_CN": "%s 拒绝了邀请。要邀请其他好友吗？",
		"ja": "%s が招待を辞退しました。別のフレンドを招待しますか？",
		"pt_BR": "%s recusou o convite. Convidar outro amigo?",
	},
	"ui.online.invite_title": {
		"en": "GAME INVITE",
		"zh_CN": "游戏邀请",
		"ja": "ゲーム招待",
		"pt_BR": "CONVITE",
	},
	"ui.online.invite_body": {
		"en": "%s invited you to play!",
		"zh_CN": "%s 邀请你一起游玩！",
		"ja": "%s から対戦の招待です！",
		"pt_BR": "%s convidou você para jogar!",
	},
	"ui.online.accept": {
		"en": "Accept",
		"zh_CN": "接受",
		"ja": "参加",
		"pt_BR": "Aceitar",
	},
	"ui.online.decline": {
		"en": "Decline",
		"zh_CN": "拒绝",
		"ja": "辞退",
		"pt_BR": "Recusar",
	},
	"ui.online.rematch": {
		"en": "Rematch",
		"zh_CN": "再来一局",
		"ja": "再戦",
		"pt_BR": "Revanche",
	},
	"ui.online.next_round": {
		"en": "Next Round (LVL %d)",
		"zh_CN": "下一回合 (LVL %d)",
		"ja": "次のラウンド (LVL %d)",
		"pt_BR": "Próxima Rodada (LVL %d)",
	},
	"ui.online.round_n": {
		"en": "Round %d",
		"zh_CN": "第 %d 回合",
		"ja": "ラウンド %d",
		"pt_BR": "Rodada %d",
	},
	"ui.online.wins": {
		"en": "%s WINS!",
		"zh_CN": "%s 获胜！",
		"ja": "%s の勝利！",
		"pt_BR": "%s VENCEU!",
	},
	# Victory
	"ui.victory.epilogue": {
		"en": "The fever has broken. Thanks for playing!",
		"zh_CN": "高烧已退！感谢游玩！",
		"ja": "熱は下がった！プレイありがとう！",
		"pt_BR": "A febre passou! Obrigado por jogar!",
	},
	"ui.victory.demo_epilogue": {
		"en": "Thanks for playing the demo! Wishlist on Steam for all 20 levels & 7 modes.",
		"zh_CN": "感谢试玩！在 Steam 加入愿望单体验全部 20 关与 7 种模式。",
		"ja": "体験版プレイありがとう！全20レベル＆7モードはSteamウィッシュリストへ。",
		"pt_BR": "Obrigado por jogar a demo! Deseje no Steam para 20 fases e 7 modos.",
	},
}

static var _current_locale: String = "en"
static var _initialized: bool = false
static var _fonts_applied: bool = false


static func ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	_current_locale = _resolve_locale()
	apply_cjk_fallbacks()


static func get_locale() -> String:
	ensure_init()
	return _current_locale


static func set_locale(code: String) -> void:
	_initialized = true
	_current_locale = code if SUPPORTED_LOCALES.has(code) else "en"
	apply_cjk_fallbacks()


static func t(key: String) -> String:
	ensure_init()
	var entry: Dictionary = STRINGS.get(key, {})
	if entry.is_empty():
		return key
	if entry.has(_current_locale):
		return String(entry[_current_locale])
	return String(entry.get("en", key))


static func _resolve_locale() -> String:
	# 1. Explicit CLI override (used by automated QA screenshots)
	var all_args: Array[String] = []
	for a in OS.get_cmdline_args():
		all_args.append(a)
	for a in OS.get_cmdline_user_args():
		all_args.append(a)
	for arg in all_args:
		if arg.begins_with("--locale="):
			var cli: String = arg.substr(9).strip_edges()
			if SUPPORTED_LOCALES.has(cli):
				return cli
	# 2. Steamworks game language
	if Engine.has_singleton("Steam"):
		var s: Object = Engine.get_singleton("Steam")
		if s.has_method("getCurrentGameLanguage"):
			var sg: String = String(s.call("getCurrentGameLanguage")).to_lower()
			if STEAM_TO_LOCALE.has(sg):
				return String(STEAM_TO_LOCALE[sg])
	# 3. OS locale fallback
	var sys: String = OS.get_locale().replace("-", "_")
	if sys.begins_with("zh"):
		return "zh_CN"
	if sys.begins_with("ja"):
		return "ja"
	if sys.begins_with("pt"):
		return "pt_BR"
	return "en"


static func apply_cjk_fallbacks() -> void:
	if _fonts_applied:
		return
	_fonts_applied = true
	var ja_font: FontFile = ResourceLoader.load("res://assets/fonts/MPLUSRounded1c-Medium.ttf") as FontFile
	var sc_font: FontFile = ResourceLoader.load("res://assets/fonts/NotoSansSC-SemiBold.ttf") as FontFile
	var cjk_list: Array[Font] = []
	if _current_locale == "zh_CN":
		if sc_font != null:
			cjk_list.append(sc_font)
		if ja_font != null:
			cjk_list.append(ja_font)
	else:
		if ja_font != null:
			cjk_list.append(ja_font)
		if sc_font != null:
			cjk_list.append(sc_font)
	if cjk_list.is_empty():
		return
	for fp in ["res://assets/fonts/Poppins-Medium.ttf", "res://assets/fonts/Poppins-Bold.ttf", "res://assets/fonts/Fredoka.ttf"]:
		var f: FontFile = ResourceLoader.load(fp) as FontFile
		if f != null:
			f.fallbacks = cjk_list
	if ThemeDB.fallback_font != null and ThemeDB.fallback_font is FontFile:
		(ThemeDB.fallback_font as FontFile).fallbacks = cjk_list
