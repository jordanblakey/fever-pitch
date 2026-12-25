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
	# Splash confirm overwrite
	"ui.menu.overwrite_run": {
		"en": "Starting a new game will overwrite your saved Level %d run.",
		"zh_CN": "开始新游戏将覆盖你保存的第 %d 关进度。",
		"ja": "ニューゲームを始めるとレベル %d のセーブが上書きされます。",
		"pt_BR": "Iniciar um novo jogo substituirá sua fase %d salva.",
	},
	# Main HUD
	"ui.hud.next_capsule": {"en": "NEXT CAPSULE", "zh_CN": "下一个胶囊", "ja": "ネクスト", "pt_BR": "PRÓXIMA CÁPSULA"},
	"ui.hud.score": {"en": "SCORE", "zh_CN": "分数", "ja": "スコア", "pt_BR": "PONTOS"},
	"ui.hud.best": {"en": "BEST", "zh_CN": "最高分", "ja": "ベスト", "pt_BR": "RECORDE"},
	"ui.hud.level": {"en": "LEVEL", "zh_CN": "关卡", "ja": "レベル", "pt_BR": "FASE"},
	"ui.hud.viruses_left": {"en": "VIRUSES LEFT", "zh_CN": "剩余病毒", "ja": "残りウイルス", "pt_BR": "VÍRUS RESTANTES"},
	"ui.hud.fever_meter": {"en": "FEVER METER", "zh_CN": "狂热值", "ja": "フィーバー", "pt_BR": "FEBRE"},
	"ui.hud.fever_cool": {"en": "Cool", "zh_CN": "冷静", "ja": "クール", "pt_BR": "Frio"},
	"ui.hud.fever_warm": {"en": "Warming up...", "zh_CN": "升温中...", "ja": "ウォームアップ中...", "pt_BR": "Aquecendo..."},
	"ui.hud.fever_hot": {"en": "FEVER PITCH! (2x Score)", "zh_CN": "狂热沸腾！(2倍分数)", "ja": "フィーバー！(2倍)", "pt_BR": "FEBRE! (2x Pontos)"},
	"ui.hud.fever_burn": {"en": "BURNING UP! (2x Score)", "zh_CN": "炽热爆发！(2倍分数)", "ja": "バーニング！(2倍)", "pt_BR": "EM CHAMAS! (2x Pontos)"},
	"ui.hud.lab_note": {"en": "LAB NOTE", "zh_CN": "实验笔记", "ja": "ラボノート", "pt_BR": "NOTA DO LAB"},
	"ui.hud.field_note": {"en": "FIELD NOTE", "zh_CN": "外勤记录", "ja": "フィールドノート", "pt_BR": "NOTA DE CAMPO"},
	"ui.hud.level_n": {"en": "Level %d", "zh_CN": "第 %d 关", "ja": "レベル %d", "pt_BR": "Fase %d"},
	# Mode HUD pill (concise to fit inside 280px panel without clipping)
	"ui.mode_hud.0": {"en": "Standard: 4+ in a row", "zh_CN": "标准：4连消除", "ja": "スタンダード：4つ揃え", "pt_BR": "Padrão: 4+ em linha"},
	"ui.mode_hud.1": {"en": "Strain Swap: Rotate cycles", "zh_CN": "菌株互换：旋转换色", "ja": "スワップ：回転で変色", "pt_BR": "Troca: girar muda cores"},
	"ui.mode_hud.2": {"en": "Overdose: 6 strains, 2x Orb", "zh_CN": "过量：6菌株・2倍抗体", "ja": "過量：6色・抗体2倍", "pt_BR": "Overdose: 6 cepas, 2x"},
	"ui.mode_hud.3": {"en": "Cluster: Any 4+ cluster", "zh_CN": "集群：任意4连通", "ja": "クラスター：4連結消去", "pt_BR": "Grupo: qualquer 4+"},
	"ui.mode_hud.4": {"en": "Rising: Tide in %d", "zh_CN": "菌潮：%d 步后上升", "ja": "ライジング：あと%d", "pt_BR": "Maré: sobe em %d"},
	"ui.mode_hud.4_surge": {"en": "Rising: SURGE NEXT!", "zh_CN": "菌潮：下步上升！", "ja": "ライジング：次で上昇！", "pt_BR": "Maré: SOBE AGORA!"},
	"ui.mode_hud.5": {"en": "Tri-Capsules: 3-cell L", "zh_CN": "三连：L形三格胶囊", "ja": "トライ：L字3マス", "pt_BR": "Tricápsulas: L de 3"},
	"ui.mode_hud.6": {"en": "Resistance: Armor/Immune", "zh_CN": "抗性：装甲・分裂・免疫", "ja": "レジスタンス：装甲/免疫", "pt_BR": "Resistência: Armad./Imune"},
	# Ready / Clear / Game Over overlays
	"ui.ready.0": {"en": "Match 4+ capsules & viruses in a row to clear the bottle.", "zh_CN": "将 4 个以上同色胶囊与病毒连成一线即可清除。", "ja": "同じ色を縦横に4つ以上揃えてウイルスを消そう。", "pt_BR": "Combine 4+ cápsulas e vírus em linha para limpar o frasco."},
	"ui.ready.1": {"en": "Rotating a capsule also cycles its colors!", "zh_CN": "旋转胶囊时会同时循环切换颜色！", "ja": "カプセルを回転させると色も変化します！", "pt_BR": "Girar uma cápsula também troca suas cores!"},
	"ui.ready.2": {"en": "6 strains & denser bottles; charge Antibody Orbs 2x faster!", "zh_CN": "6种菌株与更高密度；抗体球充能速度翻倍！", "ja": "6色ウイルス＆高密度！抗体オーブが2倍速で充電！", "pt_BR": "6 cepas e frascos mais densos; Orbe de Anticorpo 2x mais rápido!"},
	"ui.ready.3": {"en": "Match any 4+ connected cluster to clear the bottle.", "zh_CN": "连接任意 4 个以上同色格即可清除。", "ja": "形を問わず4つ以上つなげて消去しよう。", "pt_BR": "Combine qualquer grupo de 4+ conectados para limpar."},
	"ui.ready.4": {"en": "Match 4+ in a row before the rising tide overflows!", "zh_CN": "在菌潮不断上涨溢出前消除病毒！", "ja": "下から迫る菌の波が溢れる前に消去しよう！", "pt_BR": "Limpe 4+ em linha antes que a maré transborde!"},
	"ui.ready.5": {"en": "Pack 3-cell L-capsules to clear 4+ in a row!", "zh_CN": "巧妙放置三格 L 形胶囊完成四连消除！", "ja": "3マスのL字カプセルで4つ以上揃えよう！", "pt_BR": "Encaixe cápsulas L de 3 células para fazer 4+!"},
	"ui.ready.6": {"en": "Armored, dividing & Antibody-immune strains!", "zh_CN": "包含装甲、分裂与免疫抗体的强力菌株！", "ja": "装甲・分裂・抗体無効のウイルスが登場！", "pt_BR": "Cepas blindadas, divisoras e imunes a Anticorpo!"},
	"ui.btn.play": {"en": "PLAY", "zh_CN": "开始", "ja": "プレイ", "pt_BR": "JOGAR"},
	"ui.btn.next_level": {"en": "NEXT LEVEL", "zh_CN": "下一关", "ja": "次のレベル", "pt_BR": "PRÓXIMA FASE"},
	"ui.btn.replay": {"en": "REPLAY", "zh_CN": "重玩", "ja": "リプレイ", "pt_BR": "REPETIR"},
	"ui.btn.try_again": {"en": "TRY AGAIN", "zh_CN": "再试一次", "ja": "もう一度", "pt_BR": "TENTAR NOVAMENTE"},
	"ui.btn.main_menu_upper": {"en": "MAIN MENU", "zh_CN": "主菜单", "ja": "メインメニュー", "pt_BR": "MENU PRINCIPAL"},
	"ui.clear.sub": {"en": "Level %d cleared! Score: %d", "zh_CN": "第 %d 关通关！得分：%d", "ja": "レベル %d クリア！スコア：%d", "pt_BR": "Fase %d concluída! Pontos: %d"},
	"ui.over.title": {"en": "OVERFLOW!", "zh_CN": "溢出！", "ja": "オーバーフロー！", "pt_BR": "TRANSBORDOU!"},
	"ui.over.sub": {"en": "Level %d overflowed! Try again.", "zh_CN": "第 %d 关已溢出！再试一次吧。", "ja": "レベル %d が溢れました！再挑戦しよう。", "pt_BR": "A fase %d transbordou! Tente de novo."},
	# Pause / Settings / Tracklist / Controls
	"ui.pause.sub": {"en": "Take a breather.", "zh_CN": "歇一口气。", "ja": "ひと休みしましょう。", "pt_BR": "Respire um pouco."},
	"ui.pause.how_to_play": {"en": "How to Play", "zh_CN": "玩法说明", "ja": "あそびかた", "pt_BR": "Como Jogar"},
	"ui.pause.settings": {"en": "Settings", "zh_CN": "设置", "ja": "設定", "pt_BR": "Configurações"},
	"ui.pause.debug": {"en": "Debug", "zh_CN": "调试", "ja": "デバッグ", "pt_BR": "Debug"},
	"ui.settings.title": {"en": "SETTINGS", "zh_CN": "设置", "ja": "設定", "pt_BR": "CONFIGURAÇÕES"},
	"ui.settings.sub": {"en": "Saved automatically.", "zh_CN": "更改将自动保存。", "ja": "自動で保存されます。", "pt_BR": "Salvo automaticamente."},
	"ui.settings.music": {"en": "Music", "zh_CN": "音乐", "ja": "BGM", "pt_BR": "Música"},
	"ui.settings.tracklist": {"en": "Tracklist", "zh_CN": "曲目列表", "ja": "トラックリスト", "pt_BR": "Músicas"},
	"ui.settings.sfx": {"en": "SFX", "zh_CN": "音效", "ja": "SE", "pt_BR": "Efeitos"},
	"ui.settings.high_graphics": {"en": "High Graphics", "zh_CN": "高画质", "ja": "高画質", "pt_BR": "Gráficos Altos"},
	"ui.settings.fullscreen": {"en": "Fullscreen", "zh_CN": "全屏", "ja": "フルスクリーン", "pt_BR": "Tela Cheia"},
	"ui.settings.controls": {"en": "Controls", "zh_CN": "操作说明", "ja": "操作方法", "pt_BR": "Controles"},
	"ui.btn.back": {"en": "Back", "zh_CN": "返回", "ja": "戻る", "pt_BR": "Voltar"},
	"ui.tracklist.title": {"en": "TRACKLIST", "zh_CN": "曲目列表", "ja": "トラックリスト", "pt_BR": "LISTA DE MÚSICAS"},
	"ui.tracklist.all_on": {"en": "All On", "zh_CN": "全部开启", "ja": "すべてオン", "pt_BR": "Ligar Tudo"},
	"ui.tracklist.all_off": {"en": "All Off", "zh_CN": "全部关闭", "ja": "すべてオフ", "pt_BR": "Desligar Tudo"},
	"ui.controls.title": {"en": "CONTROLS", "zh_CN": "操作说明", "ja": "操作方法", "pt_BR": "CONTROLES"},
	"ui.controls.sub": {"en": "Keyboard & gamepad bindings.", "zh_CN": "键盘与手柄按键说明。", "ja": "キーボード＆ゲームパッド操作。", "pt_BR": "Teclado e controle."},
	"ui.controls.tab_kb": {"en": "Keyboard", "zh_CN": "键盘", "ja": "キーボード", "pt_BR": "Teclado"},
	"ui.controls.tab_pad": {"en": "Gamepad", "zh_CN": "手柄", "ja": "コントローラー", "pt_BR": "Controle"},
	"ui.controls.move": {"en": "Move", "zh_CN": "移动", "ja": "移動", "pt_BR": "Mover"},
	"ui.controls.soft_drop": {"en": "Soft Drop", "zh_CN": "加速下落", "ja": "ソフトドロップ", "pt_BR": "Queda Leve"},
	"ui.controls.hard_drop": {"en": "Hard Drop", "zh_CN": "瞬间下落", "ja": "ハードドロップ", "pt_BR": "Queda Rápida"},
	"ui.controls.rot_cw": {"en": "Rotate CW", "zh_CN": "顺时针旋转", "ja": "右回転", "pt_BR": "Girar Horário"},
	"ui.controls.rot_ccw": {"en": "Rotate CCW", "zh_CN": "逆时针旋转", "ja": "左回転", "pt_BR": "Girar Anti-hor."},
	"ui.controls.pause": {"en": "Pause / Resume", "zh_CN": "暂停 / 继续", "ja": "ポーズ / 再開", "pt_BR": "Pausar / Voltar"},
	"ui.controls.kb_move": {"en": "Left / Right  or  A / D", "zh_CN": "左 / 右  或  A / D", "ja": "左右 / A・D", "pt_BR": "Esq / Dir ou A / D"},
	"ui.controls.kb_soft": {"en": "Down  or  S", "zh_CN": "下  或  S", "ja": "下 / S", "pt_BR": "Baixo ou S"},
	"ui.controls.kb_hard": {"en": "Space", "zh_CN": "空格", "ja": "スペース", "pt_BR": "Espaço"},
	"ui.controls.pad_move": {"en": "D-Pad / Left Stick", "zh_CN": "十字键 / 左摇杆", "ja": "十字キー / 左スティック", "pt_BR": "Direcional / Analógico"},
	"ui.controls.pad_soft": {"en": "D-Pad Down / Stick Down", "zh_CN": "十字键下 / 摇杆下", "ja": "十字キー下 / スティック下", "pt_BR": "Dir. Baixo / Analóg. Baixo"},
	"ui.controls.pad_hard": {"en": "D-Pad Up / Y", "zh_CN": "十字键上 / Y", "ja": "十字キー上 / Y", "pt_BR": "Dir. Cima / Y"},
	"ui.controls.pad_pause": {"en": "Start", "zh_CN": "Start", "ja": "Start", "pt_BR": "Start"},
	# Stage clear headlines (12)
	"clear.0": {"en": "FEVER BROKEN!", "zh_CN": "高烧已退！", "ja": "解熱完了！", "pt_BR": "FEBRE BAIXOU!"},
	"clear.1": {"en": "BOTTLE CLEAR!", "zh_CN": "清空药瓶！", "ja": "ボトルクリア！", "pt_BR": "FRASCO LIMPO!"},
	"clear.2": {"en": "STERILIZED!", "zh_CN": "彻底灭菌！", "ja": "完全滅菌！", "pt_BR": "ESTERILIZADO!"},
	"clear.3": {"en": "OUTBREAK CONTAINED!", "zh_CN": "疫情受控！", "ja": "感染封じ込め！", "pt_BR": "SURTO CONTIDO!"},
	"clear.4": {"en": "CLEAN BILL!", "zh_CN": "恢复健康！", "ja": "健康診断クリア！", "pt_BR": "LIBERADO!"},
	"clear.5": {"en": "ALL CLEAR, DOC!", "zh_CN": "全部清除，医生！", "ja": "オールクリア！", "pt_BR": "TUDO LIMPO, DOUTOR!"},
	"clear.6": {"en": "NEGATIVE TEST!", "zh_CN": "检测阴性！", "ja": "検査結果：陰性！", "pt_BR": "TESTE NEGATIVO!"},
	"clear.7": {"en": "PATHOGENS PURGED!", "zh_CN": "病原已清！", "ja": "病原体一掃！", "pt_BR": "PATÓGENOS ELIMINADOS!"},
	"clear.8": {"en": "FULL RECOVERY!", "zh_CN": "完全康复！", "ja": "完全回復！", "pt_BR": "RECUPERAÇÃO TOTAL!"},
	"clear.9": {"en": "SAMPLE CLEARED!", "zh_CN": "样本净化！", "ja": "サンプル浄化！", "pt_BR": "AMOSTRA LIMPA!"},
	"clear.10": {"en": "CURED!", "zh_CN": "治愈！", "ja": "完治！", "pt_BR": "CURADO!"},
	"clear.11": {"en": "IMMUNITY BUILT!", "zh_CN": "免疫建立！", "ja": "免疫獲得！", "pt_BR": "IMUNIDADE ATIVA!"},
	# Lab Notes: 20 viruses (title, fact, science)
	"lab.0.title": {"en": "SARS-COV-2", "zh_CN": "新冠病毒", "ja": "SARS-CoV-2", "pt_BR": "SARS-COV-2"},
	"lab.0.fact": {"en": "Wears club-shaped spike proteins to latch onto host cells, earning its crown-like coronavirus name.", "zh_CN": "表面布满棒状刺突蛋白用于吸附宿主细胞，外形如皇冠，因此得名冠状病毒。", "ja": "王冠のようなスパイクタンパク質で宿主細胞に結合します。", "pt_BR": "Usa proteínas spike em forma de coroa para se prender às células."},
	"lab.0.sci": {"en": "Soap molecules wedge into its fatty envelope and break it apart in ~20 seconds.", "zh_CN": "肥皂分子能插入其脂质包膜，约 20 秒即可将其瓦解。", "ja": "石けん分子が脂質の膜を壊し、約20秒で不活化します。", "pt_BR": "O sabão quebra seu envelope gorduroso em cerca de 20 segundos."},
	"lab.1.title": {"en": "INFLUENZA A", "zh_CN": "甲型流感病毒", "ja": "インフルエンザA", "pt_BR": "INFLUENZA A"},
	"lab.1.fact": {"en": "Uses H spikes to enter cells and N stalks to escape, inspiring names like H1N1 and H3N2.", "zh_CN": "依靠 H 刺突侵入细胞、N 酶释放出去，因此以 H1N1、H3N2 等命名。", "ja": "Hで侵入しNで脱出するため、H1N1のように名付けられます。", "pt_BR": "Usa espículas H para entrar e N para sair, gerando nomes como H1N1."},
	"lab.1.sci": {"en": "Small copying typos gradually reshape its H/N spikes - called antigenic drift.", "zh_CN": "微小的复制误差会逐步改变其表面蛋白，称为抗原漂移。", "ja": "小さな複製ミスが徐々に形を変える現象を抗原連続変異と呼びます。", "pt_BR": "Pequenos erros de cópia alteram suas espículas: deriva antigênica."},
	"lab.2.title": {"en": "ADENOVIRUS", "zh_CN": "腺病毒", "ja": "アデノウイルス", "pt_BR": "ADENOVÍRUS"},
	"lab.2.fact": {"en": "Packs its DNA inside a sturdy 20-sided icosahedron tipped with knobbed docking fibers.", "zh_CN": "将 DNA 包裹在坚固的二十面体衣壳中，顶点长有球头对接纤维。", "ja": "頑丈な正二十面体の殻にDNAを収め、突起で細胞につかまります。", "pt_BR": "Guarda seu DNA em um capsídeo resistente de 20 faces com fibras."},
	"lab.2.sci": {"en": "Non-enveloped capsids resist drying and alcohol, lasting longer on dry surfaces.", "zh_CN": "无包膜衣壳耐干燥、耐酒精，在物体表面存活时间更长。", "ja": "膜を持たないため乾燥やアルコールに強く、長く残ります。", "pt_BR": "Sem envelope lipídico, resiste ao álcool e dura mais em superfícies."},
	"lab.3.title": {"en": "RHINOVIRUS", "zh_CN": "鼻病毒", "ja": "ライノウイルス", "pt_BR": "RINOVÍRUS"},
	"lab.3.fact": {"en": "The leading cause of the common cold; it thrives in the slightly cooler air of your nasal passages.", "zh_CN": "普通感冒的主要元凶，偏爱鼻腔里略微凉爽的环境。", "ja": "風邪の主な原因で、少し涼しい鼻腔内を好んで増えます。", "pt_BR": "Principal causa do resfriado comum; prefere o ar mais frio do nariz."},
	"lab.3.sci": {"en": "Over 160 rhinovirus types circulate, which is why colds keep coming back.", "zh_CN": "超过 160 种鼻病毒同时流行，所以感冒总是反复来袭。", "ja": "160種以上が存在するため、風邪は何度もくり返します。", "pt_BR": "Existem mais de 160 tipos, por isso os resfriados sempre voltam."},
	"lab.4.title": {"en": "NOROVIRUS", "zh_CN": "诺如病毒", "ja": "ノロウイルス", "pt_BR": "NOROVÍRUS"},
	"lab.4.fact": {"en": "Extremely contagious and hardy on surfaces; just a handful of viral particles can spark an outbreak.", "zh_CN": "传染性极强且在表面极为顽固，寥寥数个颗粒就能引发传播。", "ja": "感染力と耐久性が非常に高く、ごく少量で流行を起こします。", "pt_BR": "Muito contagioso e resistente; poucas partículas bastam para um surto."},
	"lab.4.sci": {"en": "Alcohol hand gel struggles against its tough shell; soap and water work best.", "zh_CN": "酒精凝胶难以破坏其坚硬外壳，肥皂加流动水洗手最有效。", "ja": "アルコールが効きにくいため、石けんと流水の手洗いが有効です。", "pt_BR": "Álcool em gel tem pouca eficácia; água e sabão funcionam melhor."},
	"lab.5.title": {"en": "ROTAVIRUS", "zh_CN": "轮状病毒", "ja": "ロタウイルス", "pt_BR": "ROTAVÍRUS"},
	"lab.5.fact": {"en": "Named after the Latin word for wheel because its double-layered capsid looks like a spoked tire.", "zh_CN": "因双层衣壳酷似带辐条的车轮，取自拉丁语“轮子”而得名。", "ja": "二重の殻が車輪のように見えることからラテン語で名付けられました。", "pt_BR": "Nomeado em latim por parecer uma roda com raios em seu capsídeo."},
	"lab.5.sci": {"en": "Young kids gain broader protection after repeated mild encounters early in life.", "zh_CN": "幼儿在早期多次轻微接触后会逐渐建立更广泛的免疫力。", "ja": "幼少期の経験やワクチンで徐々に幅広い免疫が育ちます。", "pt_BR": "Crianças ganham proteção ampla após exposições leves e vacinação."},
	"lab.6.title": {"en": "MEASLES", "zh_CN": "麻疹病毒", "ja": "麻疹ウイルス", "pt_BR": "SARAMPO"},
	"lab.6.fact": {"en": "One of the most contagious human viruses known, with an R0 estimated between 12 and 18.", "zh_CN": "已知传染性最强的人类病毒之一，基本传染数 R0 高达 12 至 18。", "ja": "最も感染力が強いウイルスの一つで、R0は12〜18とされます。", "pt_BR": "Um dos vírus mais contagiosos conhecidos, com R0 entre 12 e 18."},
	"lab.6.sci": {"en": "Herd immunity needs ~95% coverage to break measles' ultra-fast transmission.", "zh_CN": "群体免疫需要约 95% 的接种率才能阻断其极速传播。", "ja": "集団免疫には約95%の接種率が必要とされています。", "pt_BR": "A imunidade coletiva exige cerca de 95% de cobertura vacinal."},
	"lab.7.title": {"en": "MUMPS", "zh_CN": "腮腺炎病毒", "ja": "おたふくかぜ", "pt_BR": "CAXUMBA"},
	"lab.7.fact": {"en": "Targets salivary glands and spreads through respiratory droplets; sharply reduced by the MMR vaccine.", "zh_CN": "侵袭唾液腺并经飞沫传播，MMR 疫苗已大幅降低其发病率。", "ja": "唾液腺に感染して飛沫で広がり、ワクチンで大幅に減少しました。", "pt_BR": "Ataca as glândulas salivares; muito reduzida pela vacina tríplice."},
	"lab.7.sci": {"en": "Infected cells release interferons to warn nearby glands to lock down early.", "zh_CN": "受感染细胞会释放干扰素，提醒周围腺体及早设防。", "ja": "感染細胞はインターフェロンを放出して周囲に危険を知らせます。", "pt_BR": "Células infectadas liberam interferons para alertar as vizinhas."},
	"lab.8.title": {"en": "RUBELLA", "zh_CN": "风疹病毒", "ja": "風疹ウイルス", "pt_BR": "RUBÉOLA"},
	"lab.8.fact": {"en": "Also called German measles; usually mild in kids, it is kept in check worldwide through vaccination.", "zh_CN": "又称德国麻疹，儿童感染通常较轻，全球通过疫苗有效控制。", "ja": "子どもでは比較的軽い症状ですが、ワクチンで世界的に抑えられています。", "pt_BR": "Geralmente leve em crianças; controlada no mundo todo por vacina."},
	"lab.8.sci": {"en": "Memory B and T cells stay on patrol for decades after childhood immunization.", "zh_CN": "童年接种后，记忆 B/T 细胞会持续巡逻守护数十年。", "ja": "接種後も記憶B/T細胞が何十年も見回りを続けます。", "pt_BR": "Células B e T de memória patrulham o corpo por décadas."},
	"lab.9.title": {"en": "RABIES", "zh_CN": "狂犬病病毒", "ja": "狂犬病ウイルス", "pt_BR": "RAIVA"},
	"lab.9.fact": {"en": "Has an unmistakable bullet-shaped rhabdovirus profile and travels silently along nerve pathways.", "zh_CN": "呈标志性的子弹状外形，沿神经通路悄然向中枢移动。", "ja": "特徴的な弾丸型の姿をしており、神経に沿って静かに移動します。", "pt_BR": "Tem formato de bala e viaja silenciosamente pelos nervos."},
	"lab.9.sci": {"en": "Traveling inside nerves lets rabies dodge bloodborne antibodies until late stages.", "zh_CN": "藏身神经内部使其在早期得以避开血液中的抗体追击。", "ja": "神経内を進むため、血液中の抗体に見つかりにくい性質があります。", "pt_BR": "Viajar pelos nervos ajuda o vírus a evitar anticorpos no sangue."},
	"lab.10.title": {"en": "DENGUE", "zh_CN": "登革热病毒", "ja": "デングウイルス", "pt_BR": "DENGUE"},
	"lab.10.fact": {"en": "A mosquito-borne flavivirus with four serotypes, thriving in warm tropical climates worldwide.", "zh_CN": "由蚊媒传播的黄病毒，共有四种血清型，盛行于温暖热带地区。", "ja": "蚊が媒介する4つの型があり、温暖な熱帯地域で流行します。", "pt_BR": "Transmitida por mosquitos em quatro sorotipos, comum nos trópicos."},
	"lab.10.sci": {"en": "Mosquito-borne viruses expand when warm wet weather boosts breeding pools.", "zh_CN": "温暖潮湿天气增多积水，会助长蚊媒病毒扩张。", "ja": "高温多湿の時期に水たまりが増えると繁殖が広がります。", "pt_BR": "Calor e chuva aumentam criadouros e expandem a transmissão."},
	"lab.11.title": {"en": "ZIKA", "zh_CN": "寨卡病毒", "ja": "ジカウイルス", "pt_BR": "ZIKA"},
	"lab.11.fact": {"en": "First identified in Uganda's Zika Forest in 1947; spread primarily by daytime-biting Aedes mosquitoes.", "zh_CN": "1947 年首次发现于乌干达寨卡森林，主要经白昼叮咬的伊蚊传播。", "ja": "1947年にウガンダのジカ森で発見され、主に昼活動する蚊が運びます。", "pt_BR": "Descoberto em Uganda em 1947; transmitido pelo mosquito Aedes."},
	"lab.11.sci": {"en": "Vector control focuses on removing standing water where Aedes larvae hatch.", "zh_CN": "防控核心是清除积水，切断伊蚊幼虫滋生地。", "ja": "対策の基本はボウフラが育つ水たまりをなくすことです。", "pt_BR": "O controle foca em eliminar água parada onde as larvas nascem."},
	"lab.12.title": {"en": "POLIOVIRUS", "zh_CN": "脊灰病毒", "ja": "ポリオウイルス", "pt_BR": "POLIOVÍRUS"},
	"lab.12.fact": {"en": "A tiny non-enveloped enterovirus brought to the brink of global eradication by vaccination campaigns.", "zh_CN": "微小的无包膜肠道病毒，在疫苗推动下已接近全球根除。", "ja": "小さな腸管ウイルスで、ワクチンにより根絶間近まで減りました。", "pt_BR": "Pequeno vírus quase erradicado do mundo por campanhas de vacina."},
	"lab.12.sci": {"en": "Inactivated and oral vaccines cut global polio cases by over 99.9% since 1988.", "zh_CN": "自 1988 年以来，疫苗已使全球脊灰病例下降逾 99.9%。", "ja": "1988年以降、ワクチンにより患者数は99.9%以上減少しました。", "pt_BR": "Vacinas reduziram os casos globais em mais de 99,9% desde 1988."},
	"lab.13.title": {"en": "RSV", "zh_CN": "呼吸道合胞病毒", "ja": "RSウイルス", "pt_BR": "VSR (RSV)"},
	"lab.13.fact": {"en": "Stands for Respiratory Syncytial Virus because it causes infected airway cells to fuse together.", "zh_CN": "因会让受感染的气道细胞融合在一起，故得名合胞病毒。", "ja": "感染した気道の細胞を融合させる性質から名付けられました。", "pt_BR": "Faz as células infectadas das vias aéreas se fundirem."},
	"lab.13.sci": {"en": "Tiny infant airways swell quickly when fused cells shed into mucus linings.", "zh_CN": "婴儿气道细小，融合细胞脱落至黏液层时极易肿胀。", "ja": "乳幼児の細い気道は炎症で腫れやすいため注意が必要です。", "pt_BR": "Vias aéreas de bebês incham rápido com o acúmulo de células."},
	"lab.14.title": {"en": "PARAINFLUENZA", "zh_CN": "副流感病毒", "ja": "パラインフルエンザ", "pt_BR": "PARAINFLUENZA"},
	"lab.14.fact": {"en": "A common respiratory virus unrelated to true flu, known for causing croup in young children.", "zh_CN": "与真流感无关的常见呼吸道病毒，常引起幼儿哮吼。", "ja": "真のインフルエンザとは別種で、子どものクループの原因になります。", "pt_BR": "Vírus respiratório comum, distinto da gripe; causa crupe em crianças."},
	"lab.14.sci": {"en": "Cool, damp night air can calm swollen upper airways during a croup cough.", "zh_CN": "凉爽湿润的夜间空气可缓解哮吼时的上气道肿胀。", "ja": "涼しく湿った空気は上気道の腫れを和らげる助けになります。", "pt_BR": "Ar fresco e úmido ajuda a acalmar as vias aéreas inchadas."},
	"lab.15.title": {"en": "WEST NILE", "zh_CN": "西尼罗河病毒", "ja": "ウエストナイル", "pt_BR": "NILO OCIDENTAL"},
	"lab.15.fact": {"en": "Cycles naturally between birds and mosquitoes; most human infections pass with mild or no symptoms.", "zh_CN": "在鸟类与蚊子间自然循环，多数人类感染为轻症或无症状。", "ja": "鳥と蚊の間で循環し、人の感染は大半が軽症か無症状です。", "pt_BR": "Circula entre aves e mosquitos; geralmente leve em humanos."},
	"lab.15.sci": {"en": "Wild birds amplify the virus silently before mosquitoes bridge it to people.", "zh_CN": "野鸟悄然放大病毒数量，再由蚊子桥接传染给人类。", "ja": "野鳥の中で増えたウイルスが蚊を介して人へ運ばれます。", "pt_BR": "Aves silvestres amplificam o vírus antes de mosquitos transmitirem."},
	"lab.16.title": {"en": "YELLOW FEVER", "zh_CN": "黄热病毒", "ja": "黄熱ウイルス", "pt_BR": "FEBRE AMARELA"},
	"lab.16.fact": {"en": "One of the earliest human viruses discovered; a single vaccine dose can protect for decades.", "zh_CN": "最早被发现的人类病毒之一，接种一剂疫苗即可守护数十年。", "ja": "初期に発見されたウイルスで、1回の接種で長期間予防できます。", "pt_BR": "Um dos primeiros vírus descobertos; uma dose protege por décadas."},
	"lab.16.sci": {"en": "A single live-attenuated shot trains strong immunity against severe liver flares.", "zh_CN": "一剂减毒活疫苗即可训练出强大免疫力抵御重症。", "ja": "生ワクチン1回で重症化を防ぐ強い免疫がつきます。", "pt_BR": "Uma única vacina gera imunidade forte contra quadros graves."},
	"lab.17.title": {"en": "CHIKUNGUNYA", "zh_CN": "基孔肯雅病毒", "ja": "チクングニア", "pt_BR": "CHIKUNGUNYA"},
	"lab.17.fact": {"en": "Its name comes from a Kimakonde word meaning to become contorted, describing its aching joint symptoms.", "zh_CN": "名称源自马孔德语“弯腰扭曲”，形容其引发的剧烈关节痛。", "ja": "関節の痛みで体が曲がるという意味の言葉に由来します。", "pt_BR": "Nome vem do termo para 'ficar encurvado' pelas dores articulares."},
	"lab.17.sci": {"en": "Fever itself speeds up immune cells and helps slow viral copying inside hosts.", "zh_CN": "发热本身能加速免疫细胞运转，并减缓病毒在体内的复制。", "ja": "発熱は免疫細胞を活発にし、ウイルス増殖を抑える働きがあります。", "pt_BR": "A febre acelera células imunes e dificulta a cópia viral."},
	"lab.18.title": {"en": "HEPATITIS A", "zh_CN": "甲型肝炎病毒", "ja": "A型肝炎ウイルス", "pt_BR": "HEPATITE A"},
	"lab.18.fact": {"en": "A hardy liver-targeting virus spread through contaminated food or water and prevented by a vaccine.", "zh_CN": "经受污染食物或水源传播的嗜肝病毒，可通过疫苗预防。", "ja": "汚染された水や食品で広がる肝臓のウイルスで、予防可能です。", "pt_BR": "Afeta o fígado, espalha por água ou comida e tem vacina."},
	"lab.18.sci": {"en": "Because it lacks a fatty coat, heat and chlorination are key to safe water.", "zh_CN": "因缺乏脂质包膜，加热与氯化消毒是保障饮水安全的关键。", "ja": "脂質の膜を持たないため、加熱や塩素消毒が重要です。", "pt_BR": "Sem capa gordurosa, calor e cloro são essenciais para a água."},
	"lab.19.title": {"en": "EPSTEIN-BARR", "zh_CN": "EB病毒", "ja": "EBウイルス", "pt_BR": "EPSTEIN-BARR"},
	"lab.19.fact": {"en": "A herpesvirus carried quietly by most adults worldwide; best known for causing mononucleosis.", "zh_CN": "全球大多数成人静默携带的疱疹病毒，常见于传染性单核细胞增多症。", "ja": "世界中の成人の多くが保有するヘルペスウイルスの一種です。", "pt_BR": "Herpesvírus presente na maioria dos adultos; causa mononucleose."},
	"lab.19.sci": {"en": "Latent herpesviruses tuck DNA away quietly, waking up when immunity dips.", "zh_CN": "潜伏性疱疹病毒会藏起 DNA，在免疫力下降时苏醒。", "ja": "潜伏するDNAは免疫が下がったときに再び目覚めます。", "pt_BR": "Esconde seu DNA e desperta quando a imunidade baixa."},
	# General tips (12)
	"tip.0": {"en": "Match 4 antiviral doses of the same color to neutralize a strain.", "zh_CN": "将 4 个同色抗病毒胶囊连成一线即可中和菌株。", "ja": "同じ色を4つ揃えてウイルスを無力化しよう。", "pt_BR": "Combine 4 doses da mesma cor para neutralizar a cepa."},
	"tip.1": {"en": "Only virus clears, chains, and multi-line combos heat the Fever Meter.", "zh_CN": "只有消除病毒、连锁与多重消除才会提升狂热值。", "ja": "ウイルス消去や連鎖でフィーバーゲージが上昇！", "pt_BR": "Só vírus, combos e cadeias aquecem o medidor de Febre."},
	"tip.2": {"en": "Hit 50% fever for 2x score! Drop speed ramps up as heat climbs.", "zh_CN": "狂热达 50% 分数翻倍！热度越高下落越快。", "ja": "50%以上でスコア2倍！熱が上がるほど落下も高速化。", "pt_BR": "50% de Febre dobra os pontos! A velocidade sobe junto."},
	"tip.3": {"en": "At 100% fever, earn a 1x1 Antibody Orb to wipe one whole strain.", "zh_CN": "狂热满 100% 获得抗体球，一键清除整种颜色。", "ja": "100%で抗体オーブ獲得！1色すべてを一掃します。", "pt_BR": "Em 100%, ganhe um Orbe de Anticorpo para limpar uma cor."},
	"tip.4": {"en": "Antibody priority: down, up, left, right. Miss all four = WHIFF!", "zh_CN": "抗体判定顺序：下、上、左、右。四向全空则失误！", "ja": "抗体の判定順：下→上→左→右。周囲が空だと不発！", "pt_BR": "Prioridade: baixo, cima, esq, dir. Sem alvo = ERRO!"},
	"tip.5": {"en": "Rotate or slide a grounded pill to stall lock delay for tight tucks.", "zh_CN": "着地时旋转或平移可延长锁定时间，轻松卡位！", "ja": "着地中に回転・移動すると固定を遅らせられます。", "pt_BR": "Gire ou deslize ao tocar o fundo para ajustar o encaixe."},
	"tip.6": {"en": "Chains count even on pill-only follow-up clears, heating the meter!", "zh_CN": "纯胶囊的后续连锁同样计入连击并加热狂热值！", "ja": "カプセルだけの追撃でも連鎖になりゲージ上昇！", "pt_BR": "Cadeias de cápsulas também aquecem a Febre!"},
	"tip.7": {"en": "Antibody wipes never refill fever - earn the next one with skill.", "zh_CN": "抗体清屏不会回充狂热值，下一发靠实力攒！", "ja": "抗体消去ではゲージは溜まりません。実力で次を狙おう。", "pt_BR": "Limpeza com Anticorpo não recarrega a Febre."},
	"tip.8": {"en": "Watch the viruses: only ones that would actually clear freak out!", "zh_CN": "留意病毒表情：只有即将被消除的才会慌张！", "ja": "今すぐ消える予定のウイルスだけが慌てて震えます！", "pt_BR": "Só os vírus prestes a sumir entram em pânico!"},
	"tip.9": {"en": "Hard drop with Space (or D-Pad Up / Y) for instant placement.", "zh_CN": "按空格（或十字键上 / Y）瞬间下落。", "ja": "スペース（十字キー上 / Y）で即座に落下！", "pt_BR": "Use Espaço (ou Dir. Cima / Y) para queda rápida."},
	"tip.10": {"en": "Watch the Petri dish: each strain pops out once fully eradicated!", "zh_CN": "观察培养皿：彻底根除的菌株会被弹出！", "ja": "シャーレに注目！根絶したウイルスは消えていきます。", "pt_BR": "Veja a placa de Petri: cada cepa sai ao ser erradicada!"},
	"tip.11": {"en": "You can spin vertical into the neck - just clear a match or lose!", "zh_CN": "瓶口也可竖向旋转——若无消除则直接溢出！", "ja": "ボトルの首でも縦回転可能。揃えなければ即アウト！", "pt_BR": "Dá para girar no gargalo — combine ou perca!"},
	# Mode tips (keyed by mode enum 1..6)
	"mtip.1.0": {"en": "Play what you're dealt when it fits; save rotation rerolls for dead drops!", "zh_CN": "合适就直接放，把旋转变色留给救场时刻！", "ja": "合う時はそのまま置き、回転変色はピンチ用に温存。", "pt_BR": "Guarde as rotações de cor para quando precisar salvar a jogada!"},
	"mtip.1.1": {"en": "Horizontal placements are faster to read under pressure than vertical ones.", "zh_CN": "高压下横放比竖放更容易预判连锁。", "ja": "焦っている時は縦より横置きの方が読みやすい。", "pt_BR": "Peças na horizontal são mais fáceis de ler sob pressão."},
	"mtip.2.0": {"en": "Each Antibody wipe erases an entire color - the bottle gets cleaner fast!", "zh_CN": "每次抗体清屏都会清空一整色，瓶身迅速清爽！", "ja": "抗体1発で1色まるごと消去！一気にスッキリ。", "pt_BR": "Cada Anticorpo limpa uma cor inteira rapidamente!"},
	"mtip.2.1": {"en": "Even pill-only 4-matches charge Fever here, so keep clearing to survive.", "zh_CN": "此模式下纯胶囊四连也能充能狂热值！", "ja": "このモードはカプセルだけでもフィーバー上昇！", "pt_BR": "Aqui até cápsulas carregam Febre — continue limpando!"},
	"mtip.3.0": {"en": "Stage groups of 3 first, then bridge them together in one big clear!", "zh_CN": "先铺好 3 格小堆，再一举桥接大片消除！", "ja": "3つの塊を準備してから一気に橋渡しで消そう！", "pt_BR": "Monte grupos de 3 e conecte tudo em uma grande limpeza!"},
	"mtip.3.1": {"en": "Bent L and T shapes count too - weave around blocked viruses.", "zh_CN": "L 形与 T 形同样有效，绕开阻挡灵活连接！", "ja": "L字やT字もOK！邪魔なウイルスを回り込もう。", "pt_BR": "Formas em L e T também contam — contorne vírus bloqueados."},
	"mtip.4.0": {"en": "Play near the top in late levels - don't let the side columns overflow!", "zh_CN": "后期尽量控住高位，别让两侧列溢出！", "ja": "終盤は高さを意識！両端の列から溢れないように。", "pt_BR": "Jogue perto do topo — não deixe as laterais transbordarem!"},
	"mtip.4.1": {"en": "Watch the Tide counter so a bottom surge doesn't push you into the neck.", "zh_CN": "紧盯菌潮倒计时，防备底部上涨顶进瓶口。", "ja": "ライジングのカウントを確認して急な押し上げに備えよう。", "pt_BR": "Fique de olho na maré para não ser empurrado ao gargalo."},
	"mtip.5.0": {"en": "Think in columns and clear underneath to let awkward L-pieces drop!", "zh_CN": "按列布局，从下方挖空让 L 形胶囊顺利坠落！", "ja": "列を意識し、下から消してL字を落とし込もう！", "pt_BR": "Pense em colunas e limpe embaixo para encaixar os Ls!"},
	"mtip.5.1": {"en": "Stay patient with messy stacks - horizontal clears set up surprise chains.", "zh_CN": "面对乱堆别急，横向消除常能引出意外连锁。", "ja": "崩れた盤面も焦らず横消しで連鎖を狙おう。", "pt_BR": "Tenha paciência — limpezas horizontais criam ótimas cadeias."},
	"mtip.6.0": {"en": "Eradicate DIVIDING strains first before mitosis floods the bottle!", "zh_CN": "优先清除分裂菌株，防止有丝分裂铺满瓶子！", "ja": "分裂するウイルスを最優先で消去しよう！", "pt_BR": "Elimine cepas DIVISORAS antes que encham o frasco!"},
	"mtip.6.1": {"en": "ARMORED viruses take two hits; IMMUNE strains ignore Antibody Orbs.", "zh_CN": "装甲病毒需消除两次；免疫菌株无视抗体球。", "ja": "装甲は2回必要、免疫種は抗体オーブが効きません。", "pt_BR": "BLINDADOS levam 2 golpes; IMUNES ignoram Anticorpos."},
	# Multiplayer HUD & Interstitials
	"ui.mp.go": {"en": "GO!", "zh_CN": "开始！", "ja": "スタート！", "pt_BR": "VAI!"},
	"ui.mp.round_upper": {"en": "ROUND %d", "zh_CN": "第 %d 回合", "ja": "ラウンド %d", "pt_BR": "RODADA %d"},
	"ui.mp.bo5_sub": {"en": "Best of 5\nLevel %d\n%s", "zh_CN": "五局三胜\n第 %d 关\n%s", "ja": "5本先取\nレベル %d\n%s", "pt_BR": "Melhor de 5\nFase %d\n%s"},
	"ui.mp.online_bo5_sub": {"en": "Online Bo5\nLevel %d\n%s", "zh_CN": "联机五局三胜\n第 %d 关\n%s", "ja": "オンライン5本\nレベル %d\n%s", "pt_BR": "Online Md5\nFase %d\n%s"},
	"ui.mp.next": {"en": "NEXT", "zh_CN": "下一个", "ja": "ネクスト", "pt_BR": "PRÓX."},
	"ui.mp.fever": {"en": "FEVER", "zh_CN": "狂热", "ja": "フィーバー", "pt_BR": "FEBRE"},
	"ui.mp.viruses": {"en": "VIRUSES", "zh_CN": "病毒", "ja": "ウイルス", "pt_BR": "VÍRUS"},
	"ui.mp.score": {"en": "SCORE", "zh_CN": "分数", "ja": "スコア", "pt_BR": "PONTOS"},
	"ui.mp.incoming": {"en": "INCOMING x%d", "zh_CN": "来袭 x%d", "ja": "攻撃 x%d", "pt_BR": "ATAQUE x%d"},
	"ui.mp.you": {"en": "YOU", "zh_CN": "你", "ja": "あなた", "pt_BR": "VOCÊ"},
	"ui.mp.waiting": {"en": "Waiting...", "zh_CN": "等待中...", "ja": "待機中...", "pt_BR": "Aguardando..."},
	"ui.mp.p1": {"en": "Player 1", "zh_CN": "玩家 1", "ja": "プレイヤー 1", "pt_BR": "Jogador 1"},
	"ui.mp.p2": {"en": "Player 2", "zh_CN": "玩家 2", "ja": "プレイヤー 2", "pt_BR": "Jogador 2"},
	"ui.mp.p1_wins": {"en": "PLAYER 1 WINS!", "zh_CN": "玩家 1 获胜！", "ja": "プレイヤー 1 勝利！", "pt_BR": "JOGADOR 1 VENCEU!"},
	"ui.mp.p2_wins": {"en": "PLAYER 2 WINS!", "zh_CN": "玩家 2 获胜！", "ja": "プレイヤー 2 勝利！", "pt_BR": "JOGADOR 2 VENCEU!"},
	"ui.mp.match_victory": {"en": "MATCH VICTORY!", "zh_CN": "对局胜利！", "ja": "マッチ勝利！", "pt_BR": "VITÓRIA!"},
	"ui.mp.cpu_wins_match": {"en": "CPU WINS MATCH", "zh_CN": "人机获胜", "ja": "CPUの勝利", "pt_BR": "CPU VENCEU"},
	"ui.mp.round_winner": {"en": "ROUND %d: %s", "zh_CN": "第 %d 回合：%s", "ja": "ラウンド %d：%s", "pt_BR": "RODADA %d: %s"},
	"ui.mp.round_won": {"en": "ROUND %d WON!", "zh_CN": "第 %d 回合胜利！", "ja": "ラウンド %d 勝利！", "pt_BR": "RODADA %d VENCIDA!"},
	"ui.mp.round_lost": {"en": "ROUND %d LOST", "zh_CN": "第 %d 回合失利", "ja": "ラウンド %d 敗北", "pt_BR": "RODADA %d PERDIDA"},
	"ui.mp.cleared_first": {"en": "%s cleared the bottle first!", "zh_CN": "%s 率先清空药瓶！", "ja": "%s が先にクリア！", "pt_BR": "%s limpou o frasco primeiro!"},
	"ui.mp.overflowed": {"en": "%s bottle overflowed!", "zh_CN": "%s 的药瓶溢出了！", "ja": "%s のボトルが溢れた！", "pt_BR": "O frasco de %s transbordou!"},
	"ui.mp.you_cleared": {"en": "You cleared the bottle first!", "zh_CN": "你率先清空了药瓶！", "ja": "先にボトルをクリア！", "pt_BR": "Você limpou o frasco primeiro!"},
	"ui.mp.you_overflow": {"en": "Your bottle overflowed!", "zh_CN": "你的药瓶溢出了！", "ja": "ボトルが溢れました！", "pt_BR": "Seu frasco transbordou!"},
	"ui.mp.cpu_cleared": {"en": "CPU cleared the bottle first!", "zh_CN": "人机率先清空药瓶！", "ja": "CPUが先にクリア！", "pt_BR": "A CPU limpou primeiro!"},
	"ui.mp.cpu_overflow": {"en": "CPU bottle overflowed!", "zh_CN": "人机的药瓶溢出了！", "ja": "CPUのボトルが溢れた！", "pt_BR": "O frasco da CPU transbordou!"},
	"ui.mp.starting_rematch": {"en": "Starting rematch...", "zh_CN": "正在开始重赛...", "ja": "再戦を開始中...", "pt_BR": "Iniciando revanche..."},
	"ui.mp.starting_next": {"en": "Starting next round...", "zh_CN": "正在开始下一回合...", "ja": "次のラウンドを開始中...", "pt_BR": "Iniciando próxima rodada..."},
	"ui.mp.online_error": {"en": "ONLINE ERROR", "zh_CN": "联机错误", "ja": "オンラインエラー", "pt_BR": "ERRO ONLINE"},
	"ui.music.now_playing": {"en": "Now Playing: %s", "zh_CN": "正在播放：%s", "ja": "再生中：%s", "pt_BR": "Tocando: %s"},
	"ui.common.or": {"en": "or", "zh_CN": "或", "ja": "／", "pt_BR": "ou"},
	"ui.victory.title": {"en": "LAB CLEARED!", "zh_CN": "实验室通关！", "ja": "ラボクリア！", "pt_BR": "LAB LIMPO!"},
	"ui.victory.demo_title": {"en": "DEMO COMPLETE!", "zh_CN": "试玩通关！", "ja": "体験版クリア！", "pt_BR": "DEMO CONCLUÍDA!"},
	"ui.victory.press_any": {"en": "Press any key to continue", "zh_CN": "按任意键继续", "ja": "任意のキーを押して続行", "pt_BR": "Pressione qualquer tecla"},
	"ui.victory.wishlist": {"en": "Wishlist on Steam", "zh_CN": "在 Steam 加入愿望单", "ja": "Steamでウィッシュリスト登録", "pt_BR": "Deseje no Steam"},
	# Soundtrack descriptions (titles stay in English as standard)
	"track.bedside_boogie.desc": {"en": "Warm ward funk & bouncy pulse", "zh_CN": "温暖病房放克与轻快律动", "ja": "温かい病棟ファンク＆弾むビート", "pt_BR": "Funk aconchegante e pulso animado"},
	"track.night_shift.desc": {"en": "3 AM hum & steady bassline", "zh_CN": "凌晨三点的嗡鸣与稳健低音", "ja": "午前3時の静寂と堅実なベース", "pt_BR": "Zumbido das 3h e baixo constante"},
	"track.code_blue.desc": {"en": "Urgent telemetry arpeggios", "zh_CN": "急促的监护仪琶音", "ja": "緊迫した心電図アルペジオ", "pt_BR": "Arpejos urgentes de monitor"},
	"track.petri_party.desc": {"en": "Upbeat lab synthpop", "zh_CN": "活力四射的实验室合成流行", "ja": "ノリノリのラボ・シンセポップ", "pt_BR": "Synthpop animado de laboratório"},
	"track.fever_dream.desc": {"en": "Hazy chimes into overdrive", "zh_CN": "迷离风铃转入高能过载", "ja": "幻想的なチャイムから暴走モードへ", "pt_BR": "Sinos nebulosos até a sobrecarga"},
	"track.darkfield.desc": {"en": "Deep-focus minor key", "zh_CN": "深度专注的小调氛围", "ja": "集中力を高めるマイナー調", "pt_BR": "Tom menor de foco profundo"},
	"track.cold_centrifuge.desc": {"en": "High-RPM 16th-note spin", "zh_CN": "高速旋转的十六分音符", "ja": "高速回転する16分音符ビート", "pt_BR": "Giro acelerado em semicolcheias"},
	"track.pipette_noir.desc": {"en": "Smoky detective organ", "zh_CN": "烟雾缭绕的侦探风琴", "ja": "スモーキーな探偵オルガン", "pt_BR": "Órgão misterioso de detetive"},
	"track.agar_groove.desc": {"en": "Rubber-bass culture bounce", "zh_CN": "弹性贝斯与培养皿律动", "ja": "バウンス感のあるベースグルーヴ", "pt_BR": "Grave elástico e balanço leve"},
	"track.gram_stain.desc": {"en": "Violet chiptune & sharp brass", "zh_CN": "紫色芯片音乐与利落铜管", "ja": "鮮烈なチップチューン＆ブラス", "pt_BR": "Chiptune violeta e metais fortes"},
	"track.phase_contrast.desc": {"en": "Dual-oscillator shimmer", "zh_CN": "双振荡器微光共振", "ja": "デュアルオシレーターのきらめき", "pt_BR": "Brilho de oscilador duplo"},
	"track.quorum_sensing.desc": {"en": "Swarming call-and-response", "zh_CN": "菌群呼应的对位节奏", "ja": "群れのように響き合うコール＆レスポンス", "pt_BR": "Chamada e resposta em enxame"},
	"track.autoclave.desc": {"en": "Steaming industrial beats", "zh_CN": "蒸汽弥漫的工业节拍", "ja": "蒸気あふれるインダストリアルビート", "pt_BR": "Batidas industriais a vapor"},
	"track.lysosome.desc": {"en": "Punchy acid bassline", "zh_CN": "极具冲击力的酸性低音", "ja": "パンチのあるアシッドベース", "pt_BR": "Linha de baixo ácida e forte"},
	"track.cold_storage.desc": {"en": "Crystalline -80C FM bells", "zh_CN": "零下80度的晶莹FM铃音", "ja": "-80℃の透き通るFMベル", "pt_BR": "Sinos FM cristalinos a -80°C"},
	"track.titer_check.desc": {"en": "Methodical lab-bench rhythm", "zh_CN": "有条不紊的实验台节奏", "ja": "几帳面な実験台のリズム", "pt_BR": "Ritmo metódico de bancada"},
	"track.ribosome_rush.desc": {"en": "Rapid-fire chain arps", "zh_CN": "连珠炮般的连锁琶音", "ja": "高速連射のチェーンアルペジオ", "pt_BR": "Arpejos rápidos em cadeia"},
	"track.biohazard_waltz.desc": {"en": "3/4 hazmat carnival sway", "zh_CN": "三拍子生化嘉年华摇曳", "ja": "3/4拍子のバイオハザードワルツ", "pt_BR": "Valsa 3/4 de carnaval biológico"},
	"track.serum_9.desc": {"en": "Neon late-game arcade drive", "zh_CN": "霓虹终局街机疾驰", "ja": "ネオン輝く終盤アーケード疾走", "pt_BR": "Energia arcade neon de reta final"},
	"track.slide_prep.desc": {"en": "Crisp morning warmup", "zh_CN": "清爽晨间热身旋律", "ja": "爽やかな朝のウォームアップ", "pt_BR": "Aquecimento matinal leve"},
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
