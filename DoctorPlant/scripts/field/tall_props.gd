extends Node2D
class_name TallProps
## 나무 · 가로등처럼 의사가 뒤로 지나갈 수 있는 키 큰 물건을 모아 둔다.
## 물건 하나는 맵 그림의 같은 자리를 오려 덧그린 Polygon2D 이고, 위치의 y 가 바닥이다.
## 의사와의 앞뒤 순서는 y 정렬이 정한다. 여기서는 의사가 물건 뒤에 거의 다 가려졌을 때만
## 그 물건을 반투명하게 해서 의사를 놓치지 않게 한다.

const FADED_ALPHA: float = 0.45
## 1초에 바뀌는 투명도.
const FADE_SPEED: float = 4.0
## 의사 몸에서 가려졌는지 살피는 점(발 위치 기준). 이 가운데 HIDDEN_COUNT 개 이상 가려지면 안 보이는 것으로 친다.
const BODY_POINTS: Array[Vector2] = [Vector2(-12, -72), Vector2(12, -72), Vector2(-10, -20), Vector2(10, -20)]
const HIDDEN_COUNT: int = 3

@onready var _room: FieldRoom = get_parent() as FieldRoom


func _process(delta: float) -> void:
	var player: Node2D = _room.player() if _room != null else null
	for child: Node in get_children():
		var prop := child as Polygon2D
		if prop == null:
			continue
		var target: float = FADED_ALPHA if player != null and hides(prop, player.global_position) else 1.0
		if prop.modulate.a != target:
			prop.modulate.a = move_toward(prop.modulate.a, target, FADE_SPEED * delta)


## 발이 feet 에 있는 의사가 이 물건 뒤에 거의 다 가려지는지.
func hides(prop: Polygon2D, feet: Vector2) -> bool:
	if feet.y >= prop.global_position.y:
		return false
	var covered: int = 0
	for point: Vector2 in BODY_POINTS:
		if Geometry2D.is_point_in_polygon(prop.to_local(feet + point), prop.polygon):
			covered += 1
	return covered >= HIDDEN_COUNT
