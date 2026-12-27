extends Control
## '해바라기' 창밖 연출. 배경 이미지(bg_sunflower_time.png)를 화면에 꽉 채워 그린다.
##
## 따스한 햇빛 / 태양을 향해 멈춰 선 식물들 / 숨죽인 도시.

const BACKGROUND: Texture2D = preload("res://assets/backgrounds/bg_sunflower_time.png")
## 이미지 안 태양의 위치 (이미지 크기에 대한 비율).
const SUN_UV: Vector2 = Vector2(0.565, 0.13)
const SUN_GLOW: Color = Color(1.0, 0.957, 0.792, 0.18)

## 몇째 날의 창밖인지. 지금은 이미지가 하나라 모든 날이 같은 그림이다.
## (날마다 다른 그림이 생기면 이 값으로 고른다.)
@export var day: int = 1

var _time: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var image_size: Vector2 = BACKGROUND.get_size()
	# 비율을 지키며 화면을 덮는다 (넘치는 쪽은 가운데 기준으로 잘림).
	var cover: float = maxf(size.x / image_size.x, size.y / image_size.y)
	var drawn: Vector2 = image_size * cover
	var origin: Vector2 = (size - drawn) * 0.5
	draw_texture_rect(BACKGROUND, Rect2(origin, drawn), false)

	# 햇빛이 천천히 숨 쉬듯 일렁인다.
	var sun_center: Vector2 = origin + drawn * SUN_UV
	var pulse: float = 0.5 + 0.5 * sin(_time * 1.5)
	var glow := SUN_GLOW
	glow.a *= pulse
	draw_circle(sun_center, drawn.y * 0.14, glow)
	draw_circle(sun_center, drawn.y * 0.07, glow)
