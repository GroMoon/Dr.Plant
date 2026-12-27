extends CharacterBody2D
class_name FieldPlayer
## 탑다운 필드에서 조작하는 플레이어.
## 요구사항: WASD · 방향키 · 조이스틱 이동(design/requirements/00-overview.md).
##
## 스프라이트 시트가 지정되지 않으면 단순 도형(placeholder)으로 그린다.
## 정식 캐릭터 에셋이 없는 동안에는 이쪽이 기본이고,
## 시트를 넣어 확인하는 것은 test 씬에서만 한다.

## 걷기 그림에서 디딘 발이 한 칸에 7.5px 물러난다. 이보다 훨씬 빠르면 발이 바닥에서 미끄러져 보여서 220에서 낮췄다.
const SPEED: float = 175.0
const ACCELERATION: float = 2200.0
const FRICTION: float = 2600.0
## 지금 움직이는 쪽과 반대로 방향을 틀 때는 멈추는 힘까지 더해 곧바로 돌아선다(미끄러지듯 도는 느낌을 없앤다).
const TURN_ACCELERATION: float = ACCELERATION + FRICTION

## 스프라이트 시트(없으면 도형으로 대체).
@export var sprite_sheet: Texture2D = null
@export var sheet_rows: int = 5
## 걸을 때 쓸 행 번호. 아래·위·왼쪽·오른쪽 순서.
@export var direction_rows: PackedInt32Array = PackedInt32Array([1, 2, 3, 4])
## 제자리에 설 때 쓸 행 번호. 같은 순서.
## 걷기 행과 번호가 같으면 그 행의 첫 프레임(서 있는 자세)만 쓰고,
## 다르면 그 행 전체를 전용 idle 애니메이션으로 재생한다.
@export var idle_rows: PackedInt32Array = PackedInt32Array([0, 2, 3, 4])
@export var animation_fps: float = 15.0
## 전용 idle 행은 보통 더 느리게 재생한다.
@export var idle_fps: float = 5.0
@export var sprite_scale: float = 1.0
## 서 있는 자세 시트(세 줄 — 위 · 왼쪽 · 오른쪽, 칸 크기는 sprite_sheet 와 같게).
## 비우면 걷기 행의 첫 칸을 쓴다. 앞을 보고 선 자세는 sprite_sheet 의 0행이다.
@export var stand_sheet: Texture2D = null
## 앉은 자세 시트(한 줄, 칸 크기는 sprite_sheet 와 같게). 비우면 앉기 명령은 아무것도 하지 않는다.
@export var sit_sheet: Texture2D = null
## 앉아 있는 동안 그림만 이만큼 옮긴다(의자 앉는 면 높이에 맞춘다). 몸(충돌체)은 그대로 둔다.
@export var sit_offset: Vector2 = Vector2(0.0, 18.0)

## 연출로 걷는 중에 목적지에 닿았다(walk_to).
signal arrived

var controllable: bool = false:
	set(value):
		controllable = value
		if not value:
			velocity = Vector2.ZERO
			_update_animation(Vector2.ZERO)

## 천천히 걸을 때(스틱을 살짝 기울임 · 벽에 막힘) 다리도 천천히 움직인다. 이보다 느려지지는 않는다.
const MIN_WALK_ANIMATION: float = 0.4

var _facing: String = "down"
## 연출로 걸어갈 곳. 없으면 Vector2.INF.
var _walk_target: Vector2 = Vector2.INF
## 앉아 있는 동안은 sit 애니메이션을 재생한다. 움직이면 저절로 일어선다.
var _sitting: bool = false
var _anim: AnimatedSprite2D
var _placeholder: Node2D


func _ready() -> void:
	_anim = $Sprite
	_placeholder = $Placeholder
	# 카메라(EpisodePlayer._process)가 이번 프레임에 옮겨진 위치를 따라가도록 먼저 움직인다.
	process_priority = -1
	if sprite_sheet != null:
		_anim.sprite_frames = _build_sprite_frames()
		var cell_scale: float = SpriteSheetFrames.draw_scale_of(sprite_sheet, sheet_rows)
		_anim.scale = Vector2.ONE * sprite_scale * cell_scale
		# 씬에 적은 offset 은 64x96 칸 기준이라, 칸 해상도가 높으면 그만큼 키워야 발 위치가 같다.
		_anim.offset /= cell_scale
		_anim.texture_filter = SpriteSheetFrames.filter_of(sprite_sheet, sheet_rows)
		_anim.visible = true
		_placeholder.visible = false
	else:
		_anim.visible = false
		_placeholder.visible = true
	_update_animation(Vector2.ZERO)


## 이동은 물리 틱(60Hz)이 아니라 화면 프레임마다 한다.
## 물리 틱에서 움직이면 주사율이 60보다 높거나 프레임 간격이 고르지 않을 때 몇 프레임씩 멈췄다 뛰어서 끊겨 보인다.
## 벽은 움직이지 않는 StaticBody2D 라 프레임마다 move_and_slide 해도 충돌은 그대로 맞다.
## (예전에는 스프라이트를 정수 월드 픽셀로 반올림해서, 확대 1.6배 화면에서 걸음이 6.4 · 6.4 · 4.8px 로 들쭉날쭉했다)
func _process(delta: float) -> void:
	if _walk_target != Vector2.INF:
		_step_to_target(delta)
		return
	var direction: Vector2 = _read_direction() if controllable else Vector2.ZERO
	if direction == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	else:
		var rate: float = ACCELERATION if velocity.dot(direction) >= 0.0 else TURN_ACCELERATION
		velocity = velocity.move_toward(direction * SPEED, rate * delta)
	move_and_slide()
	_update_animation(direction)


func facing() -> String:
	return _facing


## 연출: 그 자리까지 곧장 걸어간다(벽 · 사람은 살피지 않으므로 대본이 빈 길을 고른다). 도착하면 끝난다.
func walk_to(target: Vector2) -> void:
	if global_position.distance_to(target) < 1.0:
		return
	_walk_target = target
	await arrived


func _step_to_target(delta: float) -> void:
	var left: Vector2 = _walk_target - global_position
	velocity = left.normalized() * SPEED
	if left.length() <= SPEED * delta:
		global_position = _walk_target
		_walk_target = Vector2.INF
		velocity = Vector2.ZERO
		_update_animation(Vector2.ZERO)
		arrived.emit()
		return
	global_position += velocity * delta
	_update_animation(left.normalized())


## 서 있는 방향을 정한다(연출용).
func face(direction: String) -> void:
	_facing = direction
	_update_animation(Vector2.ZERO)


## 앉기 / 일어서기. 앉은 자세 시트가 없으면 무시한다.
func set_sitting(on: bool) -> void:
	_sitting = on and sit_sheet != null and _anim != null and _anim.sprite_frames != null \
		and _anim.sprite_frames.has_animation(&"sit")
	if _sitting:
		_facing = "down"
	_update_animation(Vector2.ZERO)


func is_sitting() -> bool:
	return _sitting


## 조사할 수 있는 지점 앞에 섰을 때 머리 위 "!" 말풍선을 켜고 끈다(임시 표시, InteractIcon).
func set_interact_hint(on: bool) -> void:
	var icon: InteractIcon = get_node_or_null("InteractIcon")
	if icon != null:
		icon.set_shown(on)


## 시트의 방향별 행 매핑을 바꾸고 애니메이션을 다시 만든다(test 씬에서 확인용).
func set_direction_rows(walk: PackedInt32Array, idle: PackedInt32Array) -> void:
	direction_rows = walk
	idle_rows = idle
	if sprite_sheet == null or _anim == null:
		return
	_anim.sprite_frames = _build_sprite_frames()
	var idle_name := StringName("idle_%s" % _facing)
	if _anim.sprite_frames.has_animation(idle_name):
		_anim.play(idle_name)


func _read_direction() -> Vector2:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction.length() > 1.0:
		direction = direction.normalized()
	return direction


func _update_animation(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		_sitting = false
		if absf(direction.x) > absf(direction.y):
			_facing = "right" if direction.x > 0.0 else "left"
		else:
			_facing = "down" if direction.y > 0.0 else "up"

	if _placeholder.visible:
		_placeholder.set("facing", _facing)
		_placeholder.set("walking", direction != Vector2.ZERO)
		return

	if _anim.sprite_frames == null:
		return
	var prefix: String = "walk" if direction != Vector2.ZERO else "idle"
	var animation_name: StringName = StringName("%s_%s" % [prefix, _facing])
	if _sitting:
		animation_name = &"sit"
	_anim.position = sit_offset if _sitting else Vector2.ZERO
	_anim.speed_scale = clampf(velocity.length() / SPEED, MIN_WALK_ANIMATION, 1.0) if direction != Vector2.ZERO else 1.0
	if _anim.sprite_frames.has_animation(animation_name) and _anim.animation != animation_name:
		_play(animation_name)


## 걷다가 방향만 바꾸면 딛던 발을 그대로 이어 간다(첫 칸부터 다시 시작하면 같은 발이 두 번 나간다).
func _play(animation_name: StringName) -> void:
	var walking_on: bool = String(_anim.animation).begins_with("walk") and String(animation_name).begins_with("walk")
	var frame: int = _anim.frame
	var progress: float = _anim.frame_progress
	_anim.play(animation_name)
	if walking_on:
		_anim.set_frame_and_progress(frame, progress)


## 시트를 행 단위로 잘라 walk_*/idle_* 애니메이션을 만든다.
func _build_sprite_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteSheetFrames.build(
		sprite_sheet, sheet_rows, direction_rows, idle_rows, animation_fps, idle_fps
	)
	if stand_sheet != null:
		SpriteSheetFrames.replace_rows(frames, stand_sheet, [&"idle_up", &"idle_left", &"idle_right"], idle_fps)
	if sit_sheet != null:
		SpriteSheetFrames.add_strip(frames, sit_sheet, &"sit", idle_fps)
	return frames
