extends Node2D
class_name PlantFigure
## 필드의 식물 인물(NPC). 플레이어의 도형 대체용으로도 쓴다.
##
## sprite_sheet 를 지정하면 스프라이트 시트(칸 64x96, 8열 5행 · SpriteSheetFrames)로 그리고,
## 비워 두면 흰 가운(몸통) + 꽃잎 머리 도형으로 그린다.
## (CLAUDE.md 기본 규칙 5 — 에셋이 없으면 단순 도형으로 만든다)

## 스프라이트를 쓸 때 발이 노드 위치에 오도록 올리는 양. FieldPlayer 의 Sprite 와 같다.
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -44.0)
## 스프라이트 인물의 머리 꼭대기(말풍선 위치). 칸 높이 96 의 위쪽 끝.
const SPRITE_HEAD_TOP: float = -92.0

## 인물 스프라이트 시트. 비우면 도형으로 그린다.
@export var sprite_sheet: Texture2D = null

@export var petal_color: Color = Color(0.945, 0.694, 0.780)
@export var center_color: Color = Color(0.976, 0.847, 0.451)
@export var leaf_color: Color = Color(0.353, 0.588, 0.325)
@export var coat_color: Color = Color(0.949, 0.957, 0.945)
@export var figure_scale: float = 1.0
@export var petal_count: int = 8
## 걷지 않아도 살짝 흔들리게 한다(앉아 있는 NPC 등).
@export var idle_sway: bool = true

## 바라보는 방향: down / up / left / right. 말을 걸면 플레이어 쪽으로 돌아본다.
@export_enum("down", "up", "left", "right") var facing: String = "down":
	set(value):
		facing = value
		_update_sprite()
		queue_redraw()

var walking: bool = false:
	set(value):
		walking = value
		_update_sprite()

var _time: float = 0.0
var _bob: float = 0.0
var _sprite: AnimatedSprite2D = null


func _ready() -> void:
	_time = randf() * TAU
	if sprite_sheet != null:
		_build_sprite()


## 말풍선을 띄울 머리 꼭대기 높이(노드 기준, 위가 음수).
func head_top() -> float:
	if _sprite != null:
		return SPRITE_HEAD_TOP
	return -58.0 * figure_scale


func _build_sprite() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	_sprite.sprite_frames = SpriteSheetFrames.build(sprite_sheet)
	_sprite.offset = SPRITE_OFFSET
	# 픽셀 아트 시트라 최근접 필터로 그린다(FieldPlayer 의 pixel_snap 과 같다).
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_update_sprite()
	# 여럿이 같은 박자로 숨 쉬지 않도록 시작 프레임을 흩는다.
	_sprite.frame = randi() % maxi(_sprite.sprite_frames.get_frame_count(_sprite.animation), 1)


func _update_sprite() -> void:
	if _sprite == null:
		return
	var animation_name := StringName("%s_%s" % ["walk" if walking else "idle", facing])
	if not _sprite.sprite_frames.has_animation(animation_name):
		animation_name = &"idle_down"
	if _sprite.animation != animation_name or not _sprite.is_playing():
		_sprite.play(animation_name)


func _process(delta: float) -> void:
	if _sprite != null:
		# 스프라이트를 정수 픽셀에 맞춰 떨림을 없앤다.
		_sprite.position = global_position.round() - global_position
		return
	_time += delta
	var target: float = sin(_time * (9.0 if walking else 1.6)) * (3.0 if walking else 1.0)
	if not walking and not idle_sway:
		target = 0.0
	if absf(target - _bob) > 0.05:
		_bob = lerpf(_bob, target, clampf(delta * 12.0, 0.0, 1.0))
		queue_redraw()


func _draw() -> void:
	var s: float = figure_scale
	var head_center := Vector2(0.0, -34.0 * s + _bob)

	if _sprite != null:
		# 스프라이트 인물은 시트만 보인다(플레이어 스프라이트처럼 그림자를 따로 그리지 않는다).
		return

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
