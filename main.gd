extends Control
## ライトニングバイク - デッキ構築型ローグライクカードゲーム
## 速度は「クリア目標」。カードのコストは新要素「エンジン温度」で管理する。

const SAVE_PATH := "user://lightning_bike.cfg"
const VERSION := "1.2.4"
const UPDATE_API_URL := "https://api.github.com/repos/hachiEtia/lightning-bike/releases/latest"
const RELEASES_URL := "https://github.com/hachiEtia/lightning-bike/releases/latest"
const HAND_SIZE := 5
const DECK_SIZE := 30
const MAX_COPIES := 3
const TIER_WEAK: Array = ["accel", "slip", "pit", "tune", "slug", "spark", "feather", "chibi", "coolant", "topcycle"]
const TIER_STRONG: Array = ["nitro", "overheat", "allout", "twin", "redzone", "gamble", "recycle", "lastgear", "watercool", "pitload", "heatex"]
const TIER_NAMES: Array = ["弱", "普通", "強"]
const TIER_COLORS: Array = [Color(0.62, 0.62, 0.66), Color(0.4, 0.62, 1.0), Color(1.0, 0.84, 0.3)]

# ---------------------------------------------------------------- カード定義
# gain: 基本の速度増加 / draw: ドロー枚数 / buff: このステージ中の効果強化
# junk_add: デッキに加わるスラグ / special: 特殊効果ID
const CARDS := {
	"accel":   {"name": "アクセル", "cost": 1, "gain": 4, "draw": 0, "buff": 0, "junk_add": 0, "special": "", "desc": "速度+4。デメリットなしの基本カード。"},
	"gear":    {"name": "ギアアップ", "cost": 2, "gain": 8, "draw": 0, "buff": 0, "junk_add": 0, "special": "", "desc": "速度+8。堅実な中核。"},
	"slip":    {"name": "スリップストリーム", "cost": 1, "gain": 0, "draw": 1, "buff": 0, "junk_add": 0, "special": "slipbonus", "desc": "1枚ドロー。コンボ3以上なら追加で1枚ドロー。"},
	"nib":     {"name": "小回りターン", "cost": 1, "gain": 4, "draw": 0, "buff": 0, "junk_add": 0, "special": "discount1", "desc": "速度+4。次のカードの熱コスト-2。"},
	"tune":    {"name": "エンジン調整", "cost": 1, "gain": 0, "draw": 2, "buff": 0, "junk_add": 0, "special": "purge", "desc": "2枚ドロー。手札のスラグを全て除去する。"},
	"recover": {"name": "リカバリー走行", "cost": 1, "gain": 0, "draw": 2, "buff": 0, "junk_add": 0, "special": "", "desc": "2枚ドロー。立て直し用。"},
	"chain":   {"name": "チェーンドライブ", "cost": 2, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "chain", "desc": "速度 +(4+コンボ数×2)。コンボの要。"},
	"wind":    {"name": "風読みアシスト", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "wind", "desc": "速度 +(3+効果強化×2)。強化が溜まるほど伸びる。"},
	"draft":   {"name": "ドラフトブースト", "cost": 2, "gain": 6, "draw": 0, "buff": 0, "junk_add": 0, "special": "draft", "desc": "速度+6。直前のカードの速度増加が7以上なら追加で+6。"},
	"pit":     {"name": "ピットイン", "cost": 0, "gain": 0, "draw": 1, "buff": 0, "junk_add": 0, "cool": 12, "special": "", "desc": "熱0。1枚ドロー、温度-12。"},
	"turbo":   {"name": "過給ターボ", "cost": 2, "gain": 0, "draw": 0, "buff": 1, "junk_add": 0, "special": "", "desc": "このステージ中、速度増加効果+1（累積）。"},
	"wallride": {"name": "ウォールライド", "cost": 3, "gain": 9, "draw": 0, "buff": 0, "junk_add": 0, "special": "discount2", "desc": "速度+9。次のカードの熱コスト-4。"},
	"nitro":   {"name": "ニトロ噴射", "cost": 4, "gain": 14, "draw": 0, "buff": 0, "junk_add": 1, "special": "", "desc": "速度+14。ただしデッキにスラグ1枚が混ざる。"},
	"scrap":   {"name": "スクラップ覚悟", "cost": 2, "gain": 0, "draw": 0, "buff": 3, "junk_add": 1, "special": "", "desc": "効果強化+3。ただしデッキにスラグ1枚が混ざる。"},
	"gamble":  {"name": "ギャンブルラン", "cost": 3, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "gamble", "desc": "速度 +(4〜18のランダム)。博打。"},
	"burn":    {"name": "バーニングタイヤ", "cost": 2, "gain": 0, "draw": 3, "buff": 0, "junk_add": 0, "special": "", "desc": "3枚ドロー。手札を回すためのカード。"},
	"overheat": {"name": "オーバーヒート", "cost": 5, "gain": 20, "draw": 0, "buff": 0, "junk_add": 2, "special": "", "desc": "速度+20。ただしデッキにスラグ2枚が混ざる。"},
	"allout":  {"name": "フルスロットル", "cost": 5, "gain": 0, "draw": 3, "buff": 2, "junk_add": 0, "special": "", "desc": "3枚ドロー、効果強化+2。最大の準備カード。"},
	"shiftup": {"name": "シフトアップ", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "shiftup", "desc": "速度 +(3+コンボ数)。つなぐほど伸びる連携の起点。"},
	"endless": {"name": "エンドレスギア", "cost": 1, "gain": 0, "draw": 1, "buff": 0, "junk_add": 0, "special": "endless", "desc": "1枚ドロー。コンボ4以上なら追加で1枚ドロー。"},
	"redzone": {"name": "レッドゾーン", "cost": 3, "gain": 6, "draw": 0, "buff": 0, "junk_add": 0, "special": "redzone", "desc": "速度+6。コンボ5以上で使うと追加で速度+8。"},
	"twin":    {"name": "ツインターボ", "cost": 4, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "twin", "desc": "次のカードの速度増加が2倍になる。"},
	"scrapyard": {"name": "スクラップヤード", "cost": 2, "gain": 0, "draw": 1, "buff": 0, "junk_add": 3, "special": "", "desc": "1枚ドロー。ただしスラグ3枚が混ざる。スラグ軸の燃料補給。"},
	"junkpress": {"name": "ジャンクプレス", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "junkpress", "desc": "速度 +(2＋場のスラグ総数×3)。スラグが多いほど圧縮して速くなる。"},
	"recycle":  {"name": "リサイクル炉", "cost": 3, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "recycle", "desc": "手札と山札のスラグを全て燃やし、1枚につき速度+5。スラグ軸の切り札。"},
	"burnout":  {"name": "バーンアウト", "cost": 1, "gain": 7, "draw": 0, "buff": 0, "junk_add": 0, "special": "burnout", "desc": "速度+7。山札を上から2枚捨てる。山札を削る軸の起点。"},
	"feather":  {"name": "フェザーウェイト", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "feather", "desc": "速度+3。山札が8枚以下なら追加で+4。軽いほど速い。"},
	"lastgear": {"name": "ラストギア", "cost": 2, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "lastgear", "desc": "速度 +((16－山札枚数)×2)。山札が尽きかけるほど爆発する切り札。"},
	"spark":    {"name": "スパーク", "cost": 0, "gain": 2, "draw": 0, "buff": 0, "junk_add": 0, "special": "", "desc": "熱0。速度+2。量産軸の基本パーツ。"},
	"massprod": {"name": "量産ライン", "cost": 2, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "massprod", "desc": "山札に「ちびブースト」(熱0/速度+2)を3枚追加する。"},
	"swarm":    {"name": "スウォームラン", "cost": 2, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "swarm", "desc": "速度 +(このステージで使った熱0カード数×5)。群れで押し切る。"},
	"chibi":    {"name": "ちびブースト", "cost": 0, "gain": 2, "draw": 0, "buff": 0, "junk_add": 0, "special": "", "desc": "量産ラインが生む小型ブースト。0コスト/速度+2。"},
	"coolant": {"name": "クーラント注入", "cost": 0, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "cool": 18, "special": "", "desc": "熱0。温度-18。エンジンを冷やす基本の冷却カード。"},
	"radiator": {"name": "ラジエーター", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "cool": 35, "special": "", "desc": "温度-35。しっかり冷やして走り続ける。"},
	"vent":    {"name": "放熱フィン", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "cool": 0, "special": "vent", "desc": "速度10を放熱に回し温度-40（速度が足りなければ温度-20）。速度で温度を管理する。"},
	"watercool": {"name": "水冷システム", "cost": 0, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "cool": 50, "special": "", "desc": "熱0。温度-50。冷却の切り札。"},
	"thermo":  {"name": "サーモブースト", "cost": 4, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "thermo", "desc": "速度 +(現在の温度÷2)。熱いほど速い、高温域の主力。"},
	"heatrun": {"name": "ヒートラン", "cost": 6, "gain": 26, "draw": 0, "buff": 0, "junk_add": 0, "special": "", "desc": "速度+26。ただし熱コストが大きい。温度と引き換えの大加速。"},
	"slug":    {"name": "スラグ", "cost": 1, "gain": 1, "draw": 0, "junk_add": 0, "special": "", "desc": "邪魔カード。速度+1しかない。"},
	"overclock": {"name": "オーバークロック", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "overclock", "desc": "次に使うカードの効果（速度・ドロー・冷却・強化）が2倍になる。使用するたび、このラン中は発熱コストが恒久的に+10（基本発熱3）。"},
	"pitload": {"name": "ピットリロード", "cost": 2, "gain": 0, "draw": 4, "buff": 0, "junk_add": 0, "special": "pitload", "desc": "手札を全て山札に戻してシャッフルし、4枚ドロー。山札が15枚以下の時だけ使用できる。"},
	"heatex":  {"name": "ヒートエクスチェンジ", "cost": 3, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "heatex", "desc": "現在の温度と速度の数値を入れ替える。速度が100以上の時は使用できない。"},
	"topcycle": {"name": "トップサイクル", "cost": 1, "gain": 0, "draw": 5, "buff": 0, "junk_add": 0, "special": "topcycle", "desc": "山札の上から5枚を捨て、5枚ドローする。"},
	"reboot":  {"name": "リブートドライブ", "cost": 2, "gain": 0, "draw": 3, "buff": 0, "junk_add": 0, "special": "reboot", "desc": "使用済みのカードを全て山札に戻してシャッフルし、3枚ドロー。使用するとこのカードはこのラン中恒久的に消去される。"},
	"tradein": {"name": "トレードイン", "cost": 1, "gain": 0, "draw": 0, "buff": 0, "junk_add": 0, "special": "tradein", "desc": "手札を1枚選んで捨て、そのカードのレアリティによってドローする（灰→1枚、青→2枚、黄→3枚）。"},
}
const POOL: Array = ["accel", "gear", "slip", "nib", "tune", "recover", "chain", "wind", "draft", "pit", "turbo", "wallride", "nitro", "scrap", "gamble", "burn", "overheat", "allout", "shiftup", "endless", "redzone", "twin", "scrapyard", "junkpress", "recycle", "burnout", "feather", "lastgear", "spark", "massprod", "swarm", "coolant", "radiator", "vent", "watercool", "thermo", "heatrun", "overclock", "pitload", "heatex", "topcycle", "reboot", "tradein"]
const RECOMMENDED := {"accel": 3, "gear": 2, "slip": 3, "nib": 1, "tune": 2, "recover": 2, "chain": 2, "wind": 0, "draft": 1, "pit": 3, "turbo": 1, "wallride": 0, "nitro": 1, "scrap": 0, "gamble": 0, "burn": 2, "overheat": 1, "allout": 1, "shiftup": 1, "endless": 2, "redzone": 0, "twin": 0, "scrapyard": 0, "junkpress": 0, "recycle": 0, "burnout": 0, "feather": 0, "lastgear": 0, "spark": 0, "massprod": 0, "swarm": 0, "coolant": 2, "radiator": 0, "vent": 0, "watercool": 0, "thermo": 0, "heatrun": 0}
const PRESET_COMPRESS := {"burnout": 2, "feather": 3, "lastgear": 1, "slip": 3, "tune": 2, "recover": 2, "pit": 3, "burn": 2, "endless": 2, "accel": 3, "gear": 1, "chain": 2, "coolant": 2, "spark": 2}
const PRESET_SLUG := {"scrapyard": 2, "junkpress": 2, "recycle": 1, "nitro": 1, "overheat": 1, "scrap": 2, "slip": 3, "tune": 3, "recover": 1, "pit": 3, "burn": 2, "endless": 1, "accel": 3, "coolant": 3, "chain": 2}
const PRESET_MASS := {"spark": 3, "massprod": 2, "swarm": 2, "slip": 3, "tune": 3, "pit": 3, "recover": 2, "burn": 2, "endless": 2, "accel": 3, "coolant": 3, "gear": 2}

# ---------------------------------------------------------------- バイク定義
const BIKES := {
	"lightning": {"name": "ライトニングバイク", "color": Color(0.35, 0.9, 0.45), "desc": "標準仕様。クセがなく扱いやすい愛車。", "lock": ""},
	"flame": {"name": "フレイムバイク", "color": Color(1.0, 0.4, 0.3), "desc": "温度50未満は速度獲得×0.7と鈍いが、50以上で×1.2、80以上で×1.4。熱いほど速いギリギリ攻め仕様。", "lock": "アセンションA0クリアで解放"},
	"frost": {"name": "フロストバイク", "color": Color(0.45, 0.75, 1.0), "desc": "救済仕様。目標速度-15%、開始温度10、冷却効果+50%。通常がクリアできない人向け。", "lock": ""},
	"holy": {"name": "ホーリーバイク", "color": Color(1.0, 0.95, 0.6), "desc": "隠しバイク。目標速度×1.3と高いがコンボが効かない。その代わり初期手札10枚。", "lock": "隠しステージ9クリアで解放"},
}

# ---------------------------------------------------------------- 実績
const ACHIEVEMENTS: Array = [
	{"id": "a0", "name": "初制覇", "desc": "アセンション0をクリアする（フレイムバイク解放と連動）"},
	{"id": "a5", "name": "嵐の覇者", "desc": "アセンション5をクリアする"},
	{"id": "stage9", "name": "真核突破", "desc": "アセンション5の隠しステージ9をクリアする（ホーリーバイク解放と連動）"},
	{"id": "a5_streak2", "name": "連覇", "desc": "アセンション5を2回連続でクリアする"},
]

# ---------------------------------------------------------------- ステージ特性
const TRAITS := {
	"heat": {"name": "高温地帯", "desc": "カードを使うたび追加で温度+2"},
	"road": {"name": "悪路", "desc": "ステージ開始時、山札にスラグ2枚が混ざる"},
	"wind": {"name": "強風地帯", "desc": "効果強化による速度ボーナスが半減する"},
	"long": {"name": "長距離コース", "desc": "コンボによる追加ドローが効かない"},
}
const STAGE_TRAITS := {
	"2": ["long"],
	"3a": ["wind"], "4a": ["road"], "5a": ["wind"], "6a": ["heat"],
	"3b": ["road"], "4b": ["heat"], "5b": ["wind"], "6b": ["long"],
	"7": ["wind"], "8": ["heat"], "9": ["heat", "road"],
}

# ---------------------------------------------------------------- チュートリアル
const TUTORIAL_SEQ: Array = ["accel", "coolant", "slip", "chain", "gear"]
const TUTORIAL_HINTS: Array = [
	"「アクセル」を使って加速しよう",
	"「クーラント注入」でエンジンを冷やそう",
	"「スリップストリーム」でカードを引こう",
	"「チェーンドライブ」はコンボ数で伸びる。4枚目の今が好機",
	"「ギアアップ」で仕上げ。目標速度30に届かせよう",
]

# ---------------------------------------------------------------- ステージ定義
const BASE_TARGETS: Array = [100, 112, 125, 140, 157, 175, 195, 217, 350]
const BASE_START_SPEED := 10
const STAGE_NAMES := {
	"1": "嵐の平原", "2": "荒れた海峡ブリッジ",
	"3a": "雷雨の山岳峠", "3b": "洪水の旧市街",
	"4a": "断崖シーサイド橋", "4b": "砂塵の廃墟平原",
	"5a": "雪雷の稜線", "5b": "浸水トンネル市街",
	"6a": "落雷の峡谷橋", "6b": "崩落の山道",
	"7": "暴風の首都高", "8": "天災の中心 ― 台風の目",
	"9": "天災の真核",
}
const STAGE_BG := {"1": "bg1", "2": "bg2", "3a": "bg3a", "3b": "bg3b", "4a": "bg4a", "4b": "bg4b", "5a": "bg5a", "5b": "bg5b", "6a": "bg6a", "6b": "bg6b", "7": "bg7", "8": "bg8", "9": "bg8"}

# アセンション: 0=なし, 累積で適用
const ASC_DESC: Array = [
	"通常モード",
	"A1: 全ステージの目標速度 +15%",
	"A2: 開始速度 -2（追加）",
	"A3: ステージが進むたびデッキから1枚消える（追加）",
	"A4: ステージ5以降、全カードの熱コスト+2（追加）",
	"A5: 目標速度さらに+15%、開始時にスラグ1枚（追加）",
]

# ---------------------------------------------------------------- 状態
var rng := RandomNumberGenerator.new()
var unlocked_ascension := 0
var run_active := false
var pause_layer: CanvasLayer = null
var skip_stage_loss := false
const TEMP_START := 25
const TEMP_MAX := 100
const TEMP_OVERHEAT_FLOOR := 40
var temperature := TEMP_START
var temp_gauge: ProgressBar = null
var temp_fill: StyleBoxFlat = null
var temp_label: Label = null
var fx_bolts: Array = []
var fx_glow: ColorRect = null
var fx_heat: CPUParticles2D = null
var fx_timer := 0.0
var fx_time := 0.0
var junk_generated := 0
var zero_played := 0
var selected_ascension := 0
var deck_presets: Dictionary = {}  # 名前付きデッキプリセット {name: {card_id: count}}
var persistent_flags: Dictionary = {}  # 将来用の永続フラグ（バイク解放・A5クリア等）
var update_http: HTTPRequest = null
var update_request_busy := false
var update_latest_tag := ""
var update_notice_label: Label = null
var update_button: Button = null

var build_counts: Dictionary = {}      # デッキ構築中の枚数
var run_deck: Array = []               # ラン中のデッキ（カードID）
var stage := 1
var route := ""                        # "" / "a" / "b"（3〜6の分岐）
var speed := 0
var target := 0
var draw_pile: Array = []
var hand: Array = []
var played_pile: Array = []
var stage_buff := 0                    # このステージの効果強化
var perm_buff := 0                     # ラン中の永続強化（イベント）
var pending_discount := 0
var pending_double := false
var pending_double_all := false        # オーバークロック: 次のカードの全効果2倍
var overclock_heat_extra := 0          # オーバークロックのラン中恒久発熱コスト増
var pending_discard_pick := false      # トレードイン等: 捨てる手札の選択待ち
var run_a5_counted := false            # このランでA5クリアを記録済みか（実績の連続カウント用）
var ach_toast_lines: Array = []        # 解除した実績名（クリア画面等で通知表示）
var cards_played := 0
var last_gain := 0
var next_start_bonus := 0              # イベントによる次ステージ開始速度
var next_cost_mod := 0                 # イベントによる次ステージコスト増減
var stage_cost_mod := 0                # 現在のステージに適用中のコスト増減
var next_target_mult := 1.0            # イベントによる次ステージ目標倍率
var next_temp_bonus := 0               # イベントによる次ステージ開始温度増減
var selected_bike := "lightning"       # タイトル/構築で選択中のバイク
var run_bike := "lightning"            # 現在のランで使用中のバイク
var run_can_extra := false             # このランで隠しステージ9に突入できるか
var run_traits: Dictionary = {}        # このランのステージ3〜6の特性割り当て {"3": "heat", ...}（ラン開始時にシャッフル）
var bike_return := "title"             # バイク選択画面の戻り先
var build_group_mode := 0              # デッキ構築のグループ表示 (0=強さ順 1=役割別 2=軸別)
var tutorial_mode := false
var tutorial_step := 0
var log_lines: Array = []

# ---------------------------------------------------------------- UI参照
var bg_rect: TextureRect
var battle_ui: Control
var hand_box: HBoxContainer
var speed_label: Label
var target_label: Label
var gauge: ProgressBar
var info_label: Label
var log_label: RichTextLabel
var stage_label: Label
var end_turn_btn: Button
var overlay: Control
var overlay_box: VBoxContainer

func _ready() -> void:
	rng.randomize()
	load_save()
	update_http = HTTPRequest.new()
	update_http.timeout = 10.0
	add_child(update_http)
	update_http.request_completed.connect(_on_update_request_completed)
	for id in POOL:
		build_counts[id] = int(RECOMMENDED.get(id, 0))
	build_ui()
	show_title()

func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		unlocked_ascension = int(cfg.get_value("progress", "unlocked_ascension", 0))
		if cfg.has_section("presets"):
			for key in cfg.get_section_keys("presets"):
				var raw: Variant = cfg.get_value("presets", key, {})
				if typeof(raw) == TYPE_DICTIONARY:
					var d: Dictionary = {}
					for cid in raw:
						d[str(cid)] = int(raw[cid])
					deck_presets[str(key)] = d
		if cfg.has_section("flags"):
			for key in cfg.get_section_keys("flags"):
				persistent_flags[str(key)] = cfg.get_value("flags", key, false)

func store_save() -> void:
	# 既存ファイル（ラン再開セクション等）を読み込んでから上書きし、既存セーブを壊さない
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "unlocked_ascension", unlocked_ascension)
	if cfg.has_section("presets"):
		cfg.erase_section("presets")
	for pname in deck_presets:
		cfg.set_value("presets", str(pname), deck_presets[pname])
	if cfg.has_section("flags"):
		cfg.erase_section("flags")
	for fname in persistent_flags:
		cfg.set_value("flags", str(fname), persistent_flags[fname])
	cfg.save(SAVE_PATH)

# 将来用の永続フラグ（バイク解放・A5クリア・ステージ9解放などを記録できる）
func set_persistent_flag(flag_name: String, value: Variant = true) -> void:
	persistent_flags[flag_name] = value
	store_save()

func get_persistent_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return persistent_flags.get(flag_name, default_value)

# ---------------------------------------------------------------- 実績
func unlock_achievement(aid: String) -> void:
	if bool(get_persistent_flag("ach_" + aid, false)):
		return
	set_persistent_flag("ach_" + aid, true)
	for a in ACHIEVEMENTS:
		if str(a["id"]) == aid:
			ach_toast_lines.append(str(a["name"]))

func achievement_count() -> int:
	var n := 0
	for a in ACHIEVEMENTS:
		if bool(get_persistent_flag("ach_" + str(a["id"]), false)):
			n += 1
	return n

# A5クリア（ステージ8突破）を記録し、実績と連続カウントを更新する（1ランに1回だけ）
func record_a5_clear() -> void:
	if run_a5_counted:
		return
	run_a5_counted = true
	set_persistent_flag("a5_cleared", true)
	unlock_achievement("a5")
	var streak := int(get_persistent_flag("a5_streak", 0)) + 1
	set_persistent_flag("a5_streak", streak)
	if streak >= 2:
		unlock_achievement("a5_streak2")

# A5クリアを挟まない敗北・ラン破棄・他難易度クリアで連続カウントを戻す
func reset_a5_streak() -> void:
	if int(get_persistent_flag("a5_streak", 0)) != 0:
		set_persistent_flag("a5_streak", 0)

func show_achievements() -> void:
	overlay.visible = true
	battle_ui.visible = false
	clear_overlay()
	overlay_box.custom_minimum_size = Vector2(680, 0)
	overlay_box.add_child(make_label("実績 ― %d / %d 解除" % [achievement_count(), ACHIEVEMENTS.size()], 26, Color(0.65, 0.95, 0.85)))
	for a in ACHIEVEMENTS:
		var aid := str(a["id"])
		var done := bool(get_persistent_flag("ach_" + aid, false))
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", card_style(Color(0.09, 0.12, 0.17, 0.95), Color(1.0, 0.84, 0.3) if done else Color(0.4, 0.45, 0.5), 3))
		overlay_box.add_child(panel)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)
		panel.add_child(vb)
		vb.add_child(make_label(("★ " if done else "☆ ") + str(a["name"]), 18, Color(1.0, 0.85, 0.4) if done else Color(0.85, 0.88, 0.92)))
		vb.add_child(make_label(str(a["desc"]), 14))
		var status := "解除済み" if done else "未解除"
		if aid == "a5_streak2":
			status += "（現在の連続クリア: %d回）" % int(get_persistent_flag("a5_streak", 0))
		vb.add_child(make_label(status, 13, Color(0.65, 0.95, 0.85) if done else Color(0.7, 0.78, 0.85)))
	var back := make_button("タイトルに戻る", 16)
	back.pressed.connect(show_title)
	overlay_box.add_child(back)

# ---------------------------------------------------------------- アップデート確認
func version_parts(v: String) -> Array:
	var s := v.strip_edges()
	if s.begins_with("v") or s.begins_with("V"):
		s = s.substr(1)
	var parts: Array = []
	for p in s.split("."):
		parts.append(int(p))
	while parts.size() < 3:
		parts.append(0)
	return parts

func is_newer_version(tag: String) -> bool:
	var a := version_parts(tag)
	var b := version_parts(VERSION)
	for i in 3:
		if int(a[i]) != int(b[i]):
			return int(a[i]) > int(b[i])
	return false

func check_for_update() -> void:
	if update_http == null or update_request_busy or update_latest_tag != "":
		return
	update_request_busy = true
	var headers := PackedStringArray(["Accept: application/vnd.github+json", "User-Agent: LightningBike/" + VERSION])
	if update_http.request(UPDATE_API_URL, headers) != OK:
		update_request_busy = false

func _on_update_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	update_request_busy = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return  # オフライン・失敗時は静かに何もしない
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return
	var tag := str(json.data.get("tag_name", ""))
	if tag != "" and is_newer_version(tag):
		update_latest_tag = tag
		refresh_update_notice()

func refresh_update_notice() -> void:
	if update_notice_label == null or not is_instance_valid(update_notice_label):
		return
	if update_latest_tag != "":
		update_notice_label.text = "新しいバージョン %s があります！" % update_latest_tag
		if update_button != null and is_instance_valid(update_button):
			update_button.visible = true

# ---------------------------------------------------------------- UI土台
func make_label(text: String, size: int = 16, color: Color = Color(0.92, 0.94, 0.97)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func make_button(text: String, size: int = 16) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 40)
	return b

func panel_style(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_left = 8
	s.corner_radius_bottom_right = 8
	s.border_color = Color(0.35, 0.75, 0.65)
	s.set_border_width_all(1)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func build_ui() -> void:
	bg_rect = TextureRect.new()
	bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg_rect)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.25)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	battle_ui = Control.new()
	battle_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(battle_ui)

	# 上部バー: ステージ / ゲージ / 速度
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 8; top_panel.offset_top = 6; top_panel.offset_right = -8; top_panel.offset_bottom = 66
	top_panel.add_theme_stylebox_override("panel", panel_style(Color(0.05, 0.07, 0.1, 0.92)))
	battle_ui.add_child(top_panel)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top_panel.add_child(top)
	stage_label = make_label("", 22, Color(0.65, 0.95, 0.85))
	top.add_child(stage_label)
	gauge = ProgressBar.new()
	gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauge.custom_minimum_size = Vector2(300, 30)
	gauge.max_value = 100
	gauge.value = 0
	gauge.show_percentage = false
	var gbg := StyleBoxFlat.new()
	gbg.bg_color = Color(0.12, 0.15, 0.2)
	gbg.set_corner_radius_all(6)
	gauge.add_theme_stylebox_override("background", gbg)
	var gfill := StyleBoxFlat.new()
	gfill.bg_color = Color(0.3, 0.85, 0.6)
	gfill.set_corner_radius_all(6)
	gauge.add_theme_stylebox_override("fill", gfill)
	top.add_child(gauge)
	speed_label = make_label("", 34, Color(1.0, 0.85, 0.4))
	top.add_child(speed_label)
	target_label = make_label("", 20)
	top.add_child(target_label)
	temp_label = make_label("", 20, Color(1.0, 0.6, 0.35))
	top.add_child(temp_label)
	temp_gauge = ProgressBar.new()
	temp_gauge.custom_minimum_size = Vector2(130, 30)
	temp_gauge.max_value = TEMP_MAX
	temp_gauge.value = TEMP_START
	temp_gauge.show_percentage = false
	var tbg := StyleBoxFlat.new()
	tbg.bg_color = Color(0.12, 0.15, 0.2)
	tbg.set_corner_radius_all(6)
	temp_gauge.add_theme_stylebox_override("background", tbg)
	temp_fill = StyleBoxFlat.new()
	temp_fill.bg_color = Color(0.35, 0.8, 0.45)
	temp_fill.set_corner_radius_all(6)
	temp_gauge.add_theme_stylebox_override("fill", temp_fill)
	top.add_child(temp_gauge)

	# 左: ライダーとバイク
	var left := VBoxContainer.new()
	left.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	left.offset_left = 14; left.offset_top = -170; left.offset_right = 258; left.offset_bottom = 120
	battle_ui.add_child(left)
	var bike := TextureRect.new()
	bike.texture = load("res://assets/riding.png")
	bike.custom_minimum_size = Vector2(230, 230)
	bike.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bike.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bike.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left.add_child(bike)
	left.add_child(make_label("嵐を駆けるライダー", 15, Color(0.75, 0.9, 0.95)))

	# 右: 目標パネルとログ
	var right := VBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	right.offset_left = -330; right.offset_top = -190; right.offset_right = -14; right.offset_bottom = 120
	right.add_theme_constant_override("separation", 8)
	battle_ui.add_child(right)
	var info_panel := PanelContainer.new()
	info_panel.add_theme_stylebox_override("panel", panel_style(Color(0.07, 0.1, 0.14, 0.88)))
	right.add_child(info_panel)
	info_label = make_label("", 17)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(info_label)
	var log_panel := PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", panel_style(Color(0.04, 0.05, 0.08, 0.85)))
	right.add_child(log_panel)
	log_label = RichTextLabel.new()
	log_label.custom_minimum_size = Vector2(300, 150)
	log_label.scroll_active = true
	log_label.bbcode_enabled = false
	log_label.add_theme_font_size_override("normal_font_size", 14)
	log_label.add_theme_color_override("default_color", Color(0.85, 0.9, 0.95))
	log_panel.add_child(log_label)
	end_turn_btn = make_button("ターンエンド（走行終了）", 18)
	end_turn_btn.visible = false
	end_turn_btn.pressed.connect(_on_turn_end_pressed)
	right.add_child(end_turn_btn)

	# 下部: 手札
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 8; bottom.offset_top = -262; bottom.offset_right = -8; bottom.offset_bottom = -8
	bottom.add_theme_stylebox_override("panel", panel_style(Color(0.05, 0.07, 0.1, 0.9)))
	battle_ui.add_child(bottom)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bottom.add_child(scroll)
	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 10)
	hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll.add_child(hand_box)

	# エフェクト: 熱のグロー
	fx_glow = ColorRect.new()
	fx_glow.color = Color(1.0, 0.35, 0.08, 0.0)
	fx_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battle_ui.add_child(fx_glow)
	# エフェクト: 熱の粒子（バイク付近から上昇）
	fx_heat = CPUParticles2D.new()
	fx_heat.position = Vector2(135, 470)
	fx_heat.emitting = false
	fx_heat.amount = 40
	fx_heat.lifetime = 1.1
	fx_heat.direction = Vector2(0, -1)
	fx_heat.spread = 35.0
	fx_heat.gravity = Vector2(0, -60)
	fx_heat.initial_velocity_min = 30.0
	fx_heat.initial_velocity_max = 70.0
	fx_heat.scale_amount_min = 2.0
	fx_heat.scale_amount_max = 4.5
	fx_heat.color = Color(1.0, 0.5, 0.15, 0.55)
	battle_ui.add_child(fx_heat)
	# エフェクト: ライトニング（稲妻ポリライン）
	var bolt_root := Node2D.new()
	bolt_root.z_index = 5
	battle_ui.add_child(bolt_root)
	for i in 6:
		var line := Line2D.new()
		line.width = 2.5
		line.default_color = Color(0.62, 0.9, 1.0, 0.0)
		line.visible = false
		bolt_root.add_child(line)
		fx_bolts.append(line)

	# オーバーレイ（タイトル等の画面）
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var odim := ColorRect.new()
	odim.color = Color(0, 0, 0, 0.62)
	odim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(odim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var opanel := PanelContainer.new()
	opanel.add_theme_stylebox_override("panel", panel_style(Color(0.07, 0.1, 0.15, 0.97)))
	center.add_child(opanel)
	overlay_box = VBoxContainer.new()
	overlay_box.add_theme_constant_override("separation", 10)
	overlay_box.custom_minimum_size = Vector2(680, 0)
	opanel.add_child(overlay_box)

func clear_overlay() -> void:
	for c in overlay_box.get_children():
		c.queue_free()

func set_bg(key: String) -> void:
	bg_rect.texture = load("res://assets/%s.png" % key)

func stage_key() -> String:
	if stage >= 3 and stage <= 6 and route != "":
		return "%d%s" % [stage, route]
	return str(stage)

func add_log(text: String) -> void:
	log_lines.append(text)
	if log_lines.size() > 40:
		log_lines.pop_front()
	log_label.text = "\n".join(log_lines)

# ---------------------------------------------------------------- タイトル
func _process(delta: float) -> void:
	fx_time += delta
	if not battle_ui.visible or fx_glow == null:
		return
	# 熱エフェクト: 55以上でグローと粒子、温度が高いほど強い
	var heat_ratio := clampf(float(temperature - 55) / 45.0, 0.0, 1.0)
	var pulse := 0.82 + 0.18 * sin(fx_time * 3.2)
	fx_glow.color = Color(1.0, 0.32, 0.07, heat_ratio * 0.20 * pulse)
	fx_heat.emitting = heat_ratio > 0.0
	if heat_ratio > 0.0:
		fx_heat.amount = int(8.0 + heat_ratio * 32.0)
	# ライトニング: クリアラインの55%から出現、近づくほど本数と明るさが増す
	var sratio := clampf(float(speed) / float(maxi(1, target)), 0.0, 1.0)
	var bolt_n := 0
	if sratio >= 0.55:
		bolt_n = 1 + int((sratio - 0.55) / 0.45 * 5.0)
	fx_timer -= delta
	var regen := fx_timer <= 0.0
	if regen:
		fx_timer = 0.07
	for i in fx_bolts.size():
		var line: Line2D = fx_bolts[i]
		if i < bolt_n:
			line.visible = true
			line.default_color = Color(0.62, 0.9, 1.0, 0.35 + 0.6 * sratio)
			line.width = 1.5 + 2.0 * sratio
			if regen:
				var pts: Array = []
				var x := randf_range(60.0, 900.0)
				var y := randf_range(0.0, 60.0)
				pts.append(Vector2(x, y))
				var segs := randi_range(4, 7)
				for k in segs:
					x += randf_range(-46.0, 46.0)
					y += randf_range(38.0, 74.0)
					pts.append(Vector2(x, y))
				line.points = pts
		else:
			line.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if pause_layer != null and pause_layer.visible:
			hide_pause()
		elif (run_active or tutorial_mode) and (battle_ui.visible or overlay.visible):
			show_pause()

func show_pause() -> void:
	if pause_layer == null:
		pause_layer = CanvasLayer.new()
		pause_layer.layer = 10
		add_child(pause_layer)
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.6)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		pause_layer.add_child(dim)
		var panel := PanelContainer.new()
		panel.set_anchors_preset(Control.PRESET_CENTER)
		panel.custom_minimum_size = Vector2(360, 0)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.07, 0.1, 0.14, 0.97)
		st.border_color = Color(0.45, 0.85, 0.75)
		st.set_border_width_all(2)
		st.set_corner_radius_all(10)
		st.content_margin_left = 24
		st.content_margin_right = 24
		st.content_margin_top = 20
		st.content_margin_bottom = 20
		panel.add_theme_stylebox_override("panel", st)
		pause_layer.add_child(panel)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 12)
		panel.add_child(vb)
		vb.add_child(make_label("ポーズ", 28, Color(0.65, 0.95, 0.85)))
		var resume_btn := make_button("ゲームに戻る", 18)
		resume_btn.pressed.connect(hide_pause)
		vb.add_child(resume_btn)
		var title_btn := make_button("タイトルに戻る（進行状況は保存されます）", 16)
		title_btn.pressed.connect(func() -> void:
			hide_pause()
			show_title()
		)
		vb.add_child(title_btn)
		if not OS.has_feature("web"):
			var quit_btn := make_button("ゲームを終了", 16)
			quit_btn.pressed.connect(func() -> void: get_tree().quit())
			vb.add_child(quit_btn)
	pause_layer.visible = true

func hide_pause() -> void:
	if pause_layer != null:
		pause_layer.visible = false

func save_run() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("run", "active", run_active)
	if run_active:
		cfg.set_value("run", "stage", stage)
		cfg.set_value("run", "ascension", selected_ascension)
		cfg.set_value("run", "route", route)
		cfg.set_value("run", "perm_buff", perm_buff)
		cfg.set_value("run", "bike", run_bike)
		cfg.set_value("run", "can_extra", run_can_extra)
		cfg.set_value("run", "traits", run_traits)
		cfg.set_value("run", "deck", run_deck.duplicate())
	cfg.save(SAVE_PATH)

func load_run_save() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return {}
	if not bool(cfg.get_value("run", "active", false)):
		return {}
	var deck: Array = []
	for id in cfg.get_value("run", "deck", []):
		deck.append(str(id))
	var traits: Dictionary = {}
	var raw_traits: Variant = cfg.get_value("run", "traits", {})
	if typeof(raw_traits) == TYPE_DICTIONARY:
		for k in raw_traits:
			traits[str(k)] = str(raw_traits[k])
	return {
		"stage": int(cfg.get_value("run", "stage", 1)),
		"ascension": int(cfg.get_value("run", "ascension", 0)),
		"route": str(cfg.get_value("run", "route", "")),
		"perm_buff": int(cfg.get_value("run", "perm_buff", 0)),
		"bike": str(cfg.get_value("run", "bike", "lightning")),
		"can_extra": bool(cfg.get_value("run", "can_extra", false)),
		"traits": traits,
		"deck": deck,
	}

func clear_run_save() -> void:
	run_active = false
	save_run()

func show_title() -> void:
	tutorial_mode = false
	battle_ui.visible = false
	overlay.visible = true
	set_bg("bg8")
	clear_overlay()
	overlay_box.add_child(make_label("ライトニングバイク", 44, Color(0.65, 0.95, 0.85)))
	overlay_box.add_child(make_label("バージョン %s" % VERSION, 13, Color(0.7, 0.8, 0.85)))
	overlay_box.add_child(make_label("デッキ構築型ローグライク ― 天災から逃げ切れ。", 16))
	var asc_row := HBoxContainer.new()
	asc_row.add_theme_constant_override("separation", 8)
	overlay_box.add_child(asc_row)
	asc_row.add_child(make_label("難易度（アセンション）:", 16))
	for lv in range(0, unlocked_ascension + 1):
		var b := make_button("A%d" % lv, 15)
		b.toggle_mode = true
		b.button_pressed = (lv == selected_ascension)
		b.pressed.connect(func() -> void:
			selected_ascension = lv
			show_title())
		asc_row.add_child(b)
	overlay_box.add_child(make_label(ASC_DESC[selected_ascension], 14, Color(1.0, 0.85, 0.4)))
	overlay_box.add_child(make_label("現在のバイク: %s" % bike_name(selected_bike), 15, Color(0.55, 0.9, 1.0)))
	overlay_box.add_child(make_label("実績: %d / %d 解除" % [achievement_count(), ACHIEVEMENTS.size()], 14, Color(1.0, 0.85, 0.4)))
	var menu_row := HBoxContainer.new()
	menu_row.add_theme_constant_override("separation", 8)
	overlay_box.add_child(menu_row)
	var bike_btn := make_button("バイク選択", 16)
	bike_btn.pressed.connect(func() -> void:
		bike_return = "title"
		show_bike_select())
	menu_row.add_child(bike_btn)
	var howto_btn := make_button("遊び方", 16)
	howto_btn.pressed.connect(show_howto)
	menu_row.add_child(howto_btn)
	var tut_btn := make_button("チュートリアル", 16)
	tut_btn.pressed.connect(start_tutorial)
	menu_row.add_child(tut_btn)
	var ach_btn := make_button("実績", 16)
	ach_btn.pressed.connect(show_achievements)
	menu_row.add_child(ach_btn)
	var saved := load_run_save()
	if not saved.is_empty():
		var resume_btn := make_button("つづきから（ステージ %d）" % int(saved["stage"]), 20)
		resume_btn.pressed.connect(func() -> void: resume_run(saved))
		overlay_box.add_child(resume_btn)
		var new_btn := make_button("新規で始める（デッキ構築へ）", 17)
		new_btn.pressed.connect(func() -> void:
			reset_a5_streak()
			clear_run_save()
			show_deckbuild()
		)
		overlay_box.add_child(new_btn)
	else:
		var start := make_button("デッキ構築へ", 20)
		start.pressed.connect(show_deckbuild)
		overlay_box.add_child(start)
	update_notice_label = make_label("", 15, Color(1.0, 0.85, 0.4))
	overlay_box.add_child(update_notice_label)
	update_button = make_button("最新版のダウンロードページを開く", 15)
	update_button.visible = false
	update_button.pressed.connect(func() -> void: OS.shell_open(RELEASES_URL))
	overlay_box.add_child(update_button)
	refresh_update_notice()
	check_for_update()
	overlay_box.add_child(make_label("解放済みアセンション: A%d / A5　クリアすると次の難易度が解放されます" % unlocked_ascension, 13, Color(0.7, 0.8, 0.85)))

# ---------------------------------------------------------------- デッキ構築
func build_total() -> int:
	var t := 0
	for id in POOL:
		t += int(build_counts[id])
	return t

func card_tier(id: String) -> int:
	if TIER_WEAK.has(id):
		return 0
	if TIER_STRONG.has(id):
		return 2
	return 1

func max_copies_for(id: String) -> int:
	var t := card_tier(id)
	if t == 2:
		return 1
	if t == 1:
		return 2
	return MAX_COPIES

func effect_summary(id: String) -> String:
	var c: Dictionary = CARDS[id]
	var special_text := {
		"chain": "速度 +(4+コンボ数×2)",
		"wind": "速度 +(3+効果強化×2)",
		"gamble": "速度 +4〜18（ランダム）",
		"draft": "速度 +6（直前の増加7以上で追加+6）",
		"shiftup": "速度 +(3+コンボ数)",
		"redzone": "速度 +6（コンボ5以上で合計+14）",
		"junkpress": "速度 +(2+場のスラグ総数×3)",
		"recycle": "手札と山札のスラグを全て燃やし、1枚につき速度+5",
		"feather": "速度 +3（山札8枚以下なら合計+7）",
		"lastgear": "速度 +((16-山札枚数)×2)",
		"swarm": "速度 +(このステージの熱0カード使用数×5)",
		"burnout": "速度 +7 / 山札を上から2枚捨てる",
		"massprod": "山札に「ちびブースト」(熱0/速度+2)を3枚追加",
		"endless": "1枚ドロー（コンボ4以上で追加1枚）",
		"twin": "次のカードの速度増加が2倍",
		"purge": "手札のスラグを全て除去",
		"discount1": "次のカードの熱コスト-2",
		"discount2": "次のカードの熱コスト-4",
		"slipbonus": "1枚ドロー（コンボ3以上で追加1枚）",
		"vent": "速度10を放熱 → 温度-40（速度が足りなければ-20）",
		"thermo": "速度 +(現在の温度÷2)",
		"overclock": "次のカードの効果が2倍（使うたび発熱+10・ラン中永続）",
		"pitload": "手札を全て山札に戻し4ドロー（山札15枚以下で使用可）",
		"heatex": "温度と速度を入れ替え（速度100未満で使用可）",
		"topcycle": "山札の上5枚を捨てて5ドロー",
		"reboot": "使用済みを全て山札に戻し3ドロー（使うとこのカードは消去）",
		"tradein": "手札1枚を選んで捨て、そのレア度でドロー（灰1/青2/黄3）",
	}
	if special_text.has(str(c["special"])):
		return str(special_text[str(c["special"])])
	var parts: Array = []
	if int(c.get("cool", 0)) > 0:
		parts.append("温度 -%d" % int(c["cool"]))
	if int(c["gain"]) > 0:
		parts.append("速度 +%d" % int(c["gain"]))
	if int(c["draw"]) > 0:
		parts.append("ドロー %d" % int(c["draw"]))
	if int(c["buff"]) > 0:
		parts.append("効果強化 +%d" % int(c["buff"]))
	if int(c["junk_add"]) > 0:
		parts.append("スラグ +%d" % int(c["junk_add"]))
	if parts.is_empty():
		return "特殊効果"
	return " / ".join(parts)

func axis_tag(id: String) -> String:
	var axes := {
		"scrapyard": "スラグ軸", "junkpress": "スラグ軸", "recycle": "スラグ軸",
		"nitro": "スラグ軸", "overheat": "スラグ軸", "scrap": "スラグ軸",
		"burnout": "圧縮軸", "feather": "圧縮軸", "lastgear": "圧縮軸", "topcycle": "圧縮軸",
		"spark": "量産軸", "massprod": "量産軸", "swarm": "量産軸",
		"chain": "コンボ軸", "shiftup": "コンボ軸", "endless": "コンボ軸",
		"redzone": "コンボ軸", "draft": "コンボ軸", "slip": "コンボ軸",
	}
	return str(axes.get(id, ""))

func show_deckbuild() -> void:
	overlay.visible = true
	battle_ui.visible = false
	clear_overlay()
	overlay_box.custom_minimum_size = Vector2(1140, 0)
	overlay_box.add_child(make_label("デッキ構築 ― 合計30枚 / 灰3枚・青2枚・黄1枚まで", 24, Color(0.65, 0.95, 0.85)))
	var bike_row := HBoxContainer.new()
	bike_row.add_theme_constant_override("separation", 8)
	overlay_box.add_child(bike_row)
	bike_row.add_child(make_label("バイク: %s" % bike_name(selected_bike), 16, Color(0.55, 0.9, 1.0)))
	var bike_change := make_button("バイク変更", 14)
	bike_change.pressed.connect(func() -> void:
		bike_return = "deckbuild"
		show_bike_select())
	bike_row.add_child(bike_change)
	var total_label := make_label("", 19, Color(1.0, 0.85, 0.4))
	overlay_box.add_child(total_label)
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	overlay_box.add_child(mode_row)
	mode_row.add_child(make_label("表示:", 15))
	var mode_names: Array = ["強さ順", "役割別", "軸別"]
	for mi in 3:
		var mb := make_button(mode_names[mi], 14)
		mb.toggle_mode = true
		mb.button_pressed = build_group_mode == mi
		mb.pressed.connect(func() -> void:
			build_group_mode = mi
			show_deckbuild())
		mode_row.add_child(mb)
	var main_row := HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 12)
	overlay_box.add_child(main_row)
	var deck_list_label := make_label("", 14)
	var start_btn := make_button("このデッキで出走", 19)
	# 左: カード一覧（スクロール）
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(760, 470)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_row.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var count_labels: Dictionary = {}
	var row_panels: Dictionary = {}
	var groups: Array = deckbuild_groups()
	for g in groups:
		var header := make_label(str(g[0]), 15, g[1])
		list.add_child(header)
		var ids: Array = g[2]
		for id in ids:
			var c: Dictionary = CARDS[id]
			var panel := PanelContainer.new()
			panel.add_theme_stylebox_override("panel", build_card_style(Color(0.09, 0.12, 0.17, 0.95), TIER_COLORS[card_tier(id)]))
			list.add_child(panel)
			row_panels[id] = panel
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			panel.add_child(row)
			var badge := PanelContainer.new()
			var bst := StyleBoxFlat.new()
			bst.bg_color = Color(0.85, 0.6, 0.1)
			bst.set_corner_radius_all(6)
			bst.content_margin_left = 7
			bst.content_margin_right = 7
			bst.content_margin_top = 2
			bst.content_margin_bottom = 2
			badge.add_theme_stylebox_override("panel", bst)
			var bl := make_label(str(int(c["cost"]) * 2), 16, Color(0.08, 0.08, 0.1))
			badge.add_child(bl)
			row.add_child(badge)
			var texts := VBoxContainer.new()
			texts.add_theme_constant_override("separation", 1)
			texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(texts)
			var title_row := HBoxContainer.new()
			title_row.add_theme_constant_override("separation", 8)
			texts.add_child(title_row)
			title_row.add_child(make_label(str(c["name"]), 14, Color(0.96, 0.97, 1.0)))
			var tag := axis_tag(id)
			if tag != "":
				title_row.add_child(make_label("【%s】" % tag, 11, Color(0.55, 0.9, 1.0)))
			var eff := make_label(effect_summary(id), 12, Color(1.0, 0.85, 0.4))
			texts.add_child(eff)
			var desc := make_label(str(c["desc"]), 11, Color(0.78, 0.83, 0.9))
			desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			texts.add_child(desc)
			var ctrls := HBoxContainer.new()
			ctrls.add_theme_constant_override("separation", 6)
			ctrls.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_child(ctrls)
			var minus := make_button("－", 14)
			minus.custom_minimum_size = Vector2(30, 30)
			var plus := make_button("＋", 14)
			plus.custom_minimum_size = Vector2(30, 30)
			var cl := make_label("", 15, Color(1.0, 0.85, 0.4))
			cl.custom_minimum_size = Vector2(46, 0)
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			count_labels[id] = cl
			minus.pressed.connect(func() -> void:
				if int(build_counts[id]) > 0:
					build_counts[id] = int(build_counts[id]) - 1
					refresh_build(total_label, count_labels, row_panels, deck_list_label, start_btn))
			plus.pressed.connect(func() -> void:
				if int(build_counts[id]) < max_copies_for(id) and build_total() < DECK_SIZE:
					build_counts[id] = int(build_counts[id]) + 1
					refresh_build(total_label, count_labels, row_panels, deck_list_label, start_btn))
			ctrls.add_child(minus)
			ctrls.add_child(cl)
			ctrls.add_child(plus)
	# 右: 現在のデッキ + 操作ボタン
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	side.custom_minimum_size = Vector2(330, 0)
	main_row.add_child(side)
	side.add_child(make_label("現在のデッキ", 18, Color(0.65, 0.95, 0.85)))
	var deck_panel := PanelContainer.new()
	deck_panel.add_theme_stylebox_override("panel", panel_style(Color(0.05, 0.07, 0.1, 0.95)))
	side.add_child(deck_panel)
	deck_list_label.custom_minimum_size = Vector2(300, 300)
	deck_panel.add_child(deck_list_label)
	start_btn.pressed.connect(start_run)
	side.add_child(start_btn)
	var auto := make_button("おすすめ編成に戻す", 14)
	auto.pressed.connect(func() -> void:
		for id in POOL:
			build_counts[id] = int(RECOMMENDED.get(id, 0))
		refresh_build(total_label, count_labels, row_panels, deck_list_label, start_btn))
	side.add_child(auto)
	side.add_child(make_label("軸プリセット（ドロー厚め）", 16, Color(0.65, 0.95, 0.85)))
	var preset_defs: Array = [["圧縮軸", PRESET_COMPRESS], ["スラグ軸", PRESET_SLUG], ["量産軸", PRESET_MASS]]
	for pd in preset_defs:
		var pb := make_button("プリセット: %s" % str(pd[0]), 14)
		var pdict: Dictionary = pd[1]
		pb.pressed.connect(func() -> void:
			for pid in POOL:
				build_counts[pid] = int(pdict.get(pid, 0))
			refresh_build(total_label, count_labels, row_panels, deck_list_label, start_btn))
		side.add_child(pb)
	# 名前付きデッキプリセット（セーブデータに永続化される）
	side.add_child(make_label("デッキプリセット", 16, Color(0.65, 0.95, 0.85)))
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "プリセット名を入力"
	name_edit.custom_minimum_size = Vector2(0, 36)
	side.add_child(name_edit)
	var save_preset_btn := make_button("現在の編成をプリセット保存", 14)
	save_preset_btn.pressed.connect(func() -> void:
		var pname := name_edit.text.strip_edges()
		if pname == "":
			return
		var d: Dictionary = {}
		for pid in POOL:
			if int(build_counts[pid]) > 0:
				d[pid] = int(build_counts[pid])
		deck_presets[pname] = d
		store_save()
		show_deckbuild())
	side.add_child(save_preset_btn)
	var preset_names: Array = deck_presets.keys()
	preset_names.sort()
	for pname in preset_names:
		var prow := HBoxContainer.new()
		prow.add_theme_constant_override("separation", 6)
		side.add_child(prow)
		var load_btn := make_button("読込: %s" % pname, 13)
		load_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		load_btn.pressed.connect(func() -> void:
			var d: Dictionary = deck_presets.get(pname, {})
			for pid in POOL:
				build_counts[pid] = clampi(int(d.get(pid, 0)), 0, max_copies_for(pid))
			show_deckbuild())
		prow.add_child(load_btn)
		var del_btn := make_button("削除", 13)
		del_btn.pressed.connect(func() -> void:
			deck_presets.erase(pname)
			store_save()
			show_deckbuild())
		prow.add_child(del_btn)
	if preset_names.is_empty():
		side.add_child(make_label("（保存されたプリセットはありません）", 12, Color(0.7, 0.78, 0.85)))
	var back := make_button("タイトルに戻る", 14)
	back.pressed.connect(show_title)
	side.add_child(back)
	side.add_child(make_label("熱コストは左のオレンジ色バッジ（数字=温度の上昇量）。\n効果は名前の下に黄色で表示。\n枠の色: 灰=弱い / 青=普通 / 黄=強い", 12, Color(0.7, 0.78, 0.85)))
	refresh_build(total_label, count_labels, row_panels, deck_list_label, start_btn)

func refresh_build(total_label: Label, count_labels: Dictionary, row_panels: Dictionary, deck_list_label: Label, start_btn: Button) -> void:
	total_label.text = "現在の枚数: %d / %d" % [build_total(), DECK_SIZE]
	var lines: Array = []
	for tier in [2, 1, 0]:
		for id in POOL:
			if card_tier(id) == tier:
				(count_labels[id] as Label).text = "%d/%d" % [int(build_counts[id]), max_copies_for(id)]
				var panel := row_panels[id] as PanelContainer
				var bg := Color(0.13, 0.2, 0.28, 0.98) if int(build_counts[id]) > 0 else Color(0.09, 0.12, 0.17, 0.95)
				panel.add_theme_stylebox_override("panel", build_card_style(bg, TIER_COLORS[tier]))
				if int(build_counts[id]) > 0:
					lines.append("・%s ×%d" % [CARDS[id]["name"], int(build_counts[id])])
	if lines.is_empty():
		lines.append("（まだカードが選ばれていません）")
	deck_list_label.text = "\n".join(lines)
	start_btn.disabled = build_total() != DECK_SIZE

# ---------------------------------------------------------------- ラン開始
func resume_run(saved: Dictionary) -> void:
	tutorial_mode = false
	overclock_heat_extra = 0
	run_a5_counted = int(saved.get("stage", 1)) >= 9
	run_bike = str(saved.get("bike", "lightning"))
	selected_bike = run_bike
	run_can_extra = bool(saved.get("can_extra", false))
	run_traits = saved.get("traits", {})
	selected_ascension = int(saved["ascension"])
	route = str(saved["route"])
	perm_buff = int(saved["perm_buff"])
	run_deck.clear()
	for id in saved["deck"]:
		run_deck.append(str(id))
	stage = int(saved["stage"])
	run_active = true
	skip_stage_loss = true
	start_stage()

func start_run() -> void:
	if run_active and not run_a5_counted:
		reset_a5_streak()
	run_active = true
	tutorial_mode = false
	overclock_heat_extra = 0
	run_a5_counted = false
	run_bike = selected_bike
	run_can_extra = bool(get_persistent_flag("a5_cleared", false)) and selected_ascension >= 5
	run_traits = roll_run_traits()
	run_deck.clear()
	for id in POOL:
		for i in int(build_counts[id]):
			run_deck.append(id)
	if selected_ascension >= 5:
		run_deck.append("slug")
	perm_buff = 0
	route = ""
	stage = 1
	next_start_bonus = 0
	next_cost_mod = 0
	next_target_mult = 1.0
	log_lines.clear()
	start_stage()

func compute_target() -> int:
	var t := float(BASE_TARGETS[stage - 1])
	if selected_ascension >= 1:
		t *= 1.15
	if selected_ascension >= 5:
		t *= 1.15
	if route == "a" and stage >= 3 and stage <= 6:
		t *= 1.05
	if route == "b" and stage >= 3 and stage <= 6:
		t *= 0.97
	if run_bike == "frost":
		t *= 0.85
	if run_bike == "holy":
		t *= 1.3
	t *= next_target_mult
	return int(round(t))

func start_stage() -> void:
	overlay.visible = false
	battle_ui.visible = true
	end_turn_btn.visible = false
	set_bg(STAGE_BG[stage_key()])
	if selected_ascension >= 3 and stage >= 2 and run_deck.size() > 1 and not skip_stage_loss:
		var removed: String = run_deck[rng.randi_range(0, run_deck.size() - 1)]
		run_deck.erase(removed)
		add_log("【アセンション】嵐で %s がデッキから失われた" % CARDS[removed]["name"])
	skip_stage_loss = false
	stage_cost_mod = next_cost_mod
	next_cost_mod = 0
	target = compute_target()
	next_target_mult = 1.0
	speed = BASE_START_SPEED + next_start_bonus
	if selected_ascension >= 2:
		speed -= 2
	next_start_bonus = 0
	temperature = 10 if run_bike == "frost" else TEMP_START
	if stage == 9:
		temperature += 10
	temperature += next_temp_bonus
	next_temp_bonus = 0
	stage_buff = 0
	pending_discount = 0
	pending_double = false
	pending_double_all = false
	pending_discard_pick = false
	cards_played = 0
	last_gain = 0
	junk_generated = 0
	zero_played = 0
	draw_pile = run_deck.duplicate()
	if has_trait("road"):
		draw_pile.append("slug")
		draw_pile.append("slug")
	draw_pile.shuffle()
	hand.clear()
	played_pile.clear()
	var hand_size := HAND_SIZE
	if run_bike == "holy":
		hand_size = 10
	for i in hand_size:
		draw_card()
	add_log("―― ステージ%d: %s ―― 目標速度 %d" % [stage, STAGE_NAMES[stage_key()], target])
	if not stage_traits().is_empty():
		add_log("【ステージ特性】%s" % trait_names_text())
	if has_trait("road"):
		add_log("悪路: 山札にスラグ2枚が混ざった")
	refresh_battle()
	save_run()

func draw_card() -> void:
	if draw_pile.is_empty():
		return
	hand.append(draw_pile.pop_back())

func total_buff() -> int:
	return stage_buff + perm_buff

func global_cost_mod() -> int:
	var m := stage_cost_mod
	if selected_ascension >= 4 and stage >= 5:
		m += 1
	return m

func effective_cost(id: String) -> int:
	# 熱コスト: 基本はカードコスト×2。冷却カード以外は効果強化の分だけ追加で熱を持つ
	var c: Dictionary = CARDS[id]
	if str(c["special"]) == "overclock":
		# オーバークロックは基本発熱3＋使用するたびラン中恒久的に+10
		return maxi(0, 3 + overclock_heat_extra + global_cost_mod() * 2 - pending_discount * 2)
	var heat := maxi(0, int(c["cost"]) * 2 + global_cost_mod() * 2 - pending_discount * 2)
	if int(c.get("cool", 0)) == 0:
		heat += total_buff()
	return heat

# 使用条件のあるカードの判定（条件を満たさない間は使えない）
func card_usable(id: String) -> bool:
	match str(CARDS[id]["special"]):
		"pitload":
			return draw_pile.size() <= 15
		"heatex":
			return speed < 100
	return true

# ---------------------------------------------------------------- バトル表示
func refresh_battle() -> void:
	var route_txt := ""
	if route != "" and stage >= 3 and stage <= 6:
		route_txt = " ルート" + route.to_upper()
	var stage_txt := "STAGE %d/8" % stage
	if stage == 9:
		stage_txt = "EXTRA STAGE"
	if tutorial_mode:
		stage_txt = "TUTORIAL"
	stage_label.text = "%s  %s%s 【特性: %s】" % [stage_txt, STAGE_NAMES[stage_key()], route_txt, trait_names_text()]
	gauge.max_value = target
	gauge.value = clampi(speed, 0, target)
	if temp_gauge != null:
		temp_gauge.value = temperature
		temp_label.text = "温度 %d" % temperature
		if temperature >= 80:
			temp_fill.bg_color = Color(0.95, 0.3, 0.2)
		elif temperature >= 55:
			temp_fill.bg_color = Color(0.95, 0.75, 0.25)
		else:
			temp_fill.bg_color = Color(0.35, 0.8, 0.45)
	speed_label.text = "速度 %d" % speed
	target_label.text = "目標 %d（あと %d）" % [target, maxi(0, target - speed)]
	info_label.text = "【目標】速度 %d 到達で突破\n現在速度: %d\nエンジン温度: %d/%d（100でオーバーヒート: 速度半分）\nコンボ: %d連%s\n効果強化: +%d\n山札: %d枚 / 使用済み: %d枚\nスラグ総数: %d枚 / 0コスト使用: %d枚\nデッキ残り（ラン全体）: %d枚\nアセンション: A%d\nバイク: %s\nステージ特性: %s" % [target, speed, temperature, TEMP_MAX, cards_played, (" / 次のカードの効果2倍" if pending_double_all else (" / 次の速度増加2倍" if pending_double else "")), total_buff(), draw_pile.size(), played_pile.size(), slug_count(), zero_played, run_deck.size(), selected_ascension, bike_name(run_bike), trait_names_text()]
	if tutorial_mode:
		info_label.text = "【チュートリアル】ステップ%d/5 ― %s\n" % [mini(tutorial_step + 1, 5), TUTORIAL_HINTS[mini(tutorial_step, 4)]] + info_label.text
	if pending_discard_pick:
		info_label.text = "【トレードイン】捨てる手札をクリックで選んでください（灰→1ドロー / 青→2ドロー / 黄→3ドロー）\n" + info_label.text
	for c in hand_box.get_children():
		c.queue_free()
	for i in hand.size():
		hand_box.add_child(make_card_button(i, hand[i]))
	check_stuck()

func preview_gain(id: String) -> String:
	match id:
		"chain":
			return str(4 + cards_played * 2)
		"shiftup":
			return str(3 + cards_played)
		"redzone":
			return "14" if cards_played >= 4 else "6"
		"wind":
			return str(3 + total_buff() * 2)
		"gamble":
			return "4〜18"
		"draft":
			return str(6 + (6 if last_gain >= 7 else 0))
		"junkpress":
			return str(2 + slug_count() * 3)
		"recycle":
			var n := 0
			for x in hand:
				if x == "slug":
					n += 1
			for x in draw_pile:
				if x == "slug":
					n += 1
			return str(n * 5)
		"feather":
			return str(3 + (4 if draw_pile.size() <= 8 else 0))
		"lastgear":
			return str(maxi(0, 16 - draw_pile.size()) * 2)
		"swarm":
			return str(zero_played * 5)
		"thermo":
			return str(temperature / 2)
	return str(int(CARDS[id]["gain"]))

# デッキ構築画面のカード行用（小型）スタイル
func build_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.set_corner_radius_all(7)
	st.set_border_width_all(3)
	st.border_color = border
	st.content_margin_left = 8
	st.content_margin_right = 8
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	return st

func card_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.set_corner_radius_all(10)
	st.set_border_width_all(width)
	st.border_color = border
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	return st

func make_card_button(idx: int, id: String) -> Control:
	var c: Dictionary = CARDS[id]
	var cost := effective_cost(id)
	var afford := true
	var b := Button.new()
	b.custom_minimum_size = Vector2(168, 224)
	b.text = ""
	var bgc := Color(0.1, 0.16, 0.24)
	if int(c["junk_add"]) > 0:
		bgc = Color(0.3, 0.13, 0.13)
	elif id == "slug":
		bgc = Color(0.17, 0.17, 0.19)
	var border: Color = TIER_COLORS[card_tier(id)]
	var bw := 6 if card_tier(id) == 2 else 4
	b.add_theme_stylebox_override("normal", card_style(bgc, border, bw))
	b.add_theme_stylebox_override("hover", card_style(bgc.lightened(0.18), border, bw))
	b.add_theme_stylebox_override("pressed", card_style(bgc.darkened(0.15), border, bw))
	b.add_theme_stylebox_override("disabled", card_style(Color(0.08, 0.09, 0.11), Color(0.35, 0.38, 0.42), 2))
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 5)
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 10
	vb.offset_top = 8
	vb.offset_right = -10
	vb.offset_bottom = -8
	b.add_child(vb)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 6)
	vb.add_child(head)
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.9, 0.45, 0.15) if cost > 0 else Color(0.35, 0.65, 0.4)
	bst.set_corner_radius_all(6)
	bst.content_margin_left = 8
	bst.content_margin_right = 8
	bst.content_margin_top = 2
	bst.content_margin_bottom = 2
	badge.add_theme_stylebox_override("panel", bst)
	var cost_label := make_label(str(cost), 22, Color(0.08, 0.08, 0.1))
	cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(cost_label)
	head.add_child(badge)
	var name_label := make_label(str(c["name"]), 15, Color(0.95, 0.97, 1.0))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(name_label)
	var gain_val := preview_gain(id)
	var has_gain := gain_val != "0"
	if has_gain:
		var gl := make_label("速度 +%s" % gain_val, 23, Color(1.0, 0.85, 0.4))
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(gl)
	var sub_lines: Array = []
	if int(c["draw"]) > 0:
		sub_lines.append("ドロー %d" % int(c["draw"]))
	if int(c["buff"]) > 0:
		sub_lines.append("効果強化 +%d" % int(c["buff"]))
	if int(c["junk_add"]) > 0:
		sub_lines.append("スラグ +%d" % int(c["junk_add"]))
	if int(c.get("cool", 0)) > 0:
		sub_lines.append("冷却 -%d" % int(c["cool"]))
	match str(c["special"]):
		"tradein":
			sub_lines.append("手札1枚を選んで捨て→そのレア度でドロー")
		"pitload":
			sub_lines.append("山札15枚以下の時だけ使用可（現在 %d枚）" % draw_pile.size())
		"heatex":
			sub_lines.append("速度100未満の時だけ使用可")
		"overclock":
			sub_lines.append("次のカードの効果2倍 / 発熱累計+%d" % overclock_heat_extra)
		"reboot":
			sub_lines.append("使うとこのカードは消去される")
	if not sub_lines.is_empty():
		var sl := make_label(" / ".join(sub_lines), 15, Color(0.55, 0.9, 1.0))
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(sl)
	if not has_gain and sub_lines.is_empty():
		var pl := make_label("サポート", 15, Color(0.55, 0.9, 1.0))
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(pl)
	var desc_label := make_label(str(c["desc"]), 12, Color(0.8, 0.85, 0.92))
	desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(desc_label)
	b.disabled = false
	b.pressed.connect(func() -> void:
		if pending_discard_pick:
			pick_discard(idx)
		else:
			play_card(idx))
	return b

# トレードイン等で捨てる手札をクリックで選んだときの処理
func pick_discard(idx: int) -> void:
	if not pending_discard_pick or idx < 0 or idx >= hand.size():
		return
	pending_discard_pick = false
	var id: String = hand[idx]
	hand.remove_at(idx)
	played_pile.append(id)
	var draw_n: int = [1, 2, 3][card_tier(id)]
	for d in draw_n:
		draw_card()
	add_log("トレードイン: %s を捨てて %d枚ドロー" % [CARDS[id]["name"], draw_n])
	refresh_battle()

# ---------------------------------------------------------------- カード使用
func slug_count() -> int:
	var n := 0
	for id in draw_pile:
		if id == "slug":
			n += 1
	for id in hand:
		if id == "slug":
			n += 1
	for id in played_pile:
		if id == "slug":
			n += 1
	return n

func play_card(idx: int) -> void:
	if idx < 0 or idx >= hand.size():
		return
	if pending_discard_pick:
		add_log("先に捨てるカードをクリックで選んでください")
		return
	var id: String = hand[idx]
	if tutorial_mode:
		var expected: String = TUTORIAL_SEQ[mini(tutorial_step, TUTORIAL_SEQ.size() - 1)]
		if id != expected:
			add_log("チュートリアル: まずは「%s」を使おう" % CARDS[expected]["name"])
			return
	if not card_usable(id):
		add_log("「%s」は今は使えない（使用条件を満たしていない）" % CARDS[id]["name"])
		return
	var c: Dictionary = CARDS[id]
	var heat := effective_cost(id)
	var prev_last_gain := last_gain
	var doubling_all := pending_double_all
	pending_double_all = false
	pending_discount = 0
	temperature += heat
	if has_trait("heat"):
		temperature += 2
	hand.remove_at(idx)
	played_pile.append(id)
	cards_played += 1
	if int(c["cost"]) == 0:
		zero_played += 1
	if c["special"] == "purge":
		var purged := 0
		var i := hand.size() - 1
		while i >= 0:
			if hand[i] == "slug":
				hand.remove_at(i)
				played_pile.append("slug")
				purged += 1
			i -= 1
		if purged > 0:
			add_log("スラグ %d枚を除去した" % purged)
	var gain := int(c["gain"])
	match c["special"]:
		"chain":
			gain = 4 if run_bike == "holy" else 4 + (cards_played - 1) * 2
		"wind":
			gain = 3 + total_buff() * 2
		"gamble":
			gain = rng.randi_range(4, 18)
		"draft":
			gain = 6 + (6 if prev_last_gain >= 7 else 0)
		"shiftup":
			gain = 3 if run_bike == "holy" else 3 + (cards_played - 1)
		"redzone":
			gain = 6
			if cards_played >= 5 and run_bike != "holy":
				gain += 8
		"junkpress":
			gain = 2 + slug_count() * 3
		"recycle":
			var burned := 0
			var hi := hand.size() - 1
			while hi >= 0:
				if hand[hi] == "slug":
					hand.remove_at(hi)
					burned += 1
				hi -= 1
			var di := draw_pile.size() - 1
			while di >= 0:
				if draw_pile[di] == "slug":
					draw_pile.remove_at(di)
					burned += 1
				di -= 1
			gain = burned * 5
			if burned > 0:
				add_log("リサイクル炉: スラグ %d枚を燃焼" % burned)
		"feather":
			gain = 3
			if draw_pile.size() <= 8:
				gain += 4
		"lastgear":
			gain = maxi(0, 16 - draw_pile.size()) * 2
		"swarm":
			gain = zero_played * 5
		"thermo":
			gain = temperature / 2
	var eff_gain := 0
	if gain > 0:
		var buff_part := total_buff()
		if has_trait("wind"):
			buff_part = buff_part / 2
		eff_gain = gain + buff_part
		if pending_double or doubling_all:
			eff_gain *= 2
			pending_double = false
			add_log("オーバークロック: 効果2倍！" if doubling_all else "ツインターボ: 速度増加2倍！")
		if run_bike == "flame":
			var fm := bike_gain_mult()
			if fm != 1.0:
				eff_gain = int(round(float(eff_gain) * fm))
				add_log("フレイムバイク: 温度帯補正で速度増加 ×%.1f" % fm)
		speed += eff_gain
	last_gain = eff_gain
	if int(c["buff"]) > 0:
		stage_buff += int(c["buff"]) * (2 if doubling_all else 1)
	match c["special"]:
		"discount1":
			pending_discount = 1
		"discount2":
			pending_discount = 2
		"overclock":
			pending_double_all = true
			overclock_heat_extra += 10
			add_log("オーバークロック: 次のカードの効果が2倍に（発熱コスト累計+%d）" % overclock_heat_extra)
		"pitload":
			var returned := hand.size()
			while not hand.is_empty():
				draw_pile.append(hand.pop_back())
			draw_pile.shuffle()
			add_log("ピットリロード: 手札 %d枚を山札に戻してシャッフル" % returned)
		"heatex":
			var old_speed := speed
			speed = temperature
			temperature = old_speed
			add_log("ヒートエクスチェンジ: 温度と速度を入れ替えた（速度 %d / 温度 %d）" % [speed, temperature])
		"topcycle":
			var discarded := 0
			for t in 5:
				if not draw_pile.is_empty():
					played_pile.append(draw_pile.pop_back())
					discarded += 1
			add_log("トップサイクル: 山札の上から %d枚を捨てた" % discarded)
		"reboot":
			var back_n := played_pile.size()
			for pid in played_pile:
				draw_pile.append(pid)
			played_pile.clear()
			draw_pile.erase(id)
			draw_pile.shuffle()
			run_deck.erase(id)
			add_log("リブートドライブ: 使用済み %d枚を山札に戻した。このカードは消去された" % back_n)
		"tradein":
			if hand.is_empty():
				add_log("トレードイン: 捨てる手札がない")
			else:
				pending_discard_pick = true
				add_log("トレードイン: 捨てるカードをクリックで選んでください")
		"burnout":
			for b in 2:
				if not draw_pile.is_empty():
					played_pile.append(draw_pile.pop_back())
			add_log("バーンアウト: 山札を2枚捨てた（残り%d枚）" % draw_pile.size())
		"massprod":
			draw_pile.append("chibi")
			draw_pile.append("chibi")
			draw_pile.append("chibi")
			draw_pile.shuffle()
			add_log("量産ライン: ちびブースト3枚を山札に追加")
	for j in int(c["junk_add"]):
		draw_pile.append("slug")
		junk_generated += 1
	if int(c["junk_add"]) > 0:
		draw_pile.shuffle()
		add_log("デッキにスラグ %d枚が混ざった" % int(c["junk_add"]))
	var draw_n := int(c["draw"])
	if c["special"] == "slipbonus" and cards_played >= 3 and run_bike != "holy" and not has_trait("long"):
		draw_n += 1
	if c["special"] == "endless" and cards_played >= 4 and run_bike != "holy" and not has_trait("long"):
		draw_n += 1
	if c["special"] == "twin":
		pending_double = true
	if doubling_all and draw_n > 0:
		draw_n *= 2
	for d in draw_n:
		draw_card()
	var cool_amount := int(c.get("cool", 0))
	if c["special"] == "vent":
		if speed >= 10:
			speed -= 10
			cool_amount = 40
			add_log("放熱フィン: 速度10を放熱に回した")
		else:
			cool_amount = 20
	if doubling_all and cool_amount > 0:
		cool_amount *= 2
	if cool_amount > 0 and run_bike == "frost":
		cool_amount = int(round(float(cool_amount) * 1.5))
	if cool_amount > 0:
		temperature = maxi(0, temperature - cool_amount)
		add_log("冷却 -%d → 温度 %d" % [cool_amount, temperature])
	if temperature >= TEMP_MAX:
		speed = speed / 2
		temperature = TEMP_OVERHEAT_FLOOR
		add_log("【オーバーヒート】エンジンが焼きついた！ 速度が半分になり、温度は %d まで低下" % TEMP_OVERHEAT_FLOOR)
	add_log("%s 使用（熱+%d / 速度+%d）→ 速度 %d / 温度 %d" % [c["name"], heat, eff_gain, speed, temperature])
	if tutorial_mode and tutorial_step < TUTORIAL_SEQ.size():
		tutorial_step += 1
		if tutorial_step < TUTORIAL_SEQ.size():
			add_log("ステップ%d: %s" % [tutorial_step + 1, TUTORIAL_HINTS[tutorial_step]])
	if speed >= target:
		on_stage_clear()
		return
	refresh_battle()

func is_stuck() -> bool:
	return hand.is_empty()

func check_stuck() -> void:
	if tutorial_mode:
		end_turn_btn.text = "チュートリアルをやめる"
		end_turn_btn.visible = true
		return
	end_turn_btn.text = "ターンエンド（走行終了）"
	if speed >= target:
		return
	end_turn_btn.visible = is_stuck()

func _on_turn_end_pressed() -> void:
	if tutorial_mode:
		tutorial_mode = false
		show_title()
		return
	if pending_discard_pick:
		add_log("先に捨てるカードをクリックで選んでください")
		return
	show_game_over("速度が尽きたか、使えるカードがなくなった。嵐に飲まれた…")

# ---------------------------------------------------------------- ステージクリア後
func on_stage_clear() -> void:
	add_log("ステージ%d 突破！（速度 %d / 目標 %d）" % [stage, speed, target])
	if tutorial_mode:
		show_tutorial_clear()
		return
	if stage == 9:
		set_persistent_flag("holy_unlocked", true)
		unlock_achievement("stage9")
		show_game_clear()
		return
	if stage >= 8:
		if selected_ascension >= 5:
			record_a5_clear()
		if run_can_extra and selected_ascension >= 5:
			show_extra_intro()
			return
		show_game_clear()
		return
	if stage % 2 == 1:
		show_good_event()
	else:
		show_bad_event()

func event_shell(title: String, color: Color) -> void:
	battle_ui.visible = false
	overlay.visible = true
	clear_overlay()
	overlay_box.add_child(make_label(title, 28, color))
	set_bg(STAGE_BG[stage_key()])

func after_event() -> void:
	if stage == 2 and route == "":
		show_route_choice()
		return
	stage += 1
	start_stage()

func show_good_event() -> void:
	event_shell("ステージ%d クリア ― 追い風イベント" % stage, Color(0.65, 0.95, 0.85))
	overlay_box.add_child(make_label("有利な出来事が発生。どちらか1つを選んでください。", 15))
	var choices: Array = [
		{"t": "整備班の合流", "d": "デッキと山札からスラグを全て取り除く", "f": "fix"},
		{"t": "予備タンク装着", "d": "次のステージの開始速度 +8", "f": "tank"},
		{"t": "強化パーツ入手", "d": "このラン中、速度増加効果 +1（永続）", "f": "perm"},
		{"t": "補給トラック", "d": "「ニトロ噴射」1枚をデッキに追加", "f": "nitro"},
		{"t": "軽量化", "d": "デッキからランダムに1枚を取り除く（デッキ圧縮）", "f": "thin"},
		{"t": "冷却材の発見", "d": "「水冷システム」1枚をデッキに追加", "f": "watercool"},
		{"t": "整備士の知恵", "d": "次のステージは全カードの熱コスト-2", "f": "coolwisdom"},
		{"t": "追い風予報", "d": "次のステージの目標速度 -10%", "f": "tailwind"},
		{"t": "補給ドローン", "d": "「リカバリー走行」1枚をデッキに追加", "f": "recover"},
		{"t": "ちびブースト量産", "d": "「ちびブースト」2枚をデッキに追加", "f": "chibi2"},
	]
	choices.shuffle()
	for i in 3:
		var ch: Dictionary = choices[i]
		var b := make_button("%s ― %s" % [ch["t"], ch["d"]], 15)
		b.pressed.connect(func() -> void:
			apply_good_event(ch["f"])
			after_event())
		overlay_box.add_child(b)

func apply_good_event(f: String) -> void:
	match f:
		"fix":
			while run_deck.has("slug"):
				run_deck.erase("slug")
		"tank":
			next_start_bonus = 8
		"perm":
			perm_buff += 1
		"nitro":
			run_deck.append("nitro")
		"thin":
			if run_deck.size() > 1:
				run_deck.remove_at(rng.randi_range(0, run_deck.size() - 1))
		"watercool":
			run_deck.append("watercool")
		"coolwisdom":
			next_cost_mod = -1
		"tailwind":
			next_target_mult = 0.9
		"recover":
			run_deck.append("recover")
		"chibi2":
			run_deck.append("chibi")
			run_deck.append("chibi")

func show_bad_event() -> void:
	event_shell("ステージ%d クリア ― 嵐の爪痕" % stage, Color(1.0, 0.6, 0.5))
	var events: Array = [
		{"t": "パンク！", "d": "スラグ2枚がデッキに加わった", "f": "puncture"},
		{"t": "エンジン不調", "d": "次のステージは全カードの熱コスト+2", "f": "engine"},
		{"t": "嵐の直撃", "d": "デッキからランダムに1枚が失われた", "f": "lose"},
		{"t": "視界不良", "d": "次のステージの目標速度 +10%", "f": "fog"},
		{"t": "熱ダレ", "d": "次のステージは開始温度+15", "f": "heatdare"},
		{"t": "向かい風", "d": "次のステージの開始速度-5", "f": "headwind"},
		{"t": "部品の摩耗", "d": "このラン中の効果強化が1下がった", "f": "wear"},
	]
	var ev: Dictionary = events[rng.randi_range(0, events.size() - 1)]
	if route == "b" and ev["f"] == "puncture":
		ev = {"t": "泥濘の旧市街", "d": "ルートBの悪路でスラグ3枚がデッキに加わった", "f": "puncture3"}
	match ev["f"]:
		"puncture":
			run_deck.append("slug")
			run_deck.append("slug")
		"puncture3":
			run_deck.append("slug")
			run_deck.append("slug")
			run_deck.append("slug")
		"engine":
			next_cost_mod = 1
		"lose":
			if run_deck.size() > 1:
				run_deck.remove_at(rng.randi_range(0, run_deck.size() - 1))
		"fog":
			next_target_mult = 1.1
		"heatdare":
			next_temp_bonus = 15
		"headwind":
			next_start_bonus = -5
		"wear":
			perm_buff = maxi(-3, perm_buff - 1)
	overlay_box.add_child(make_label("%s ― %s" % [ev["t"], ev["d"]], 17))
	var b := make_button("受け入れて進む", 17)
	b.pressed.connect(after_event)
	overlay_box.add_child(b)

func show_route_choice() -> void:
	event_shell("ルート選択 ― ステージ3〜6の進路", Color(0.65, 0.95, 0.85))
	overlay_box.add_child(make_label("分岐はここだけ。選んだルートでステージ3〜6が決まります。", 15))
	var a := make_button("ルートA: 山岳ルート ― 目標速度+5%。特性: %s" % run_trait_sequence_text(), 15)
	a.pressed.connect(func() -> void:
		route = "a"
		stage = 3
		start_stage())
	overlay_box.add_child(a)
	var b := make_button("ルートB: 旧市街ルート ― 目標速度-3%、不利イベント重め。特性: %s" % run_trait_sequence_text(), 15)
	b.pressed.connect(func() -> void:
		route = "b"
		stage = 3
		start_stage())
	overlay_box.add_child(b)

# ---------------------------------------------------------------- 終了画面
func show_game_over(reason: String) -> void:
	if not run_a5_counted:
		reset_a5_streak()
	clear_run_save()
	event_shell("GAME OVER ― ステージ%dで力尽きた" % stage, Color(1.0, 0.55, 0.5))
	overlay_box.add_child(make_label(reason, 16))
	overlay_box.add_child(make_label("到達速度 %d / 目標 %d" % [speed, target], 15))
	var retry := make_button("タイトルに戻る", 18)
	retry.pressed.connect(show_title)
	overlay_box.add_child(retry)

func show_game_clear() -> void:
	clear_run_save()
	set_persistent_flag("ascension_%d_cleared" % selected_ascension, true)
	if selected_ascension >= 5:
		set_persistent_flag("a5_cleared", true)
	if selected_ascension == 0:
		unlock_achievement("a0")
	if selected_ascension < 5:
		reset_a5_streak()
	event_shell("GAME CLEAR ― 天災を抜けた！", Color(0.65, 0.95, 0.85))
	set_bg("bg1")
	var msg := "8ステージ全てを突破。アセンション A%d クリア！" % selected_ascension
	if stage == 9:
		msg = "隠しステージ9「天災の真核」を突破！ アセンション A%d クリア！\n隠しバイク「ホーリーバイク」が解放されました！" % selected_ascension
	if selected_ascension >= unlocked_ascension and unlocked_ascension < 5:
		unlocked_ascension += 1
		store_save()
		msg += "\nアセンション A%d が解放されました。次は更なる嵐へ。" % unlocked_ascension
	if not ach_toast_lines.is_empty():
		msg += "\n【実績解除】%s" % " / ".join(ach_toast_lines)
		ach_toast_lines.clear()
	overlay_box.add_child(make_label(msg, 17))
	var b := make_button("タイトルに戻る", 18)
	b.pressed.connect(show_title)
	overlay_box.add_child(b)

# ---------------------------------------------------------------- バイク
func bike_unlocked(id: String) -> bool:
	match id:
		"flame":
			return unlocked_ascension >= 1
		"holy":
			return bool(get_persistent_flag("holy_unlocked", false))
	return true

func bike_name(id: String) -> String:
	return str(BIKES[id]["name"])

func bike_gain_mult() -> float:
	if run_bike != "flame":
		return 1.0
	if temperature >= 80:
		return 1.4
	if temperature >= 50:
		return 1.2
	return 0.7

func show_bike_select() -> void:
	overlay.visible = true
	battle_ui.visible = false
	clear_overlay()
	overlay_box.custom_minimum_size = Vector2(680, 0)
	overlay_box.add_child(make_label("バイク選択 ― デッキ構築の前に愛車を選ぼう", 24, Color(0.65, 0.95, 0.85)))
	for id in ["lightning", "flame", "frost", "holy"]:
		var b: Dictionary = BIKES[id]
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", card_style(Color(0.09, 0.12, 0.17, 0.95), b["color"], 4))
		overlay_box.add_child(panel)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		panel.add_child(vb)
		var title := str(b["name"])
		if selected_bike == id:
			title += "（選択中）"
		vb.add_child(make_label(title, 19, b["color"]))
		var desc := make_label(str(b["desc"]), 14)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(desc)
		if bike_unlocked(id):
			var sel := make_button("このバイクにする", 15)
			sel.disabled = selected_bike == id
			sel.pressed.connect(func() -> void:
				selected_bike = id
				show_bike_select())
			vb.add_child(sel)
		else:
			vb.add_child(make_label("🔒 %s" % str(b["lock"]), 14, Color(1.0, 0.6, 0.5)))
	var back := make_button("戻る", 15)
	back.pressed.connect(func() -> void:
		if bike_return == "deckbuild":
			show_deckbuild()
		else:
			show_title())
	overlay_box.add_child(back)

# ---------------------------------------------------------------- ステージ特性
# ラン開始時に4種の特性をシャッフルし、ステージ3〜6へ1つずつ割り当てる
func roll_run_traits() -> Dictionary:
	var traits: Array = ["heat", "road", "wind", "long"]
	# Fisher-Yates シャッフル（_ready で randomize 済みの rng を使用）
	for i in range(traits.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = traits[i]
		traits[i] = traits[j]
		traits[j] = tmp
	var result: Dictionary = {}
	for i in 4:
		result[str(3 + i)] = str(traits[i])
	return result

# ルート選択画面用: このランのステージ3〜6の特性名を順に並べる
func run_trait_sequence_text() -> String:
	var names: Array = []
	for n in [3, 4, 5, 6]:
		var t: String = str(run_traits.get(str(n), ""))
		names.append(str(TRAITS[t]["name"]) if t != "" else "？")
	return "/".join(names)

func stage_traits() -> Array:
	if stage >= 3 and stage <= 6 and not run_traits.is_empty():
		var t: String = str(run_traits.get(str(stage), ""))
		if t != "":
			return [t]
	# 旧セーブ（割り当てなし）やステージ1・2・7・8・9は固定の割り当て
	return STAGE_TRAITS.get(stage_key(), [])

func has_trait(t: String) -> bool:
	return stage_traits().has(t)

func trait_names_text() -> String:
	var names: Array = []
	for t in stage_traits():
		names.append(str(TRAITS[t]["name"]))
	return "なし" if names.is_empty() else "・".join(names)

# ---------------------------------------------------------------- デッキ構築のグループ表示
func card_role(id: String) -> String:
	var c: Dictionary = CARDS[id]
	if int(c["draw"]) > 0 or str(c["special"]) in ["slipbonus", "endless", "purge", "tradein"]:
		return "draw"
	if int(c.get("cool", 0)) > 0 or str(c["special"]) == "vent":
		return "cool"
	if int(c["buff"]) > 0 or str(c["special"]) in ["twin", "overclock"]:
		return "buff"
	if str(c["special"]) in ["chain", "shiftup", "redzone", "draft"]:
		return "combo"
	if int(c["gain"]) > 0:
		return "speed"
	return "support"

func deckbuild_groups() -> Array:
	var result: Array = []
	if build_group_mode == 1:
		var roles: Array = [["draw", "ドロー"], ["cool", "冷却"], ["buff", "強化・軽減"], ["combo", "コンボ・連携"], ["speed", "加速"], ["support", "生成・サポート"]]
		for r in roles:
			var ids: Array = []
			for id in POOL:
				if card_role(id) == str(r[0]):
					ids.append(id)
			result.append([str(r[1]), Color(0.55, 0.9, 1.0), ids])
	elif build_group_mode == 2:
		for ax in ["スラグ軸", "圧縮軸", "量産軸", "コンボ軸", ""]:
			var ids2: Array = []
			for id in POOL:
				if axis_tag(id) == ax:
					ids2.append(id)
			result.append([("その他（軸なし）" if ax == "" else ax), Color(0.55, 0.9, 1.0), ids2])
	else:
		var tier_heads: Array = ["弱いカード（灰色の枠 ― 3枚まで）", "普通のカード（青の枠 ― 2枚まで）", "強いカード（黄色の枠 ― 1枚まで）"]
		for tier in [2, 1, 0]:
			var ids3: Array = []
			for id in POOL:
				if card_tier(id) == tier:
					ids3.append(id)
			result.append([tier_heads[tier], TIER_COLORS[tier], ids3])
	for g in result:
		var arr: Array = g[2]
		arr.sort_custom(func(a: String, b: String) -> bool:
			if int(CARDS[a]["cost"]) != int(CARDS[b]["cost"]):
				return int(CARDS[a]["cost"]) < int(CARDS[b]["cost"])
			return str(CARDS[a]["name"]) < str(CARDS[b]["name"]))
	return result

# ---------------------------------------------------------------- 遊び方
func show_howto() -> void:
	overlay.visible = true
	battle_ui.visible = false
	clear_overlay()
	overlay_box.custom_minimum_size = Vector2(680, 0)
	overlay_box.add_child(make_label("遊び方", 26, Color(0.65, 0.95, 0.85)))
	var text := "【目的】30枚のデッキを組み、8ステージ全てで目標速度に到達すればクリア。\n\n【速度と温度】速度はクリアの目標。カードを使うとエンジン温度が上がり、100に達するとオーバーヒート（速度が半分になり、温度は40まで低下）。冷却カードで温度を管理しよう。\n\n【コンボ】カードを使うたびコンボ数が増え、コンボ参照カードが強くなる。スリップストリーム等の追加ドローもコンボが条件。\n\n【デッキ構築】同名は灰色枠3枚・青色枠2枚・黄色枠1枚まで。スラグ軸・圧縮軸・量産軸・コンボ軸を意識すると組みやすい。表示の切り替え（強さ順／役割別／軸別）や軸プリセットも活用しよう。\n\n【バイク】デッキ構築前に4台から選べる。フレイムはA0クリア、ホーリーは隠しステージ9クリアで解放される。\n\n【ステージ特性】高温地帯・悪路・強風地帯・長距離コースなど、ステージごとに特性がある。バトル画面の上部と情報パネルに表示される。ステージ3〜6の特性はランごとにランダムで入れ替わる（ルート選択画面でそのランの割り当てを確認できる）。\n\n【イベント】奇数ステージの後は有利なイベント（3択）、偶数ステージの後は不利なイベントが発生する。ステージ2の後にはルート選択。\n\n【隠し要素】A5をクリアした後のA5ランでステージ8を突破すると、隠しステージ9「天災の真核」に突入できる。\n\n【アセンション】クリアするたびに高い難易度が解放される（最大A5）。\n\n【実績】A0クリア、A5クリア、隠しステージ9クリア、A5の2回連続クリアで実績が解除される。タイトルの「実績」ボタンで確認でき、解除状況はセーブデータに残る。A5の連続クリア記録は、A5クリアを挟まない敗北やラン破棄で0に戻る。"
	var l := make_label(text, 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_box.add_child(l)
	var tut := make_button("チュートリアルで練習", 16)
	tut.pressed.connect(start_tutorial)
	overlay_box.add_child(tut)
	var back := make_button("タイトルに戻る", 16)
	back.pressed.connect(show_title)
	overlay_box.add_child(back)

# ---------------------------------------------------------------- チュートリアル
func start_tutorial() -> void:
	tutorial_mode = true
	tutorial_step = 0
	run_active = false
	run_bike = "lightning"
	stage = 1
	route = ""
	target = 30
	speed = BASE_START_SPEED
	temperature = TEMP_START
	stage_buff = 0
	perm_buff = 0
	pending_discount = 0
	pending_double = false
	pending_double_all = false
	pending_discard_pick = false
	overclock_heat_extra = 0
	cards_played = 0
	last_gain = 0
	junk_generated = 0
	zero_played = 0
	stage_cost_mod = 0
	draw_pile = ["gear"]
	hand = ["accel", "coolant", "slip", "chain"]
	played_pile = []
	log_lines.clear()
	overlay.visible = false
	battle_ui.visible = true
	set_bg("bg1")
	add_log("チュートリアル開始！ 目標速度 30 に到達しよう")
	add_log("ステップ1: %s" % TUTORIAL_HINTS[0])
	refresh_battle()

func show_tutorial_clear() -> void:
	tutorial_mode = false
	event_shell("チュートリアル完了！", Color(0.65, 0.95, 0.85))
	overlay_box.add_child(make_label("目標速度に到達！ 加速・冷却・ドロー・コンボの基本はバッチリ。\n次はデッキ構築から本番のランに挑戦しよう。", 16))
	var b1 := make_button("デッキ構築へ", 18)
	b1.pressed.connect(show_deckbuild)
	overlay_box.add_child(b1)
	var b2 := make_button("タイトルに戻る", 16)
	b2.pressed.connect(show_title)
	overlay_box.add_child(b2)

# ---------------------------------------------------------------- 隠しステージ9
func show_extra_intro() -> void:
	event_shell("―― 嵐の先に、まだ何かいる ――", Color(1.0, 0.85, 0.4))
	var intro_text := "ステージ8を突破した先に、隠しステージ9「天災の真核」が姿を現した。\n基礎目標350・開始温度+10・スラグ混入の超高難易度。クリアすれば隠しバイク「ホーリーバイク」が解放される。"
	if not ach_toast_lines.is_empty():
		intro_text += "\n【実績解除】%s" % " / ".join(ach_toast_lines)
		ach_toast_lines.clear()
	overlay_box.add_child(make_label(intro_text, 16))
	var b := make_button("ステージ9へ突入する", 19)
	b.pressed.connect(func() -> void:
		stage = 9
		start_stage())
	overlay_box.add_child(b)
