extends Node2D
class_name EpisodePlayer
## 에피소드 진행기. 대본(.dialogue)을 start 부터 끝까지 실행한다.
##
## 대사·선택지는 Dialogue Manager 가 대본에서 한 줄씩 꺼내 주고,
## 화면 연출(방 전환·카메라·페이드·필드 조작·미니게임)은 대본의
## `$> stage.명령(...)` 줄이 이 노드의 공개 함수를 부른다(아래 "연출 명령" 절).
##
## 대사·연출·필드 이동·미니게임이 한 씬 안에서 이어지므로
## 장면마다 씬을 따로 만들지 않고 명령으로 전환한다.

const TITLE_SCENE: String = "res://scenes/title_screen.tscn"
const MINIGAME_SCENE: PackedScene = preload("res://scenes/minigame/minigame_host.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")

## 대본에서 방을 이름으로 부른다: stage.room("clinic")
const ROOMS: Dictionary = {
	"lobby": "res://scenes/field/room_lobby.tscn",
	"clinic": "res://scenes/field/room_clinic.tscn",
}
## 대본에서 전면 연출 씬을 이름으로 부른다: stage.view_open("sunbathing", 1.2)
const VIEWS: Dictionary = {
	"sunbathing": "res://scenes/ch1/sunbathing_view.tscn",
	"sunbathing_day2": "res://scenes/ch1/sunbathing_view_day2.tscn",
	"sunbathing_day3": "res://scenes/ch1/sunbathing_view_day3.tscn",
}
## 인물 겉모습(스프라이트 시트). 대본에서 stage.npc_look("Patient", "frion") 처럼 부른다.
## 진료실 NPC 하나를 환자마다 다른 시트로 바꿔 쓴다. 이름 끝이 _tmp 인 시트는 임시다.
const LOOKS: Dictionary = {
	"patient1": "res://assets/characters/sprite/npc_extra_08_tmp.png",
	"patient2": "res://assets/characters/sprite/npc_extra_02_tmp.png",
	"patient3": "res://assets/characters/sprite/npc_extra_05_tmp.png",
	"patient4": "res://assets/characters/sprite/npc_extra_09_tmp.png",
	"patient5": "res://assets/characters/sprite/npc_extra_10_tmp.png",
	"frion": "res://assets/characters/sprite/frion.png",
}
## 시간대 색조. 대본에서 stage.tint("morning", 초) 처럼 부른다.
const TINTS: Dictionary = {
	"morning": Color(1.0, 0.867, 0.616, 0.18),
	"afternoon": Color(1.0, 0.816, 0.475, 0.30),
	"evening": Color(0.184, 0.157, 0.341, 0.38),
}
## 필드에서 조사 지점을 조사하면 대본의 이 접두사 + 지점 id 구간을 실행한다.
const INSPECT_CUE_PREFIX: String = "inspect_"
## chatter 명령이 켜지면 인물마다 대본의 이 접두사 + 노드 이름(소문자) 구간을 말풍선으로 중얼거린다.
const CHATTER_CUE_PREFIX: String = "chatter_"

## 진료실에서 다음 환자를 부를 때까지의 필드 구간: stage.field(안내, "call_next").
## 조사 지점이 아니라 컴퓨터 메뉴의 "다음 환자 호출"(대본에서 stage.call_next())로 끝난다.
const CALL_NEXT_EXIT: String = "call_next"

## 선택지 질문을 선택지 창에 그대로 띄우는 화자(나레이션 · 시스템). 그 밖의 인물이 묻는 줄은
## 대사창에 이름 · 얼굴창과 함께 먼저 보여 주고, 선택지 창에는 질문을 다시 쓰지 않는다.
const NARRATION_SPEAKERS: Array[String] = ["", "SYSTEM", "알림"]

const FOLLOW_ZOOM: float = 1.6
## 카메라가 플레이어를 따라가는 빠르기(클수록 바짝 붙는다). 예전 물리 틱 lerp(틱마다 8 × delta)와 비슷하게 맞췄다.
const CAMERA_FOLLOW_SPEED: float = 8.0

signal advance_requested

## 실행할 대본.
@export var dialogue: DialogueResource = null
## 대본에서 처음 실행할 구간.
@export var start_cue: String = "start"
## 저장 슬롯에 기록할 이 씬의 경로.
@export var scene_path: String = ""
## 저장 슬롯에 기록할 챕터 번호.
@export var chapter: int = 1
## 저장 슬롯에 기록할 화 번호.
@export var episode: int = 1
## 에피소드가 끝나면 갈 씬. 비우면 타이틀로 돌아간다.
@export var next_scene: String = ""

@onready var _world: Node2D = $World
@onready var _camera: Camera2D = $World/Camera
@onready var _dialogue: DialogueBox = $Ui/DialogueBox
@onready var _choices: ChoiceBox = $Ui/ChoiceBox
@onready var _prompt: Label = $Ui/InteractPrompt
@onready var _hint: Label = $Ui/FieldHint
@onready var _card: Control = $Ui/Card
@onready var _card_label: Label = $Ui/Card/Rows/CardLabel
@onready var _card_title: Label = $Ui/Card/Rows/CardTitle
@onready var _card_sub: Label = $Ui/Card/Rows/CardSub
@onready var _view_layer: CanvasLayer = $ViewLayer
@onready var _minigame_layer: CanvasLayer = $MinigameLayer
@onready var _fade: ColorRect = $FadeLayer/Fade
@onready var _pause_menu: CanvasLayer = $PauseMenu

var _room: FieldRoom = null
var _player: FieldPlayer = null
var _view: Node = null
var _minigame: Node = null
var _chatter: FieldChatter = null
var _camera_follow: bool = false
var _field_active: bool = false
## 지금 필드 구간이 끝나는 지점 id. 필드 구간이 아니면 비어 있다.
var _field_exit: String = ""
## 대본이 필드 구간을 끝내 달라고 했다(컴퓨터의 "다음 환자 호출").
var _field_exit_requested: bool = false
var _awaiting_advance: bool = false
## 대본에 넘겨주는 상태. 대본에서 `stage.` 으로 이 노드를 부른다.
var _states: Array = []


func _ready() -> void:
	_fade.color.a = 1.0
	_prompt.hide()
	_hint.hide()
	_card.hide()
	_states = [{"stage": self}]
	DialogueManager.mutated.connect(_on_dialogue_mutated)
	StoryState.load_from_slot(SaveSystem.current_slot)
	StoryState.chapter = chapter
	StoryState.episode = episode
	AudioManager.stop_bgm(0.8)
	_run()


func _process(delta: float) -> void:
	StoryState.playtime += delta
	_follow_player(delta)


## 카메라 추적. 플레이어가 화면 프레임마다 움직이므로(FieldPlayer._process, 먼저 실행됨) 카메라도 프레임마다 따라간다.
## 프레임 길이와 상관없이 같은 빠르기로 다가가도록 지수 감쇠로 섞는다.
## 반올림하지 않는다 — 화면 픽셀 맞춤은 프로젝트 설정(snap_2d_transforms_to_pixel)이 한다.
func _follow_player(delta: float) -> void:
	if not (_camera_follow and is_instance_valid(_player)):
		return
	var weight: float = 1.0 - exp(-CAMERA_FOLLOW_SPEED * delta)
	_camera.global_position = _camera.global_position.lerp(_player.global_position, weight)


func _unhandled_input(event: InputEvent) -> void:
	if _pause_menu.is_open() or SceneRouter.is_busy() or _minigame != null:
		return
	if not event.is_action_pressed("advance"):
		return
	if _field_active:
		if _room != null and _room.try_interact():
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	if _dialogue.skip():
		return
	if _awaiting_advance:
		advance_requested.emit()


# ── 실행 ──────────────────────────────────────────────────────────────

func _run() -> void:
	if dialogue == null:
		push_error("실행할 대본이 지정되지 않았다.")
		return
	await _play(start_cue)
	await _leave()


## 대본의 cue 구간을 끝(=> END)까지 진행한다.
## 연출 명령은 Dialogue Manager 가 줄을 꺼내는 도중에 실행되고 끝날 때까지 기다린다.
func _play(cue: String) -> void:
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(dialogue, cue, _states)
	while line != null:
		var next_id: String = line.next_id
		if line.responses.is_empty():
			await _say(line)
		else:
			var response: DialogueResponse = await _choose(line)
			next_id = response.next_id
		line = await DialogueManager.get_next_dialogue_line(dialogue, next_id, _states)
	_dialogue.close()


func _say(line: DialogueLine) -> void:
	_dialogue.show_line(line)
	_awaiting_advance = true
	await advance_requested
	_awaiting_advance = false


## 인물이 묻는 줄(예: 환자5 "앞으로 어찌 하면 되겠소?")은 그 인물의 대사로 먼저 보여 주고,
## 대사창을 띄운 채 선택지를 연다. 시스템 질문("약을 처방해줄까?")은 선택지 창에 질문으로 띄운다.
func _choose(line: DialogueLine) -> DialogueResponse:
	var spoken: bool = not NARRATION_SPEAKERS.has(line.character)
	if spoken:
		await _say(line)
	else:
		_dialogue.close()
	_choices.open(line, not spoken)
	var response: DialogueResponse = await _choices.chosen
	_choices.close()
	_dialogue.close()
	return response


## 대사 다음에 연출 명령이 오면 대사창을 닫는다.
## 대사가 끝났는데 창만 남아 있는 것을 막는다.
func _on_dialogue_mutated(mutation: Dictionary) -> void:
	if not bool(mutation.get("is_inline", false)):
		_dialogue.close()


# ── 연출 명령 ─────────────────────────────────────────────────────────
# 대본에서 `$> stage.명령(인자)` 로 부른다. 명령이 끝날 때까지 대본 진행이 멈춘다.
#
#   card(label, title, sub, 초)         장·에피소드 카드. 인자는 문자열 키, 안 쓰는 칸은 ""
#   room(방)                            필드 씬 교체. 방 이름은 ROOMS
#   player_at(위치) / player_hide()     플레이어 세우기(없으면 만든다) / 숨기기
#   player_sit(켬)                      플레이어 앉기 / 일어서기(앉은 자세 시트가 있을 때만)
#   tint(시간대, 초)                    방 전체 색조. 시간대는 TINTS
#   npc(id, 보임)                       방 안 NPC 표시/숨김
#   npc_look(id, 모습)                  방 안 NPC 겉모습 바꾸기. 모습은 LOOKS
#   enable(조사지점 id, 켬)             조사 지점 켜고 끄기
#   cam_set(위치, 줌)                   카메라 즉시 이동
#   cam_move(위치, 초, 줌=유지)         카메라 이동 연출
#   cam_follow(켬, 줌)                  카메라가 플레이어를 따라감
#   fade_in(초) / fade_out(초)          암전 풀기 / 암전
#   sfx(id)                             효과음
#   amb_start(id, dB) / amb_stop(id)    반복 환경음
#   bgm(id, 초) / bgm_stop(초)          BGM 켜기(페이드 인) / 끄기(페이드 아웃). id 는 AudioManager.play_bgm
#   minigame(튜토리얼, 미니게임="", 제한시간=0)
#                                       진찰 미니게임. 미니게임 id 를 비우면 무작위(MinigameHost.GAMES).
#                                       제한 시간(초)을 주면 그 안에 못 끝낼 때 실패로 닫힌다(어려운 진찰)
#   field(안내 키, 나가는 지점 id)      필드 조작 구간. 조사하면 inspect_<id> 구간 실행
#                                       나가는 지점이 "call_next"면 컴퓨터의 "다음 환자 호출"로 끝난다
#   call_next()                         다음 환자를 부르고 필드 구간을 끝낸다(컴퓨터 메뉴에서)
#                                       메뉴 항목은 [if stage.can_call_next() /] 로 그때만 보인다
#   chatter(켬)                         필드 인물 혼잣말 말풍선. 인물별 대사는 chatter_<노드 이름 소문자>
#   view_open(연출, 초) / view_close(초)  전면 연출 씬. 연출 이름은 VIEWS
#   save(체크포인트)                    진행 저장
#
# 대기는 Dialogue Manager 내장 `$> wait(초)`, 플래그는 `$> StoryState.set_flag(이름, 값)`.

func card(label_key: String, title_key: String, sub_key: String, time: float = 2.0) -> void:
	_card_label.text = tr(label_key)
	_card_label.visible = not _card_label.text.is_empty()
	_card_title.text = tr(title_key)
	_card_title.visible = not _card_title.text.is_empty()
	_card_sub.text = tr(sub_key)
	_card_sub.visible = not _card_sub.text.is_empty()
	_card.modulate.a = 0.0
	_card.show()
	var tween := create_tween()
	tween.tween_property(_card, "modulate:a", 1.0, 0.6)
	await tween.finished
	await _sleep(time)
	var out := create_tween()
	out.tween_property(_card, "modulate:a", 0.0, 0.6)
	await out.finished
	_card.hide()


func room(room_id: String) -> void:
	var path: String = String(ROOMS.get(room_id, ""))
	if not ResourceLoader.exists(path):
		push_error("필드 씬을 찾을 수 없다: %s" % room_id)
		return
	_clear_room()
	var packed: PackedScene = load(path)
	_room = packed.instantiate()
	_world.add_child(_room)
	_world.move_child(_room, 0)
	_room.interaction_requested.connect(_on_interaction_requested)
	_room.focus_changed.connect(_on_focus_changed)
	_room.set_input_enabled(false)
	_camera.limit_left = int(_room.camera_bounds.position.x)
	_camera.limit_top = int(_room.camera_bounds.position.y)
	_camera.limit_right = int(_room.camera_bounds.end.x)
	_camera.limit_bottom = int(_room.camera_bounds.end.y)
	await _sleep(0.0)


func player_at(at: Vector2) -> void:
	if _player == null:
		_spawn_player(at)
		return
	_player.visible = true
	_player.global_position = at


func player_hide() -> void:
	if _player != null:
		_player.visible = false


## 의사를 그 자리에 앉히거나 일으킨다(진료 중 책상 앞 등). 필드 조작이 시작되면 저절로 일어선다.
func player_sit(on: bool) -> void:
	if _player != null:
		_player.set_sitting(on)


func tint(preset: String, time: float) -> void:
	if _room == null:
		return
	if not TINTS.has(preset):
		push_error("알 수 없는 색조: %s" % preset)
		return
	var node: Node = _room.get_node_or_null("Tint")
	if not (node is ColorRect):
		return
	var rect := node as ColorRect
	var color: Color = TINTS[preset]
	if time <= 0.0:
		rect.modulate = Color.WHITE
		rect.color = color
		return
	rect.color = Color(color.r, color.g, color.b, rect.color.a)
	var tween := create_tween()
	tween.tween_property(rect, "color:a", color.a, time)
	await tween.finished


func npc(id: String, shown: bool) -> void:
	if _room == null:
		return
	var holder: Node = _room.get_node_or_null("Npcs")
	if holder == null:
		return
	var target: Node = holder.get_node_or_null(NodePath(id))
	if target == null:
		push_warning("NPC 를 찾을 수 없다: %s" % id)
		return
	if target is CanvasItem:
		(target as CanvasItem).visible = shown


func npc_look(id: String, look: String) -> void:
	if _room == null:
		return
	if not LOOKS.has(look):
		push_error("알 수 없는 모습: %s" % look)
		return
	var target: Node = _room.get_node_or_null(NodePath("Npcs/%s" % id))
	if not (target is PlantFigure):
		push_warning("모습을 바꿀 NPC 를 찾을 수 없다: %s" % id)
		return
	(target as PlantFigure).sprite_sheet = load(String(LOOKS[look]))


func enable(id: String, on: bool) -> void:
	if _room == null:
		return
	var target: Interactable = _room.find_interactable(id)
	if target == null:
		push_warning("조사 지점을 찾을 수 없다: %s" % id)
		return
	target.enabled = on


func cam_set(at: Vector2, zoom: float) -> void:
	_camera_follow = false
	_camera.global_position = at
	_camera.zoom = Vector2(zoom, zoom)


## zoom 이 0 이하면 줌은 그대로 두고 위치만 옮긴다.
func cam_move(to: Vector2, time: float, zoom: float = 0.0) -> void:
	_camera_follow = false
	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "global_position", to, time)
	if zoom > 0.0:
		tween.tween_property(_camera, "zoom", Vector2(zoom, zoom), time)
	await tween.finished


func cam_follow(on: bool, zoom: float = FOLLOW_ZOOM) -> void:
	_camera_follow = on
	if _camera_follow and is_instance_valid(_player):
		_camera.zoom = Vector2(zoom, zoom)


func fade_in(time: float) -> void:
	await _fade_to(0.0, time)


func fade_out(time: float) -> void:
	await _fade_to(1.0, time)


func sfx(id: String) -> void:
	AudioManager.play_sfx(StringName(id))


func amb_start(id: String, db: float = -6.0) -> void:
	AudioManager.start_ambience(StringName(id), db)


func amb_stop(id: String) -> void:
	AudioManager.stop_ambience(StringName(id))


func bgm(id: String, time: float = 1.5) -> void:
	AudioManager.play_bgm(StringName(id), time)


func bgm_stop(time: float = 1.5) -> void:
	AudioManager.stop_bgm(time)


func minigame(tutorial: bool, game_id: String = "", time_limit: float = 0.0) -> void:
	_dialogue.close()
	_prompt.hide()
	_minigame = MINIGAME_SCENE.instantiate()
	_minigame.set("tutorial", tutorial)
	_minigame.set("game_id", game_id)
	_minigame.set("time_limit", time_limit)
	_minigame_layer.add_child(_minigame)
	await _minigame.finished
	_minigame.queue_free()
	_minigame = null


## 플레이어가 조작하는 구간. exit_id 지점을 조사하면 끝난다.
func field(hint_key: String, exit_id: String) -> void:
	if _room == null:
		push_error("필드 명령인데 방이 없다.")
		return
	if _player == null:
		_spawn_player(_room.spawn_point)
	_dialogue.close()
	_player.visible = true
	_player.set_sitting(false)
	_camera_follow = true
	_camera.zoom = Vector2(FOLLOW_ZOOM, FOLLOW_ZOOM)
	if not hint_key.is_empty():
		_hint.text = "%s\n%s" % [tr(hint_key), tr("FIELD_MOVE_HINT")]
		_hint.show()

	_field_exit = exit_id
	_field_exit_requested = false
	while true:
		_enable_field(true)
		var target: Interactable = await _room.interaction_requested
		_enable_field(false)
		await _inspect(target)
		if target.id == exit_id or _field_exit_requested:
			break
	_field_exit = ""
	_field_exit_requested = false

	_hint.hide()
	_prompt.hide()
	_dialogue.close()
	if _player != null:
		_player.controllable = false


## 지금이 다음 환자를 부를 수 있는 필드 구간인지. 대본의 컴퓨터 메뉴가 "다음 환자 호출"을 보일지 정한다.
func can_call_next() -> bool:
	return _field_exit == CALL_NEXT_EXIT


## 다음 환자를 부른다. 컴퓨터 메뉴 대사가 끝나면 필드 구간이 끝나고 대본이 다음 환자로 넘어간다.
func call_next() -> void:
	if can_call_next():
		_field_exit_requested = true


## 켜 두면 필드 구간에서 인물에게 다가갈 때 머리 위 말풍선으로 중얼거린다.
## 대사가 없는(구간이 없는) 인물은 말하지 않는다. 방을 바꾸면 함께 꺼진다.
func chatter(on: bool) -> void:
	if _chatter != null and is_instance_valid(_chatter):
		_chatter.stop()
	_chatter = null
	if not on:
		return
	if _room == null:
		push_error("chatter 명령인데 방이 없다.")
		return
	if _player == null:
		_spawn_player(_room.spawn_point)
	var lines: Dictionary = {}
	for figure: Node2D in _room.figures():
		var cue: String = chatter_cue(figure)
		if dialogue.cues.has(cue):
			lines[figure] = await _cue_line_ids(cue)
	_chatter = FieldChatter.new()
	_chatter.name = "Chatter"
	_room.add_child(_chatter)
	_chatter.setup(_player, lines)
	_chatter.set_listening(_field_active)


static func chatter_cue(figure: Node) -> String:
	return CHATTER_CUE_PREFIX + String(figure.name).to_lower()


func view_open(view_id: String, time: float = 0.8) -> void:
	var path: String = String(VIEWS.get(view_id, ""))
	if not ResourceLoader.exists(path):
		push_error("연출 씬을 찾을 수 없다: %s" % view_id)
		return
	await view_close(0.0)
	_view = (load(path) as PackedScene).instantiate()
	_view_layer.add_child(_view)
	if _view is CanvasItem:
		(_view as CanvasItem).modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(_view, "modulate:a", 1.0, time)
		await tween.finished


func view_close(time: float = 0.4) -> void:
	if _view == null or not is_instance_valid(_view):
		_view = null
		return
	if time > 0.0 and _view is CanvasItem:
		var tween := create_tween()
		tween.tween_property(_view, "modulate:a", 0.0, time)
		await tween.finished
	_view.queue_free()
	_view = null


func save(checkpoint: String) -> void:
	StoryState.checkpoint = checkpoint
	StoryState.save_to_slot(scene_path)


# ── 내부 ──────────────────────────────────────────────────────────────

func _sleep(seconds: float) -> void:
	if seconds <= 0.0:
		return
	await get_tree().create_timer(seconds).timeout


func _fade_to(alpha: float, time: float) -> void:
	if time <= 0.0:
		_fade.color.a = alpha
		return
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, time)
	await tween.finished


func _clear_room() -> void:
	_chatter = null
	if _player != null and is_instance_valid(_player):
		_player.queue_free()
		_player = null
	if _room != null and is_instance_valid(_room):
		_room.queue_free()
	_room = null


func _spawn_player(at: Vector2) -> void:
	if _room == null:
		return
	_player = PLAYER_SCENE.instantiate()
	_room.add_child(_player)
	_player.global_position = at
	_player.controllable = false
	_room.set_player(_player)
	_player.global_position = at


func _enable_field(active: bool) -> void:
	_field_active = active
	if _player != null and is_instance_valid(_player):
		_player.controllable = active
	if _room != null and is_instance_valid(_room):
		_room.set_input_enabled(active)
	if _chatter != null and is_instance_valid(_chatter):
		_chatter.set_listening(active)
	if not active:
		_prompt.hide()
		_set_interact_hint(false)
	elif _room != null and _room.focus() != null:
		_on_focus_changed(_room.focus())


## 조사 지점의 대사(대본의 inspect_<id> 구간)를 실행한다. 구간이 없으면 대사 없이 넘어간다.
func _inspect(target: Interactable) -> void:
	var cue: String = INSPECT_CUE_PREFIX + target.id
	if dialogue.cues.has(cue):
		await _play(cue)


## 대본 구간의 대사 키를 순서대로 모은다(말풍선용이라 선택지·연출은 쓰지 않는다).
func _cue_line_ids(cue: String) -> PackedStringArray:
	var ids: PackedStringArray = []
	var behaviour := DMConstants.MutationBehaviour.DoNotWait
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(dialogue, cue, _states, behaviour)
	while line != null:
		if line.responses.is_empty() and not line.text.is_empty():
			ids.append(line.static_id if not line.static_id.is_empty() else line.text)
		line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id, _states, behaviour)
	return ids


func _on_interaction_requested(_target: Interactable) -> void:
	pass


## 조사할 수 있는 지점 앞에 서면 화면 아래 안내와 함께 의사 머리 위에 "!" 말풍선을 띄운다.
func _on_focus_changed(target: Interactable) -> void:
	if target == null or not _field_active:
		_prompt.hide()
		_set_interact_hint(false)
		return
	_prompt.text = tr("FIELD_INTERACT_HINT").format([target.label()])
	_prompt.show()
	_set_interact_hint(true)


func _set_interact_hint(on: bool) -> void:
	if _player != null and is_instance_valid(_player):
		_player.set_interact_hint(on)


## 에피소드를 마친다. 다음 화가 있으면 그 화부터 이어 하도록 다음 씬을 저장한다.
func _leave() -> void:
	AudioManager.stop_all_ambience()
	if next_scene.is_empty():
		StoryState.checkpoint = "%s_end" % scene_path.get_file().get_basename()
		StoryState.save_to_slot(scene_path)
		AudioManager.play_bgm_title()
		SceneRouter.change_scene(TITLE_SCENE)
		return
	StoryState.checkpoint = ""
	StoryState.episode = episode + 1
	StoryState.save_to_slot(next_scene)
	SceneRouter.change_scene(next_scene)
