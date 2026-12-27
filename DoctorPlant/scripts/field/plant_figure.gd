extends Node2D
class_name PlantFigure
## 필드의 식물 인물. 스프라이트 시트가 있으면 시트를 그리고, 없으면 도형으로 그린다.
## 도형: 흰 가운(몸통) + 꽃잎 머리. (CLAUDE.md 기본 규칙 5 — 에셋이 없으면 단순 도형으로 만든다)
## 시트는 FieldPlayer 와 같은 배치(SpriteSheetFrames 참고)다. 이름 끝이 _tmp 인 시트는 임시다.

## 방향별로 서 있을 때 쓰는 행. 아래쪽은 숨 쉬는 전용 행이라 칸을 돌려 가며 그린다 (FieldPlayer.idle_rows 와 같다).
const SHEET_IDLE_ROWS: Dictionary = {"down": 0, "up": 2, "left": 3, "right": 4}
const SHEET_IDLE_FPS: float = 5.0
## 발이 노드 위치에 오도록 칸을 이만큼 올려 그린다 (FieldPlayer 의 Sprite offset 과 같은 기준).
const SHEET_TOP: float = 92.0

## 스프라이트 시트. 비우면 도형으로 그린다.
@export var sprite_sheet: Texture2D = null:
	set(value):
		sprite_sheet = value
		texture_filter = SpriteSheetFrames.filter_of(value) if value != null else CanvasItem.TEXTURE_FILTER_PARENT_NODE
		_update_columns()
## 앉은 자세 시트(한 줄, 칸 크기는 sprite_sheet 와 같게). seated 를 켜면 이 그림을 그린다.
@export var sit_sheet: Texture2D = null:
	set(value):
		sit_sheet = value
		_update_columns()
## 의자에 앉아 있는지. 앉은 자세 시트가 없으면 선 채로 그린다.
@export var seated: bool = false:
	set(value):
		seated = value
		_update_columns()
@export var petal_color: Color = Color(0.945, 0.694, 0.780)
@export var center_color: Color = Color(0.976, 0.847, 0.451)
@export var leaf_color: Color = Color(0.353, 0.588, 0.325)
@export var coat_color: Color = Color(0.949, 0.957, 0.945)
@export var figure_scale: float = 1.0
@export var petal_count: int = 8
## 걷지 않아도 살짝 흔들리게 한다(앉아 있는 NPC 등).
@export var idle_sway: bool = true
## 플레이어가 인물을 뚫고 지나가지 않도록 발밑에 작은 충돌체를 둔다. 숨기면(visible = false) 함께 꺼진다.
## 플레이어의 도형 대체(FieldPlayer 의 Placeholder)는 끈다.
@export var solid: bool = true

## 발밑 충돌체 반지름 · 위치. 플레이어 충돌체(반지름 16, 발에서 4px 위)보다 조금 작게 잡았다.
const BODY_RADIUS: float = 12.0
const BODY_OFFSET: Vector2 = Vector2(0.0, -4.0)

## 바라보는 방향. 씬에서 정해 둘 수 있다(정수기 앞에서 위를 보며 물을 마시는 행인 등).
@export_enum("down", "up", "left", "right") var facing: String = "down":
	set(value):
		facing = value
		queue_redraw()

var walking: bool = false

var _time: float = 0.0
var _bob: float = 0.0
var _sheet_frame: int = 0
var _sheet_columns: int = 1
var _body_shape: CollisionShape2D = null


func _ready() -> void:
	_time = randf() * TAU
	if solid:
		_build_body()


## 앉은 그림을 그리는 중인지.
func is_seated() -> bool:
	return seated and sit_sheet != null


func _update_columns() -> void:
	_sheet_frame = 0
	if is_seated():
		_sheet_columns = SpriteSheetFrames.columns_of(sit_sheet, 1)
	elif sprite_sheet != null:
		_sheet_columns = SpriteSheetFrames.columns_of(sprite_sheet)
	else:
		_sheet_columns = 1
	queue_redraw()


func _build_body() -> void:
	var body := StaticBody2D.new()
	body.name = "Body"
	_body_shape = CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = BODY_RADIUS
	_body_shape.shape = circle
	_body_shape.position = BODY_OFFSET
	body.add_child(_body_shape)
	add_child(body)
	visibility_changed.connect(_update_body)
	_update_body()


## 숨긴 인물(진료실 환자 등)은 부딪히지 않는다.
func _update_body() -> void:
	if _body_shape != null:
		_body_shape.set_deferred("disabled", not is_visible_in_tree())


## 발밑 충돌체가 켜져 있는지(테스트 · 디버그용).
func is_blocking() -> bool:
	return _body_shape != null and not _body_shape.disabled


## 머리 꼭대기까지의 높이(말풍선 위치에 쓴다).
func head_height() -> float:
	if sprite_sheet != null:
		return SHEET_TOP
	return 58.0 * figure_scale


func _process(delta: float) -> void:
	_time += delta
	if sprite_sheet != null:
		var breathing: bool = is_seated() or facing == "down"
		var frame: int = int(_time * SHEET_IDLE_FPS) % _sheet_columns if breathing else 0
		if frame != _sheet_frame:
			_sheet_frame = frame
			queue_redraw()
		return
	var target: float = sin(_time * (9.0 if walking else 1.6)) * (3.0 if walking else 1.0)
	if not walking and not idle_sway:
		target = 0.0
	if absf(target - _bob) > 0.05:
		_bob = lerpf(_bob, target, clampf(delta * 12.0, 0.0, 1.0))
		queue_redraw()


func _draw() -> void:
	if sprite_sheet != null:
		_draw_sheet()
		return
	var s: float = figure_scale
	var head_center := Vector2(0.0, -34.0 * s + _bob)

	# 그림자
	draw_set_transform(Vector2(0.0, 6.0 * s), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 16.0 * s, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 다리
	draw_rect(Rect2(Vector2(-9.0, -6.0) * s, Vector2(6.0, 12.0) * s), Color(0.145, 0.153, 0.161))
	draw_rect(Rect2(Vector2(3.0, -6.0) * s, Vector2(6.0, 12.0) * s), Color(0.145, 0.153, 0.161))

	# 가운
	var coat := Rect2(Vector2(-13.0, -30.0) * s + Vector2(0.0, _bob), Vector2(26.0, 26.0) * s)
	draw_rect(coat, coat_color)
	draw_rect(coat, Color(0.0, 0.0, 0.0, 0.18), false, 1.5)

	# 줄기
	draw_line(Vector2(0.0, -28.0 * s + _bob), head_center, leaf_color, 3.0 * s)

	# 꽃잎
	for i: int in petal_count:
		var angle: float = TAU * float(i) / float(maxi(petal_count, 1))
		var offset := Vector2(cos(angle), sin(angle)) * 11.0 * s
		draw_circle(head_center + offset, 7.0 * s, petal_color)
	draw_circle(head_center, 8.0 * s, center_color)

	# 바라보는 방향 표시(에셋이 들어오면 스프라이트로 교체된다)
	var look := Vector2.ZERO
	match facing:
		"up":
			look = Vector2(0.0, -1.0)
		"left":
			look = Vector2(-1.0, 0.0)
		"right":
			look = Vector2(1.0, 0.0)
		_:
			look = Vector2(0.0, 1.0)
	draw_circle(head_center + look * 5.0 * s, 2.6 * s, Color(0.2, 0.18, 0.16, 0.85))


func _draw_sheet() -> void:
	var sheet: Texture2D = sit_sheet if is_seated() else sprite_sheet
	var row: int = 0 if is_seated() else int(SHEET_IDLE_ROWS.get(facing, 0))
	var column: int = _sheet_frame if is_seated() or facing == "down" else 0
	var frame_size: Vector2 = SpriteSheetFrames.frame_size_of(sheet, 1 if is_seated() else SpriteSheetFrames.DEFAULT_ROWS)
	draw_texture_rect_region(
		sheet,
		Rect2(Vector2(-SpriteSheetFrames.CELL.x * 0.5, -SHEET_TOP), SpriteSheetFrames.CELL),
		Rect2(Vector2(column, row) * frame_size, frame_size)
	)
