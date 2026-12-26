extends Node2D
class_name InteractIcon
## 조사할 수 있는 지점 앞에 섰을 때 의사 머리 위에 뜨는 작은 "!" 말풍선.
## 에셋이 없어 도형으로 그린다(CLAUDE.md 기본 규칙 5).
##
## 임시 표시다. 확정 방향은 "다가가면 소품 외곽선 · 하이라이트"(guidelines/workflow.md "확정된 구현 방향"),
## 진료실 소품을 씬에 붙이면 그쪽으로 바꾸고 이 아이콘은 뺀다.

const BUBBLE_RADIUS: float = 8.0
const TAIL: PackedVector2Array = [Vector2(-3.0, 6.0), Vector2(3.0, 6.0), Vector2(0.0, 11.0)]
const BUBBLE_COLOR: Color = Color(0.98, 0.976, 0.941)
const OUTLINE_COLOR: Color = Color(0.165, 0.2, 0.173)
const MARK_COLOR: Color = Color(0.851, 0.49, 0.18)
const BOB_HEIGHT: float = 1.5
const BOB_SPEED: float = 4.0
const FADE_TIME: float = 0.12

var _time: float = 0.0
var _shown: bool = false
var _tween: Tween = null


func _ready() -> void:
	visible = false
	modulate.a = 0.0


func set_shown(on: bool) -> void:
	if _shown == on:
		return
	_shown = on
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if on:
		visible = true
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0 if on else 0.0, FADE_TIME)
	if not on:
		_tween.tween_callback(hide)


func is_shown() -> bool:
	return _shown


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var lift := Vector2(0.0, sin(_time * BOB_SPEED) * BOB_HEIGHT)
	var tail := PackedVector2Array()
	for point: Vector2 in TAIL:
		tail.append(point + lift)
	draw_colored_polygon(tail, BUBBLE_COLOR)
	draw_polyline(PackedVector2Array([tail[0], tail[2], tail[1]]), OUTLINE_COLOR, 1.5)
	draw_circle(lift, BUBBLE_RADIUS, BUBBLE_COLOR)
	draw_arc(lift, BUBBLE_RADIUS, 0.0, TAU, 24, OUTLINE_COLOR, 1.5)
	draw_rect(Rect2(lift + Vector2(-1.25, -5.0), Vector2(2.5, 6.0)), MARK_COLOR)
	draw_circle(lift + Vector2(0.0, 3.6), 1.4, MARK_COLOR)
