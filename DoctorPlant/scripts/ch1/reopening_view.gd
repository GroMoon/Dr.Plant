extends Control
## 4화 장면7 영상: 치료제를 만드는 과정에 이어, 병원이 다시 문을 열고 환자들이 찾아오는 모습.
## 저절로 재생되고 끝나면 played 를 낸다(그 뒤로는 검은 화면으로 남아 있다가 대본이 닫는다).
## 진행 입력을 SKIP_HOLD 초 동안 누르고 있으면 건너뛴다. 원문: design/requirements/ch1/07-ep4-script.md
##
## 조합 장면은 도형으로 그리고, 대기실은 방 씬(room_lobby.tscn)의 배경 · 간호사 · 카운터를 그대로 가져다 쓴다.
## 시간의 함수로만 그리므로 speed 를 바꾸면 전체가 같은 비율로 빨라진다.

signal played

## 화면을 만든 기준 크기.
const DESIGN: Vector2 = Vector2(1920.0, 1080.0)

# ── 시간표(초) ────────────────────────────────────────────────────────
const LENGTH: float = 14.0
## 이때 대기실로 바뀐다. 앞뒤 CUT 초 동안 어두워졌다 밝아진다.
const LOBBY_AT: float = 5.0
const CUT: float = 0.35
## 이때부터 끝까지 천천히 어두워진다.
const CLOSE_AT: float = 12.5
## 진행 입력을 이만큼 누르고 있으면 건너뛴다.
const SKIP_HOLD: float = 0.6
## 웅성거림이 잦아드는 시간(AudioManager.AMBIENCE_FADE)보다 길게 둔다. 짧으면 다음 장면이 켠 소리까지 꺼진다.
const SKIP_FADE: float = 0.7
## 누르기 시작하면 바로 원이 뜨면 거슬리므로 조금 뒤에 보인다.
const SKIP_SHOW: float = 0.12

# ── 조합 장면(기준 크기 좌표) ─────────────────────────────────────────
const TABLE_Y: float = 846.0
const FLASK_X: float = 960.0
const FLASK_TOP: float = 420.0
const FLASK_SHOULDER: float = 540.0
const FLASK_NECK: float = 46.0
const FLASK_BASE: float = 190.0
const FLASK_BOTTOM: float = TABLE_Y - 9.0
const FLASK_FULL: float = 628.0
const POUR_START: float = 0.35
const POUR_EACH: float = 0.72
const STIR_AT: float = 2.45
const STIR_END: float = 3.05
## 카메라가 옆으로 옮겨 가며 약병 줄을 비춘다.
const PAN_AT: float = 3.1
const PAN_END: float = 3.65
const PAN_X: float = 1360.0
const BOTTLE_COUNT: int = 9
const BOTTLE_GAP: float = 176.0
const BOTTLE_LEVEL: float = 128.0
## 한 번에 세 병씩 채우고 다음 세 병으로 옮겨 간다.
const FILL_GROUP: int = 3
const FILL_AT: float = 3.30
const FILL_STEP: float = 0.42
const FILL_TIME: float = 0.28
const CORK_TIME: float = 0.16
## 디파인의 색(Claude가 정함 — 정식 약 그림이 오면 맞춘다).
const DEFINE_COLOR: Color = Color(0.60, 0.92, 0.76)
const GLASS: Color = Color(0.86, 0.94, 0.92, 0.82)
const CORK: Color = Color(0.62, 0.45, 0.30)

# ── 대기실 장면(방 좌표) ──────────────────────────────────────────────
const LOBBY_SCENE: String = "res://scenes/field/room_lobby.tscn"
const LOBBY_SIZE: Vector2 = Vector2(1253.0, 705.0)
const LOBBY_PARTS: Array[String] = ["Background", "Npcs", "CounterFront"]
## 방 안 인물(Npcs) 가운데 이 장면에 나오는 간호사. 나머지는 숨긴다.
const LOBBY_NURSES: Array[String] = ["Gria", "Angelica"]
const LOBBY_ZOOM: float = 1.10
const LIGHT_AT: float = 0.35
const LIGHT_TIME: float = 0.55
const NIGHT: Color = Color(0.24, 0.27, 0.38)
const DOOR_AT: float = 0.95
const DOOR_TIME: float = 0.30
## 유리문(배경 그림 픽셀)과 두 짝이 만나는 가운데.
const DOOR_RECT: Rect2 = Rect2(752.0, 724.0, 167.0, 91.0)
const DOOR_SLIDE: float = 66.0
const DOORWAY: Color = Color(0.85, 0.80, 0.71)
## 벽시계 가운데(배경 그림 픽셀).
const CLOCK_AT: Vector2 = Vector2(1114.0, 178.5)
const CLOCK_FROM: float = 9.0
const CLOCK_TO: float = 18.5
const CLOCK_FACE: Color = Color(0.90, 0.87, 0.88)

const SHEET_PATH: String = "res://assets/characters/sprite/npc_%s.png"
## 벤치에 앉은 모습(한 줄, 칸 크기는 걷는 시트와 같다).
const BENCH_PATH: String = "res://assets/characters/sprite/npc_%s_bench.png"
const BENCH_FPS: float = 5.0
## 벤치 앞에 서서 자리에 앉기까지.
const SIT_TIME: float = 0.18
const WALK_SPEED: float = 240.0
const WALK_FPS: float = 16.0
const ENTER_FADE: float = 0.22
## 접수대에서 약을 받는 때(도착한 뒤).
const BOTTLE_AFTER: float = 0.45
const BOTTLE_TIME: float = 0.55
const OUTSIDE: Vector2 = Vector2(627.0, 660.0)
const INSIDE: Vector2 = Vector2(627.0, 520.0)
## 환자들. at = 들어오는 때(대기실 장면이 시작된 뒤), path = 문 안쪽부터 서는 자리까지, face = 서서 보는 쪽,
## bench 가 있으면 도착해서 그 자리에 앉는다. stay 뒤에 back 을 따라 나간다(없으면 끝까지 있는다). 엑스트라 13종이 한 명씩 나온다.
const PATIENTS: Array[Dictionary] = [
	{"sheet": "fern", "at": 1.05, "face": "up", "path": [Vector2(692, 505), Vector2(692, 322), Vector2(652, 312)],
		"stay": 1.15, "back": [Vector2(690, 330), Vector2(925, 332), Vector2(935, 512), Vector2(660, 522)]},
	{"sheet": "cotton", "at": 1.40, "face": "up", "path": [Vector2(563, 505), Vector2(563, 322), Vector2(556, 312)],
		"stay": 1.20, "back": [Vector2(520, 332), Vector2(330, 332), Vector2(320, 512), Vector2(594, 522)]},
	{"sheet": "pine", "at": 1.80, "face": "down", "path": [Vector2(320, 516), Vector2(322, 418), Vector2(386, 416)], "bench": Vector2(386, 401)},
	{"sheet": "dandelion", "at": 2.10, "face": "up", "path": [Vector2(692, 505), Vector2(692, 322), Vector2(746, 312)]},
	{"sheet": "hydrangea", "at": 2.45, "face": "up", "path": [Vector2(563, 505), Vector2(563, 322), Vector2(462, 312)]},
	{"sheet": "sunflower", "at": 2.80, "face": "down", "path": [Vector2(935, 516), Vector2(930, 418), Vector2(866, 416)], "bench": Vector2(866, 401)},
	{"sheet": "maple", "at": 3.30, "face": "up", "path": [Vector2(692, 505), Vector2(692, 322), Vector2(652, 312)]},
	{"sheet": "bamboo", "at": 3.65, "face": "down", "path": [Vector2(800, 512), Vector2(866, 503)], "bench": Vector2(866, 484)},
	{"sheet": "ginkgo", "at": 3.95, "face": "up", "path": [Vector2(563, 505), Vector2(563, 322), Vector2(556, 312)]},
	{"sheet": "leek", "at": 4.30, "face": "down", "path": [Vector2(470, 512), Vector2(448, 503)], "bench": Vector2(448, 484)},
	{"sheet": "grass_muhly", "at": 4.60, "face": "up", "path": [Vector2(935, 516), Vector2(960, 330), Vector2(1072, 276)]},
	{"sheet": "grass_long", "at": 4.95, "face": "down", "path": [Vector2(320, 516), Vector2(322, 418), Vector2(510, 416)], "bench": Vector2(510, 401)},
	{"sheet": "grass_bush", "at": 5.25, "face": "down", "path": [Vector2(752, 514), Vector2(742, 504)], "bench": Vector2(742, 484)},
]
## 소리(시각 → 효과음).
const SOUNDS: Array[Dictionary] = [
	{"at": 0.30, "id": &"bottle"}, {"at": 2.95, "id": &"chime"}, {"at": 3.60, "id": &"bottle"}, {"at": 4.30, "id": &"bottle"},
	{"at": LOBBY_AT + DOOR_AT - 0.1, "id": &"door_open"},
]
const MURMUR_DB: float = -18.0

## 재생 빠르기. 확인 · 테스트에서 빨리 돌려 볼 때 키운다.
@export var speed: float = 1.0

@onready var _lab: Control = $Lab
@onready var _lobby: Node2D = $Lobby
@onready var _tint: ColorRect = $Tint
@onready var _dark: ColorRect = $Dark
@onready var _skip_ring: Control = $SkipRing

var _time: float = 0.0
var _finished: bool = false
var _next_sound: int = 0
var _murmuring: bool = false
var _held: float = 0.0
## 이 화면이 뜨기 전부터 누르고 있던 입력은 한 번 떼어야 건너뛰기로 친다.
var _armed: bool = false
var _skip_from: float = -1.0
var _glow: GradientTexture2D = null
var _background: Texture2D = null
var _door: Node2D = null
var _walkers: Node2D = null
var _bottles: Node2D = null
var _sprites: Array[AnimatedSprite2D] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_glow = _make_glow()
	_build_lobby()
	_lab.draw.connect(_draw_lab)
	_skip_ring.draw.connect(_draw_skip_ring)
	_apply()


func _exit_tree() -> void:
	_set_murmur(false)


func _process(delta: float) -> void:
	if _finished:
		return
	_time += delta * speed
	_update_skip(delta)
	_play_sounds()
	_apply()
	if _time >= LENGTH or (_skip_from >= 0.0 and _time - _skip_from >= SKIP_FADE * speed):
		_finish()


func _finish() -> void:
	_finished = true
	_dark.color.a = 1.0
	_set_murmur(false)
	played.emit()


# ── 진행 ──────────────────────────────────────────────────────────────

func _apply() -> void:
	var in_lobby: bool = _time >= LOBBY_AT
	_lab.visible = not in_lobby
	_lobby.visible = in_lobby
	_tint.visible = in_lobby
	if in_lobby:
		_apply_lobby(_time - LOBBY_AT)
	else:
		_lab.queue_redraw()
	_dark.color = Color(0.0, 0.0, 0.0, _darkness())
	_skip_ring.queue_redraw()


func _darkness() -> float:
	var dark: float = 1.0 - _ratio(0.0, 0.5, _time)
	dark = maxf(dark, 1.0 - absf(_time - LOBBY_AT) / CUT)
	dark = maxf(dark, smoothstep(0.0, 1.0, _ratio(CLOSE_AT, LENGTH - 0.15, _time)))
	if _skip_from >= 0.0:
		dark = maxf(dark, _ratio(_skip_from, _skip_from + SKIP_FADE * speed, _time))
	return clampf(dark, 0.0, 1.0)


## 누르고 있는 시간은 재생 빠르기와 상관없이 실제 시간으로 잰다.
func _update_skip(delta: float) -> void:
	if not Input.is_action_pressed("advance"):
		_armed = true
		_held = 0.0
	elif _armed and _skip_from < 0.0:
		_held += delta
		if _held >= SKIP_HOLD:
			_skip_from = _time


func _play_sounds() -> void:
	while _next_sound < SOUNDS.size() and _time >= float(SOUNDS[_next_sound]["at"]):
		if _skip_from < 0.0:
			AudioManager.play_sfx(SOUNDS[_next_sound]["id"])
		_next_sound += 1
	var open: bool = _time >= LOBBY_AT + DOOR_AT and _time < CLOSE_AT and _skip_from < 0.0
	if open != _murmuring:
		_set_murmur(open)


func _set_murmur(on: bool) -> void:
	if on == _murmuring:
		return
	_murmuring = on
	if on:
		AudioManager.start_ambience(&"murmur", MURMUR_DB)
	else:
		AudioManager.stop_ambience(&"murmur")


# ── 대기실 ────────────────────────────────────────────────────────────

## 방 씬에서 보이는 것만 옮겨 온다. 벽 · 조사 지점은 지금 방의 의사와 부딪히므로 가져오지 않는다.
func _build_lobby() -> void:
	var room: Node = (load(LOBBY_SCENE) as PackedScene).instantiate()
	for part_name: String in LOBBY_PARTS:
		var part: Node = room.get_node(part_name)
		for child: Node in part.get_children():
			if child is PlantFigure:
				(child as PlantFigure).solid = false
				(child as PlantFigure).visible = LOBBY_NURSES.has(String(child.name))
		room.remove_child(part)
		_disown(part)
		_lobby.add_child(part)
	room.free()
	var background := _lobby.get_node("Background") as Sprite2D
	_background = background.texture
	_door = Node2D.new()
	_door.name = "Door"
	_door.scale = background.scale
	_door.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_door.draw.connect(_draw_door)
	background.add_sibling(_door)
	_walkers = Node2D.new()
	_walkers.name = "Walkers"
	_walkers.y_sort_enabled = true
	_lobby.add_child(_walkers)
	for patient: Dictionary in PATIENTS:
		var sprite: AnimatedSprite2D = _add_walker(String(patient["sheet"]))
		if patient.has("bench"):
			_add_bench_pose(sprite.sprite_frames, String(patient["sheet"]))
		_sprites.append(sprite)
	_bottles = Node2D.new()
	_bottles.name = "Bottles"
	_bottles.draw.connect(_draw_handed_bottles)
	_lobby.add_child(_bottles)


## 다른 씬에서 옮겨 온 노드는 원래 씬의 소유 표시를 지워야 경고 없이 붙는다.
func _disown(node: Node) -> void:
	node.owner = null
	for child: Node in node.get_children():
		_disown(child)


## 발이 노드 위치에 오도록 그리는 기준은 FieldPlayer · PlantFigure 와 같다.
func _add_walker(sheet_name: String) -> AnimatedSprite2D:
	var sheet: Texture2D = load(SHEET_PATH % sheet_name)
	var sprite := AnimatedSprite2D.new()
	sprite.name = sheet_name.to_pascal_case()
	sprite.sprite_frames = SpriteSheetFrames.build(
		sheet, SpriteSheetFrames.DEFAULT_ROWS, SpriteSheetFrames.DEFAULT_WALK_ROWS,
		SpriteSheetFrames.DEFAULT_IDLE_ROWS, WALK_FPS
	)
	var cell_scale: float = SpriteSheetFrames.draw_scale_of(sheet)
	sprite.scale = Vector2(cell_scale, cell_scale)
	sprite.offset = Vector2(0.0, SpriteSheetFrames.CELL.y * 0.5 - PlantFigure.SHEET_TOP) / cell_scale
	sprite.texture_filter = SpriteSheetFrames.filter_of(sheet)
	sprite.visible = false
	_walkers.add_child(sprite)
	return sprite


func _add_bench_pose(frames: SpriteFrames, sheet_name: String) -> void:
	var sheet: Texture2D = load(BENCH_PATH % sheet_name)
	var columns: int = SpriteSheetFrames.columns_of(sheet, 1)
	var cell := Vector2(sheet.get_width() / float(columns), sheet.get_height())
	frames.add_animation(&"sit")
	frames.set_animation_speed(&"sit", BENCH_FPS)
	for i: int in columns:
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(Vector2(cell.x * i, 0.0), cell)
		frames.add_frame(&"sit", frame)


func _apply_lobby(at: float) -> void:
	# 화면을 채우고, 접수대 쪽으로 천천히 다가간다.
	var cover: float = maxf(size.x / LOBBY_SIZE.x, size.y / LOBBY_SIZE.y)
	var closer: float = smoothstep(0.0, 1.0, _ratio(0.0, LENGTH - LOBBY_AT, at))
	var zoom: float = cover * lerpf(1.0, LOBBY_ZOOM, closer)
	var focus: Vector2 = LOBBY_SIZE * Vector2(0.5, lerpf(0.5, 0.47, closer))
	_lobby.scale = Vector2(zoom, zoom)
	_lobby.position = size * 0.5 - focus * zoom
	_lobby.modulate = NIGHT.lerp(Color.WHITE, _light(at))
	_tint.color = _daylight(at)
	for i: int in PATIENTS.size():
		var state: Dictionary = patient_state(i, at)
		var sprite: AnimatedSprite2D = _sprites[i]
		sprite.visible = float(state["alpha"]) > 0.0
		sprite.modulate.a = float(state["alpha"])
		sprite.position = state["position"]
		sprite.speed_scale = speed
		var pose := StringName(state["pose"])
		if sprite.animation != pose or not sprite.is_playing():
			sprite.play(pose)
	_door.queue_redraw()
	_bottles.queue_redraw()


## 형광등이 한 번 깜빡이고 켜진다. 번쩍임이 잦으면 눈에 해로우므로 한 번만 한다.
func _light(at: float) -> float:
	var ratio: float = _ratio(LIGHT_AT, LIGHT_AT + LIGHT_TIME, at)
	if ratio < 0.25:
		return 0.55 * smoothstep(0.0, 0.12, ratio)
	if ratio < 0.5:
		return 0.25
	return lerpf(0.25, 1.0, smoothstep(0.5, 1.0, ratio))


## 아침 → 낮 → 저녁. 색은 필드의 시간대 색조(EpisodePlayer.TINTS)와 같다.
func _daylight(at: float) -> Color:
	var morning: Color = EpisodePlayer.TINTS["morning"]
	var afternoon: Color = EpisodePlayer.TINTS["afternoon"]
	var evening: Color = EpisodePlayer.TINTS["evening"]
	var color: Color = morning.lerp(afternoon, _ratio(2.2, 4.2, at)).lerp(evening, _ratio(5.2, 7.2, at))
	color.a *= _light(at)
	return color


## 환자 i 가 그때 어디서 무엇을 하는지. position · pose(애니메이션 이름) · alpha · arrived(선 지 몇 초, 아직이면 -1)
static func patient_state(index: int, at: float) -> Dictionary:
	var patient: Dictionary = PATIENTS[index]
	var walked: float = at - float(patient["at"])
	var way_in: PackedVector2Array = [OUTSIDE, INSIDE]
	way_in.append_array(PackedVector2Array(patient["path"]))
	var in_time: float = _path_length(way_in) / WALK_SPEED
	if walked < in_time:
		var step: Dictionary = _along(way_in, walked * WALK_SPEED)
		step["alpha"] = clampf(walked / ENTER_FADE, 0.0, 1.0)
		step["arrived"] = -1.0
		return step
	var stood: float = walked - in_time
	if patient.has("bench"):
		var down: float = clampf(stood / SIT_TIME, 0.0, 1.0)
		return {
			"position": way_in[-1].lerp(patient["bench"], down), "alpha": 1.0, "arrived": stood,
			"pose": "sit" if down > 0.5 else "idle_%s" % patient["face"],
		}
	if not patient.has("back") or stood < float(patient["stay"]):
		return {"position": way_in[-1], "pose": "idle_%s" % patient["face"], "alpha": 1.0, "arrived": stood}
	var way_out: PackedVector2Array = [way_in[-1]]
	way_out.append_array(PackedVector2Array(patient["back"]))
	way_out.append_array(PackedVector2Array([INSIDE, OUTSIDE]))
	var left: float = stood - float(patient["stay"])
	var out_time: float = _path_length(way_out) / WALK_SPEED
	var going: Dictionary = _along(way_out, left * WALK_SPEED)
	going["alpha"] = clampf((out_time - left) / ENTER_FADE, 0.0, 1.0)
	going["arrived"] = stood
	return going


static func _path_length(path: PackedVector2Array) -> float:
	var total: float = 0.0
	for i: int in path.size() - 1:
		total += path[i].distance_to(path[i + 1])
	return total


static func _along(path: PackedVector2Array, distance: float) -> Dictionary:
	var rest: float = maxf(distance, 0.0)
	for i: int in path.size() - 1:
		var span: float = path[i].distance_to(path[i + 1])
		if rest <= span or i == path.size() - 2:
			var way: Vector2 = path[i + 1] - path[i]
			var side: String = ("right" if way.x > 0.0 else "left") if absf(way.x) > absf(way.y) else ("down" if way.y > 0.0 else "up")
			return {"position": path[i].lerp(path[i + 1], clampf(rest / maxf(span, 0.001), 0.0, 1.0)), "pose": "walk_%s" % side}
		rest -= span
	return {"position": path[0], "pose": "idle_down"}


## 유리문 두 짝이 옆으로 미끄러져 열린다. 문이 열리기 전에는 배경 그림 그대로라 그리지 않는다. (배경 그림 픽셀 좌표)
func _draw_door() -> void:
	_draw_clock()
	var at: float = _time - LOBBY_AT
	var open: float = smoothstep(0.0, 1.0, _ratio(DOOR_AT, DOOR_AT + DOOR_TIME, at)) * DOOR_SLIDE
	if open <= 0.0:
		return
	_door.draw_rect(DOOR_RECT, DOORWAY)
	_door.draw_rect(Rect2(DOOR_RECT.position, Vector2(DOOR_RECT.size.x, 9.0)), Color(0.30, 0.27, 0.27, 0.45))
	var half: float = DOOR_RECT.size.x * 0.5
	var shown := Vector2(half - open, DOOR_RECT.size.y)
	var left := Rect2(DOOR_RECT.position + Vector2(open, 0.0), shown)
	var right := Rect2(DOOR_RECT.position + Vector2(half, 0.0), shown)
	_door.draw_texture_rect_region(_background, Rect2(DOOR_RECT.position, shown), left)
	_door.draw_texture_rect_region(_background, Rect2(DOOR_RECT.position + Vector2(half + open, 0.0), shown), right)


## 벽시계 바늘이 빠르게 돌아 하루가 지나간다.
func _draw_clock() -> void:
	var hour: float = lerpf(CLOCK_FROM, CLOCK_TO, _ratio(1.0, 7.2, _time - LOBBY_AT))
	_door.draw_circle(CLOCK_AT, 11.4, CLOCK_FACE)
	var minute_turn: float = TAU * fmod(hour, 1.0) - PI * 0.5
	var hour_turn: float = TAU * hour / 12.0 - PI * 0.5
	var ink := Color(0.12, 0.12, 0.16)
	_door.draw_line(CLOCK_AT, CLOCK_AT + Vector2.from_angle(hour_turn) * 6.6, ink, 2.6)
	_door.draw_line(CLOCK_AT, CLOCK_AT + Vector2.from_angle(minute_turn) * 10.4, ink, 1.8)
	_door.draw_circle(CLOCK_AT, 1.9, ink)


## 접수대에 온 환자 앞에 작은 약병이 떠올랐다가 건네진다. (방 좌표)
func _draw_handed_bottles() -> void:
	for i: int in PATIENTS.size():
		if String(PATIENTS[i]["face"]) != "up" or PATIENTS[i]["path"][-1].y < 300.0:
			continue
		var state: Dictionary = patient_state(i, _time - LOBBY_AT)
		var ratio: float = _ratio(BOTTLE_AFTER, BOTTLE_AFTER + BOTTLE_TIME, float(state["arrived"]))
		if ratio <= 0.0 or ratio >= 1.0:
			continue
		var at: Vector2 = PATIENTS[i]["path"][-1] + Vector2(0.0, lerpf(-96.0, -112.0, sin(ratio * PI * 0.5)))
		var alpha: float = clampf(minf(ratio, 1.0 - ratio) / 0.2, 0.0, 1.0)
		_bottles.draw_circle(at, 13.0, Color(1.0, 1.0, 0.94, 0.30 * alpha))
		_draw_bottle(_bottles, at + Vector2(0.0, 11.0), 0.125, 1.0, 1.0, alpha)


# ── 조합 장면 ─────────────────────────────────────────────────────────

func _draw_lab() -> void:
	var fit: float = maxf(size.x / DESIGN.x, size.y / DESIGN.y)
	_draw_lab_back()
	var pan: float = smoothstep(0.0, 1.0, _ratio(PAN_AT, PAN_END, _time)) * PAN_X
	var origin: Vector2 = (size - DESIGN * fit) * 0.5
	_lab.draw_set_transform(origin + Vector2(-pan * fit, 0.0), 0.0, Vector2(fit, fit))
	_lab.draw_rect(Rect2(-400.0, TABLE_Y, 4200.0, 700.0), Color(0.155, 0.205, 0.205))
	_lab.draw_rect(Rect2(-400.0, TABLE_Y, 4200.0, 10.0), Color(0.33, 0.43, 0.41))
	_lab.draw_rect(Rect2(-400.0, TABLE_Y + 96.0, 4200.0, 600.0), Color(0.105, 0.140, 0.145))
	_draw_flask()
	_draw_vials()
	_draw_bottle_row()
	_lab.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 어두운 벽과 플라스크 뒤의 옅은 빛.
func _draw_lab_back() -> void:
	var top := Color(0.075, 0.115, 0.120)
	var bottom := Color(0.035, 0.050, 0.060)
	_lab.draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]),
		PackedColorArray([top, top, bottom, bottom])
	)
	var warm: Color = DEFINE_COLOR.lerp(Color(0.85, 0.80, 0.62), 1.0 - _mixed())
	var reach := Vector2(size.y, size.y) * 0.78
	_lab.draw_texture_rect(_glow, Rect2(Vector2(size.x * 0.5, size.y * 0.55) - reach, reach * 2.0), false, Color(warm.r, warm.g, warm.b, 0.26))


func _mixed() -> float:
	return smoothstep(0.0, 1.0, _ratio(STIR_AT, STIR_END, _time))


## 재료 i 를 부은 정도(0~1).
func _poured(index: int) -> float:
	var start: float = POUR_START + POUR_EACH * index
	return _ratio(start + 0.12, start + POUR_EACH, _time)


func _flask_half(y: float) -> float:
	return lerpf(FLASK_NECK, FLASK_BASE, clampf((y - FLASK_SHOULDER) / (TABLE_Y - FLASK_SHOULDER), 0.0, 1.0))


## 플라스크에 찬 약의 높이(y).
func _flask_level() -> float:
	var poured: float = 0.0
	for i: int in Medicine.DEFINE_RECIPE.size():
		poured += _poured(i)
	return lerpf(FLASK_BOTTOM, FLASK_FULL, poured / Medicine.DEFINE_RECIPE.size())


func _draw_flask() -> void:
	var poured: float = 0.0
	var color := Color(0.0, 0.0, 0.0)
	for i: int in Medicine.DEFINE_RECIPE.size():
		var part: float = _poured(i)
		poured += part
		color += Medicine.color_of(Medicine.DEFINE_RECIPE[i]) * part
	var bottom: float = FLASK_BOTTOM
	if poured > 0.01:
		color /= poured
		color = color.lerp(DEFINE_COLOR, _mixed())
		var level: float = _flask_level()
		# 바닥에 막 깔릴 때는 물결이 바닥 아래로 내려가지 않게 작게 한다.
		var wave: float = minf(7.0 * (1.0 - _mixed()) + 1.5, (bottom - level) * 0.6)
		var liquid: PackedVector2Array = []
		for i: int in 25:
			var ratio: float = float(i) / 24.0
			var y: float = level + sin(ratio * 9.0 + _time * 11.0) * wave
			var half: float = _flask_half(y) - 9.0
			liquid.append(Vector2(FLASK_X - half + ratio * half * 2.0, y))
		liquid.append(Vector2(FLASK_X + _flask_half(bottom) - 14.0, bottom))
		liquid.append(Vector2(FLASK_X - _flask_half(bottom) + 14.0, bottom))
		_lab.draw_colored_polygon(liquid, Color(color.r, color.g, color.b, 0.94))
		_draw_swirl(level, bottom)
		_draw_bubbles(level, bottom, color)
	var body: PackedVector2Array = [
		Vector2(FLASK_X - FLASK_NECK - 12.0, FLASK_TOP), Vector2(FLASK_X - FLASK_NECK, FLASK_TOP + 14.0),
		Vector2(FLASK_X - FLASK_NECK, FLASK_SHOULDER), Vector2(FLASK_X - FLASK_BASE, TABLE_Y - 16.0),
		Vector2(FLASK_X - FLASK_BASE + 12.0, TABLE_Y - 3.0), Vector2(FLASK_X + FLASK_BASE - 12.0, TABLE_Y - 3.0),
		Vector2(FLASK_X + FLASK_BASE, TABLE_Y - 16.0), Vector2(FLASK_X + FLASK_NECK, FLASK_SHOULDER),
		Vector2(FLASK_X + FLASK_NECK, FLASK_TOP + 14.0), Vector2(FLASK_X + FLASK_NECK + 12.0, FLASK_TOP),
	]
	_lab.draw_polyline(body, GLASS, 6.0, true)
	_lab.draw_line(Vector2(FLASK_X - 74.0, 628.0), Vector2(FLASK_X - 138.0, 768.0), Color(1.0, 1.0, 1.0, 0.24), 9.0, true)
	for i: int in 3:
		var y: float = 676.0 + 46.0 * i
		_lab.draw_line(Vector2(FLASK_X + _flask_half(y) - 46.0, y), Vector2(FLASK_X + _flask_half(y) - 14.0, y), Color(1.0, 1.0, 1.0, 0.30), 3.0)
	var shine: float = _ratio(STIR_END - 0.15, STIR_END + 0.25, _time)
	if shine > 0.0 and shine < 1.0:
		_draw_sparkle(_lab, Vector2(FLASK_X + 96.0, 604.0), 58.0 * sin(shine * PI), 1.0)
		_draw_sparkle(_lab, Vector2(FLASK_X - 120.0, 668.0), 36.0 * sin(shine * PI), 0.8)


## 덜 섞인 색이 소용돌이치다가 한 색으로 모인다.
func _draw_swirl(level: float, bottom: float) -> void:
	# 얕게 깔렸을 때는 소용돌이가 약 밖으로 나가므로 그리지 않는다.
	var left: float = (1.0 - _mixed()) * clampf((bottom - level - 60.0) / 40.0, 0.0, 1.0)
	if left <= 0.0:
		return
	for i: int in 9:
		var kind: int = i % 3
		var part: float = _poured(kind)
		if part <= 0.0:
			continue
		var tone: Color = Medicine.color_of(Medicine.DEFINE_RECIPE[kind])
		var y: float = lerpf(level + 26.0, bottom - 24.0, fmod(0.17 + 0.31 * i, 1.0))
		var wide: float = lerpf(20.0, 54.0, part)
		var reach: float = maxf(_flask_half(y) - 16.0 - wide, 0.0)
		var x: float = FLASK_X + sin(_time * (3.2 + 0.4 * i) + i * 2.1) * reach
		_lab.draw_colored_polygon(_oval(Vector2(x, y), Vector2(wide, 13.0)), Color(tone.r, tone.g, tone.b, 0.55 * left * part))


func _draw_bubbles(level: float, bottom: float, color: Color) -> void:
	if bottom - level < 24.0:
		return
	for i: int in 12:
		var rise: float = fmod(_time * (0.7 + 0.09 * (i % 5)) + 0.37 * i, 1.0)
		var y: float = lerpf(bottom - 6.0, level + 8.0, rise)
		var x: float = FLASK_X + (fmod(0.618 * i, 1.0) * 2.0 - 1.0) * (_flask_half(y) - 26.0) + sin(_time * 5.0 + i) * 4.0
		_lab.draw_circle(Vector2(x, y), 3.0 + 4.0 * fmod(0.41 * i, 1.0), color.lightened(0.45) * Color(1.0, 1.0, 1.0, 0.55))


## 재료 세 병이 차례로 기울어 플라스크로 흘러든다.
func _draw_vials() -> void:
	for i: int in Medicine.DEFINE_RECIPE.size():
		var tone: Color = Medicine.color_of(Medicine.DEFINE_RECIPE[i])
		var side: float = -1.0 if i == 0 else 1.0
		var rest_x: float = [640.0, 1270.0, 1410.0][i]
		var start: float = POUR_START + POUR_EACH * i
		var lift: float = smoothstep(0.0, 1.0, _ratio(start - 0.30, start + 0.10, _time)) - smoothstep(0.0, 1.0, _ratio(start + POUR_EACH - 0.02, start + POUR_EACH + 0.30, _time))
		var at: Vector2 = Vector2(rest_x, TABLE_Y - 8.0).lerp(Vector2(FLASK_X + side * 152.0, 372.0), lift)
		var turn: float = -side * deg_to_rad(112.0) * lift
		var left_over: float = 1.0 - _poured(i)
		# 병 입에서 플라스크 목으로 떨어지는 줄기
		if _poured(i) > 0.0 and _poured(i) < 1.0:
			var mouth: Vector2 = at + Vector2(0.0, -150.0).rotated(turn)
			# 줄기 끝은 떨어져 내려와 약 위에 닿고, 다 부으면 가늘어지며 끊긴다.
			var tip: float = lerpf(mouth.y, _flask_level() + 6.0, minf(_poured(i) / 0.12, 1.0))
			var thick: float = minf((1.0 - _poured(i)) / 0.12, 1.0)
			var stream: PackedVector2Array = []
			for k: int in 13:
				var ratio: float = float(k) / 12.0
				stream.append(Vector2(lerpf(mouth.x, FLASK_X, sqrt(ratio)), lerpf(mouth.y, tip, ratio * ratio * 0.75 + ratio * 0.25)))
			_lab.draw_polyline(stream, tone, 13.0 * thick, true)
			_lab.draw_polyline(stream, tone.lightened(0.35), 4.0 * thick, true)
		_draw_vial(at, turn, tone, left_over)


func _draw_vial(at: Vector2, turn: float, tone: Color, left_over: float) -> void:
	var points := func(list: Array[Vector2]) -> PackedVector2Array:
		var moved: PackedVector2Array = []
		for point: Vector2 in list:
			moved.append(at + point.rotated(turn))
		return moved
	var top: float = lerpf(-14.0, -92.0, left_over)
	if left_over > 0.02:
		_lab.draw_colored_polygon(points.call([Vector2(-36, -6), Vector2(-36, top), Vector2(36, top), Vector2(36, -6)] as Array[Vector2]), tone)
	var glass: PackedVector2Array = points.call([
		Vector2(-20, -150), Vector2(-20, -118), Vector2(-42, -100), Vector2(-42, -4), Vector2(-36, 0), Vector2(36, 0), Vector2(42, -4),
		Vector2(42, -100), Vector2(20, -118), Vector2(20, -150),
	] as Array[Vector2])
	_lab.draw_polyline(glass, GLASS, 5.0, true)
	_lab.draw_colored_polygon(points.call([Vector2(-28, -64), Vector2(28, -64), Vector2(28, -28), Vector2(-28, -28)] as Array[Vector2]), Color(0.94, 0.92, 0.84, 0.92))
	_lab.draw_line(at + Vector2(-16, -46).rotated(turn), at + Vector2(16, -46).rotated(turn), tone.darkened(0.25), 8.0)


## 완성된 약이 병에 세 개씩 담기고 마개가 닫힌다.
func _draw_bottle_row() -> void:
	var first: float = PAN_X + DESIGN.x * 0.5 - BOTTLE_GAP * (BOTTLE_COUNT - 1) * 0.5
	var last: float = first + BOTTLE_GAP * (BOTTLE_COUNT - 1)
	var groups: int = ceili(float(BOTTLE_COUNT) / FILL_GROUP)
	var step: float = maxf(_time - FILL_AT, 0.0) / FILL_STEP
	var group: int = mini(int(step), groups - 1)
	var moved: float = smoothstep(FILL_TIME / FILL_STEP, 1.0, step - group) if group < groups - 1 else 0.0
	var head: float = first + (group + moved) * FILL_GROUP * BOTTLE_GAP
	var pouring: bool = _time >= FILL_AT and (step - group) * FILL_STEP < FILL_TIME
	# 노즐이 매달린 받침대
	var frame_color := Color(0.30, 0.38, 0.38)
	_lab.draw_rect(Rect2(first - 104.0, 430.0, last - first + 208.0, 14.0), frame_color)
	for x: float in [first - 104.0, last + 92.0]:
		_lab.draw_rect(Rect2(x, 430.0, 12.0, TABLE_Y - 430.0), frame_color)
	_lab.draw_rect(Rect2(head - 34.0, 418.0, BOTTLE_GAP * (FILL_GROUP - 1) + 68.0, 40.0), Color(0.52, 0.62, 0.60))
	for i: int in FILL_GROUP:
		var x: float = head + BOTTLE_GAP * i
		if pouring:
			var filled: float = _ratio(FILL_AT + FILL_STEP * group, FILL_AT + FILL_STEP * group + FILL_TIME, _time)
			_lab.draw_line(Vector2(x, 494.0), Vector2(x, TABLE_Y - 8.0 - BOTTLE_LEVEL * filled), DEFINE_COLOR, 11.0)
		_lab.draw_rect(Rect2(x - 12.0, 458.0, 24.0, 38.0), Color(0.70, 0.79, 0.77))
	for i: int in BOTTLE_COUNT:
		var start: float = FILL_AT + FILL_STEP * floori(float(i) / FILL_GROUP)
		var cork_at: float = start + FILL_TIME + 0.05 * (i % FILL_GROUP)
		var corked: float = _ratio(cork_at, cork_at + CORK_TIME, _time)
		var foot := Vector2(first + BOTTLE_GAP * i, TABLE_Y - 4.0)
		_draw_bottle(_lab, foot, 1.0, _ratio(start, start + FILL_TIME, _time), corked, 1.0)
		if corked > 0.0 and corked < 1.0:
			_draw_sparkle(_lab, foot + Vector2(34.0, -176.0), 30.0 * sin(corked * PI), 0.9)


## 치료제 병 하나. foot 은 바닥 가운데. 라벨에는 새싹을 그린다.
func _draw_bottle(canvas: CanvasItem, foot: Vector2, zoom: float, filled: float, corked: float, alpha: float) -> void:
	var fade := Color(1.0, 1.0, 1.0, alpha)
	var box := func(x: float, y: float, w: float, h: float) -> Rect2:
		return Rect2(foot + Vector2(x, y) * zoom, Vector2(w, h) * zoom)
	if filled > 0.0:
		var high: float = BOTTLE_LEVEL * filled
		canvas.draw_rect(box.call(-46.0, -6.0 - high, 92.0, high), DEFINE_COLOR * fade)
		canvas.draw_rect(box.call(-46.0, -6.0 - high, 92.0, 6.0), DEFINE_COLOR.lightened(0.4) * fade)
	var glass: PackedVector2Array = []
	for point: Vector2 in [
		Vector2(-22, -196), Vector2(-22, -166), Vector2(-51, -140), Vector2(-51, -8), Vector2(-43, 0), Vector2(43, 0), Vector2(51, -8),
		Vector2(51, -140), Vector2(22, -166), Vector2(22, -196),
	]:
		glass.append(foot + point * zoom)
	canvas.draw_polyline(glass, GLASS * fade, 6.0 * zoom, true)
	canvas.draw_rect(box.call(-38.0, -100.0, 76.0, 62.0), Color(0.96, 0.95, 0.88) * fade)
	var stem: Vector2 = foot + Vector2(0.0, -48.0) * zoom
	var green := Color(0.30, 0.55, 0.34) * fade
	canvas.draw_line(stem, stem + Vector2(0.0, -26.0) * zoom, green, 5.0 * zoom)
	canvas.draw_colored_polygon(_oval(stem + Vector2(-13.0, -30.0) * zoom, Vector2(14.0, 7.0) * zoom, 0.5), green)
	canvas.draw_colored_polygon(_oval(stem + Vector2(13.0, -34.0) * zoom, Vector2(14.0, 7.0) * zoom, -0.5), green)
	if corked > 0.0:
		var drop: float = lerpf(-60.0, 0.0, minf(corked * 1.4, 1.0))
		canvas.draw_rect(box.call(-18.0, -216.0 + drop, 36.0, 34.0), CORK * Color(1.0, 1.0, 1.0, alpha * minf(corked * 3.0, 1.0)))


# ── 도우미 ────────────────────────────────────────────────────────────

static func _ratio(from: float, to: float, at: float) -> float:
	return clampf((at - from) / (to - from), 0.0, 1.0)


## 가운데가 밝고 가장자리로 갈수록 투명해지는 빛무리.
static func _make_glow() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.38), Color(1.0, 1.0, 1.0, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


static func _oval(center: Vector2, radius: Vector2, turn: float = 0.0) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for i: int in 16:
		var angle: float = TAU * float(i) / 16.0
		points.append(center + (Vector2(cos(angle), sin(angle)) * radius).rotated(turn))
	return points


static func _draw_sparkle(canvas: CanvasItem, at: Vector2, radius: float, alpha: float) -> void:
	if radius < 1.0:
		return
	var points: PackedVector2Array = []
	for i: int in 8:
		points.append(at + Vector2.from_angle(TAU * float(i) / 8.0) * (radius if i % 2 == 0 else radius * 0.18))
	canvas.draw_colored_polygon(points, Color(1.0, 1.0, 0.92, alpha))


## 누르고 있는 동안 채워지는 작은 원과 ▶▶ 기호.
func _draw_skip_ring() -> void:
	if _held < SKIP_SHOW and _skip_from < 0.0:
		return
	var center: Vector2 = _skip_ring.size * 0.5
	var ratio: float = 1.0 if _skip_from >= 0.0 else clampf(_held / SKIP_HOLD, 0.0, 1.0)
	_skip_ring.draw_arc(center, 24.0, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.22), 4.0, true)
	_skip_ring.draw_arc(center, 24.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 40, Color(1.0, 1.0, 1.0, 0.85), 4.0, true)
	for i: int in 2:
		var x: float = center.x - 9.0 + 9.0 * i
		_skip_ring.draw_colored_polygon(
			PackedVector2Array([Vector2(x, center.y - 7.0), Vector2(x + 9.0, center.y), Vector2(x, center.y + 7.0)]), Color(1.0, 1.0, 1.0, 0.85)
		)
