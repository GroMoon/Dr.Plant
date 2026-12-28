extends Control
class_name MinigameHost
## 진찰 미니게임 진행기. 미니게임 한 판을 골라(기본은 무작위) 띄우고, 끝나면 finished 로 결과를 알린다.
##
## 흐름: 등장 → 제목·안내 → "준비…" → 플레이 → "완료!" → 퇴장.
## 제한 시간이 있으면 남은 시간을 보여 주고, 다 되면 "실패…" 를 띄우고 스스로 닫힌다(어려운 진찰).
## 창 오른쪽의 "진료 생략" 버튼을 누르면 언제든 진찰을 건너뛴다(진료를 안 할 수도 있다는 게임 컨셉, 11-22 사용자 요청).
## 결과의 "skipped" 가 true 가 된다. 버튼은 마우스로만 누른다(키 입력은 미니게임 조작에 쓰이므로 포커스를 받지 않는다).
## 에피소드 대본에서는 `$> stage.minigame(튜토리얼)` 로 부른다(episode_player.gd).
## 요구사항: design/requirements/ch1/02-minigame.md

signal finished(result: Dictionary)

## 미니게임 목록. key 는 문자열 접두사(<key>_TITLE / _HINT / _CONTROLS).
## random 이 false 면 무작위 진찰에 나오지 않고 대본에서 id 로 부를 때만 나온다.
## 디파인은 4화에서 처음 만드는 약이라, 계량은 4화 약 제조에서만 쓴다. 진찰이 아니므로 머리말 · 생략 버튼 문구(header · skip)도 따로 둔다.
const GAMES: Array[Dictionary] = [
	{"id": "stethoscope", "key": "MG_STETHO", "scene": "res://scenes/minigame/stethoscope_tuning.tscn"},
	{"id": "leaf", "key": "MG_LEAF", "scene": "res://scenes/minigame/leaf_wiping.tscn"},
	{"id": "dodge", "key": "MG_DODGE", "scene": "res://scenes/minigame/anxiety_dodge.tscn"},
	{"id": "measure", "key": "MG_MEASURE", "scene": "res://scenes/minigame/define_measuring.tscn", "random": false,
		"header": "MG_HEADER_MAKE", "skip": "MG_SKIP_MAKE"},
	{"id": "pill", "key": "MG_PILL", "scene": "res://scenes/minigame/pill_sorting.tscn"},
	{"id": "listen", "key": "MG_LISTEN", "scene": "res://scenes/minigame/stethoscope_listening.tscn"},
]
const FADE_TIME: float = 0.35
const READY_TIME: float = 1.2
const CLEAR_HOLD: float = 1.3
const STATUS_HOLD: float = 1.4

## 첫 진료에서는 미니게임 방식을 설명하는 줄을 함께 보여준다.
@export var tutorial: bool = false
## 할 미니게임 id. 비우면 무작위로 고른다(직전 판과 같은 것은 피한다).
@export var game_id: String = ""
## 0보다 크면 플레이가 시작된 뒤 이 시간(초) 안에 끝내지 못하면 실패로 끝난다.
@export var time_limit: float = 0.0

## 직전에 한 미니게임. 같은 미니게임이 연달아 나오지 않게 한다.
static var last_game_id: String = ""

@onready var _title: Label = $Header/Title
@onready var _hint: Label = $Header/Hint
@onready var _controls: Label = $Header/Controls
@onready var _tutorial: Label = $Header/Tutorial
@onready var _progress: Label = $Progress
@onready var _time_left: Label = $TimeLeft
@onready var _slot: Control = $Slot
@onready var _status: Label = $Status
@onready var _stamp: Label = $Stamp
@onready var _skip_button: Button = $SkipButton

var _entry: Dictionary = {}
var _game: Minigame = null
var _elapsed: float = 0.0
var _playing: bool = false
## 완료 · 실패 · 생략 중 하나로 닫히는 중이다. 두 번 닫히지 않게 한다.
var _closing: bool = false
var _skipped: bool = false
var _status_tween: Tween = null


static func pick_game_id(exclude: String = "") -> String:
	var pool: Array[String] = []
	for entry: Dictionary in GAMES:
		if entry["id"] != exclude and bool(entry.get("random", true)):
			pool.append(String(entry["id"]))
	if pool.is_empty():
		return String(GAMES[0]["id"])
	return pool.pick_random()


static func find_game(id: String) -> Dictionary:
	for entry: Dictionary in GAMES:
		if entry["id"] == id:
			return entry
	return {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var id: String = game_id if not game_id.is_empty() else pick_game_id(last_game_id)
	_entry = find_game(id)
	if _entry.is_empty():
		push_error("알 수 없는 미니게임: %s" % id)
		_entry = find_game(pick_game_id(last_game_id))
	last_game_id = String(_entry["id"])

	_write_texts()
	_tutorial.visible = tutorial
	_progress.text = ""
	_time_left.visible = time_limit > 0.0
	_update_time_left()
	_stamp.text = tr("MG_CLEAR")
	_stamp.hide()
	_status.text = ""
	_skip_button.pressed.connect(_on_skip_pressed)

	_game = (load(String(_entry["scene"])) as PackedScene).instantiate() as Minigame
	_game.progress_changed.connect(_on_progress_changed)
	_game.status_shown.connect(_on_status_shown)
	_game.completed.connect(_on_completed)
	_slot.add_child(_game)

	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_TIME)
	_show_status(tr("MG_READY"), Minigame.COLOR_TEXT, READY_TIME)
	await get_tree().create_timer(READY_TIME, false).timeout
	if _closing:
		return
	_playing = true
	_game.begin()


## 도중에 언어를 바꾸면 안내도 새 언어로 다시 쓴다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write_texts()


func _write_texts() -> void:
	var key: String = String(_entry["key"])
	_title.text = "%s · %s" % [tr(String(_entry.get("header", "MG_HEADER"))), tr(key + "_TITLE")]
	_hint.text = tr(key + "_HINT")
	_controls.text = tr(key + "_CONTROLS")
	_tutorial.text = tr("MG_TUTORIAL")
	_skip_button.text = tr(String(_entry.get("skip", "MG_SKIP")))


func _process(delta: float) -> void:
	if not _playing:
		return
	_elapsed += delta
	if time_limit > 0.0:
		_update_time_left()
		if _elapsed >= time_limit:
			_on_timed_out()


func current_game() -> Minigame:
	return _game


func current_game_id() -> String:
	return String(_entry.get("id", ""))


func _on_progress_changed(text: String) -> void:
	_progress.text = text


func _on_status_shown(text: String, good: bool) -> void:
	_show_status(text, Minigame.COLOR_GOOD if good else Minigame.COLOR_BAD, STATUS_HOLD)


func _show_status(text: String, color: Color, hold: float) -> void:
	if _status_tween != null and _status_tween.is_valid():
		_status_tween.kill()
	_status.text = text
	_status.add_theme_color_override("font_color", color)
	_status.modulate.a = 1.0
	_status_tween = create_tween()
	_status_tween.tween_interval(hold)
	_status_tween.tween_property(_status, "modulate:a", 0.0, 0.3)


func _update_time_left() -> void:
	var remaining: float = maxf(time_limit - _elapsed, 0.0)
	_time_left.text = tr("MG_TIME_LEFT").format(["%.1f" % remaining])


func _on_completed() -> void:
	if _closing:
		return
	_playing = false
	AudioManager.play_sfx(&"chime")
	await _close_with_stamp(true)


func _on_timed_out() -> void:
	if _closing:
		return
	_playing = false
	_game.stop()
	AudioManager.play_sfx(&"buzz")
	_stamp.text = tr("MG_FAIL")
	_stamp.add_theme_color_override("font_color", Minigame.COLOR_BAD)
	await _close_with_stamp(false)


## "진료 생략": 하던 미니게임을 멈추고 "생략" 도장을 찍고 닫는다.
func _on_skip_pressed() -> void:
	if _closing:
		return
	_playing = false
	_skipped = true
	_game.stop()
	AudioManager.play_select()
	_stamp.text = tr("MG_SKIPPED")
	_stamp.add_theme_color_override("font_color", Minigame.COLOR_TEXT)
	await _close_with_stamp(false)


## 개발자용 건너뛰기(DevSkip): 끝까지 해낸 것으로 닫는다. "진료 생략"과 달리 결과가 완료로 남는다.
func dev_skip() -> void:
	if _closing:
		return
	_game.stop()
	_on_completed()


func _close_with_stamp(complete: bool) -> void:
	_closing = true
	_skip_button.disabled = true
	_stamp.show()
	_stamp.pivot_offset = _stamp.size * 0.5
	_stamp.scale = Vector2(1.6, 1.6)
	_stamp.modulate.a = 0.0
	var pop := create_tween().set_parallel(true)
	pop.tween_property(_stamp, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(_stamp, "modulate:a", 1.0, 0.15)
	await get_tree().create_timer(CLEAR_HOLD, false).timeout
	var out := create_tween()
	out.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	await out.finished
	finished.emit({
		"game": current_game_id(),
		"complete": complete,
		"skipped": _skipped,
		"mistakes": _game.mistakes,
		"time": _elapsed,
	})
