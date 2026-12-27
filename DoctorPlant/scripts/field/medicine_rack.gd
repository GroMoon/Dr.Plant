extends Node2D
class_name MedicineRack
## 약물 보관실의 약병 그림. 진열랙에 있는 약은 랙에, 골라 둔 약은 가운데 테이블에 그린다.
## 약의 색 · 제조 연도 도형은 Medicine 표에서 가져오므로, 표를 고치면 그림도 따라 바뀐다.
##
## 방의 뿌리와 이 노드는 y 정렬을 켠다. 랙의 병은 맨 뒤에, 테이블의 병은 OnTable 자식(테이블 바로 위 순서)에 그려서
## 의사가 테이블 뒤에 서면 병이 의사 앞에, 앞에 서면 의사가 병 앞에 온다.

const GLASS: Texture2D = preload("res://assets/props/storage/bottle_glass_tmp.png")
const FRONT: Texture2D = preload("res://assets/props/storage/bottle_front_tmp.png")
const EMPTY: Texture2D = preload("res://assets/props/storage/bottle_empty_tmp.png")
const MARKS: Dictionary = {
	"△": preload("res://assets/props/storage/mark_triangle_tmp.png"),
	"○": preload("res://assets/props/storage/mark_circle_tmp.png"),
	"□": preload("res://assets/props/storage/mark_square_tmp.png"),
}
## 그림 1픽셀이 월드에서 차지하는 크기. 배경과 같아서 확대 1.6 화면에서 1:1 로 보인다.
const PIXEL: float = 0.625
## 진열랙에서 병이 서는 자리. Medicine.ITEMS 순서(대본의 1~8번)와 같다.
const SHELF_X: Array[float] = [186.0, 282.0, 378.0, 474.0, 780.0, 876.0, 972.0, 1068.0]
const SHELF_Y: float = 139.5
## 테이블에 놓이는 자리: 가운데에서부터 병 사이 간격 · 병 바닥의 높이.
const TABLE_CENTER: Vector2 = Vector2(627.0, 291.0)
const TABLE_GAP: float = 42.0
## 라벨 한가운데(병 그림 위에서부터의 픽셀)와 도형 사이 간격(픽셀).
const LABEL_CENTER_Y: float = 44.5
const MARK_GAP: float = 1.5
const INK: Color = Color(0.20, 0.23, 0.32)

@onready var _on_table: Node2D = $OnTable

var _held: Array[String] = []
var _placed: Array[String] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_on_table.draw.connect(_draw_table)


## held: 들고 있는 약 · placed: 테이블에 놓은 약. 둘 다 진열랙에서는 빈 자리로 보인다.
## 테이블에는 놓은 순서대로 다섯 개까지만 그린다.
func refresh(held: Array[String], placed: Array[String]) -> void:
	_held = held.duplicate()
	_placed = placed.duplicate()
	queue_redraw()
	if _on_table != null:
		_on_table.queue_redraw()


func is_on_shelf(id: String) -> bool:
	return Medicine.ITEMS.has(id) and not _held.has(id) and not _placed.has(id)


## 테이블 위에 그리는 약(놓은 순서, 왼쪽부터).
func on_table() -> Array[String]:
	return _placed.slice(0, Medicine.KEEP_COUNT)


## 진열랙에서 그 약의 병 바닥 가운데(월드 좌표).
static func shelf_position(id: String) -> Vector2:
	return Vector2(SHELF_X[Medicine.ids().find(id)], SHELF_Y)


## 테이블 위 index 번째 자리의 병 바닥 가운데(월드 좌표).
static func table_position(index: int) -> Vector2:
	return TABLE_CENTER + Vector2((float(index) - float(Medicine.KEEP_COUNT - 1) * 0.5) * TABLE_GAP, 0.0)


func _draw() -> void:
	for id: String in Medicine.ids():
		if is_on_shelf(id):
			_draw_bottle(self, id, shelf_position(id))
		else:
			_draw_sprite(self, EMPTY, shelf_position(id), Color.WHITE)


func _draw_table() -> void:
	var shown: Array[String] = on_table()
	for index: int in shown.size():
		_draw_bottle(_on_table, shown[index], table_position(index) - _on_table.position)


func _draw_bottle(canvas: Node2D, id: String, base: Vector2) -> void:
	canvas.draw_set_transform(base + Vector2(0.0, -1.0), 0.0, Vector2(1.0, 0.24))
	canvas.draw_circle(Vector2.ZERO, 17.5, Color(0.16, 0.19, 0.28, 0.28))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_sprite(canvas, GLASS, base, Medicine.color_of(id))
	_draw_sprite(canvas, FRONT, base, Color.WHITE)
	_draw_marks(canvas, id, base)


## 병 바닥 가운데가 base 에 오게 그린다.
func _draw_sprite(canvas: Node2D, texture: Texture2D, base: Vector2, color: Color) -> void:
	var size: Vector2 = texture.get_size() * PIXEL
	canvas.draw_texture_rect(texture, Rect2(base - Vector2(size.x * 0.5, size.y), size), false, color)


## 라벨에 제조 연도 도형을 가운데 맞춰 늘어놓는다.
func _draw_marks(canvas: Node2D, id: String, base: Vector2) -> void:
	var shapes: String = Medicine.shapes(id)
	var mark_size: Vector2 = (MARKS["△"] as Texture2D).get_size() * PIXEL
	var step: float = mark_size.x + MARK_GAP * PIXEL
	var middle := Vector2(base.x, base.y - (FRONT.get_height() - LABEL_CENTER_Y) * PIXEL)
	for index: int in shapes.length():
		var center := middle + Vector2((float(index) - float(shapes.length() - 1) * 0.5) * step, 0.0)
		canvas.draw_texture_rect(MARKS[shapes[index]], Rect2(center - mark_size * 0.5, mark_size), false, INK)
