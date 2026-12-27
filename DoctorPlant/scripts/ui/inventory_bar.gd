extends Control
class_name InventoryBar
## 들고 있는 약을 보여 주는 줄(4화 약물 보관실). 화면 오른쪽 가장자리에 칸이 세로로 정해진 수만큼 늘 보인다.
## 조작은 받지 않는다. show_items() 로 보이고 clear() 로 숨긴다.
##
## 자리: 진열랙의 오른쪽 끝 약병(화면 x 1736 까지)과 라벨을 가리지 않아야 해서 가로가 아니라 세로로 세웠다.
## 의사가 오른쪽 구석으로 걸어가 줄 뒤에 들어오면 줄이 옅어진다.
## 약병은 도형으로 그린다. draw_bottle() 은 조합 창(MixingPanel)도 같이 쓴다. 모양은 보관실 진열랙의 병에 맞췄다.

const CELL_SIZE: Vector2 = Vector2(92.0, 106.0)
const BOTTLE_RECT: Rect2 = Rect2(18.0, 7.0, 56.0, 73.0)
const NAME_FONT_SIZE: int = 15
const NAME_FONT_MIN: int = 10
const FADE_TIME: float = 0.2
const POP_TIME: float = 0.35
const POP_SCALE: float = 1.3
## 의사가 뒤에 있을 때의 짙기와 바뀌는 빠르기(1초에 이만큼).
const BEHIND_ALPHA: float = 0.3
const BEHIND_SPEED: float = 4.0
## 의사를 아직 못 찾았을 때 다시 찾아보는 간격(초). 방을 옮기면 의사가 새로 만들어질 수 있다.
const FIND_INTERVAL: float = 0.3
## 의사의 몸(발밑 기준, 월드 크기).
const PLAYER_BODY: Rect2 = Rect2(-20.0, -90.0, 40.0, 92.0)
const COLOR_TEXT: Color = Color(0.859, 0.902, 0.831)
const COLOR_EMPTY: Color = Color(0.478, 0.706, 0.49, 0.55)

## ── 약병 색 ──
const GLASS: Color = Color(0.72, 0.80, 0.82, 0.30)
const EDGE: Color = Color(0.30, 0.33, 0.42)
const CAP: Color = Color(0.47, 0.51, 0.60)
const LABEL: Color = Color(0.98, 0.97, 0.92)
const INK: Color = Color(0.20, 0.23, 0.32)

@onready var _panel: PanelContainer = $Panel
@onready var _title: Label = $Panel/Rows/Title
@onready var _column: VBoxContainer = $Panel/Rows/Cells

var _ids: Array[String] = []
var _capacity: int = 0
var _cells: Array[Control] = []
var _fade: Tween = null
var _player: FieldPlayer = null
var _find_wait: float = 0.0


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if not visible:
		return
	if not is_instance_valid(_player):
		_find_wait -= delta
		if _find_wait <= 0.0:
			_find_wait = FIND_INTERVAL
			_player = _find_player()
	var alpha: float = BEHIND_ALPHA if _is_player_behind() else 1.0
	_panel.modulate.a = move_toward(_panel.modulate.a, alpha, BEHIND_SPEED * delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_render()


## 들고 있는 약(Medicine 의 id)을 차례로 보여 준다. 비어 있어도 빈 칸은 보인다.
func show_items(ids: Array[String], capacity: int = Medicine.KEEP_COUNT) -> void:
	var before: Array[String] = _ids
	_ids = ids.duplicate()
	if capacity != _capacity:
		_capacity = capacity
		_build_cells()
	_render()
	for i: int in mini(_ids.size(), _cells.size()):
		if not before.has(_ids[i]):
			_pop(_cells[i])
	if not visible:
		modulate.a = 0.0
		show()
	_fade_in()


## 줄을 비우고 숨긴다.
func clear() -> void:
	_ids = []
	_render()
	_kill_fade()
	hide()


func items() -> Array[String]:
	return _ids.duplicate()


func cell_count() -> int:
	return _cells.size()


func _find_player() -> FieldPlayer:
	var found: Array[Node] = get_tree().root.find_children("*", "FieldPlayer", true, false)
	return found[0] as FieldPlayer if not found.is_empty() else null


func _is_player_behind() -> bool:
	if not is_instance_valid(_player) or not _player.is_visible_in_tree():
		return false
	return _panel.get_global_rect().intersects(_player.get_global_transform_with_canvas() * PLAYER_BODY)


func _build_cells() -> void:
	for cell: Control in _cells:
		_column.remove_child(cell)
		cell.queue_free()
	_cells.clear()
	for i: int in _capacity:
		var cell := Control.new()
		cell.name = "Cell%d" % i
		cell.custom_minimum_size = CELL_SIZE
		cell.pivot_offset = CELL_SIZE * 0.5
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.draw.connect(_draw_cell.bind(cell, i))
		_column.add_child(cell)
		_cells.append(cell)


func _render() -> void:
	_title.text = tr("PANEL_INVENTORY").format([_ids.size(), _capacity])
	for cell: Control in _cells:
		cell.queue_redraw()


func _draw_cell(cell: Control, index: int) -> void:
	var slot := Rect2(Vector2(1.0, 1.0), CELL_SIZE - Vector2(2.0, 2.0))
	if index >= _ids.size():
		cell.draw_style_box(_slot_style(COLOR_EMPTY, 0.35), slot)
		return
	var id: String = _ids[index]
	cell.draw_style_box(_slot_style(Medicine.color_of(id).lerp(Color.WHITE, 0.15), 0.75), slot)
	draw_bottle(cell, id, BOTTLE_RECT)
	var font: Font = get_theme_font(&"font", &"Label")
	var text: String = tr(Medicine.name_key(id))
	var width: float = CELL_SIZE.x - 8.0
	var font_size: int = NAME_FONT_SIZE
	while font_size > NAME_FONT_MIN and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
		font_size -= 1
	cell.draw_string(font, Vector2(4.0, CELL_SIZE.y - 9.0), text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, COLOR_TEXT)


func _slot_style(border: Color, fill: float) -> StyleBoxFlat:
	var style: StyleBoxFlat = _round_box(Color(0.098, 0.137, 0.117, fill), 8, 8)
	style.border_color = border
	style.set_border_width_all(2)
	return style


## 새로 들어온 약의 칸이 살짝 튄다.
func _pop(cell: Control) -> void:
	cell.scale = Vector2.ONE * POP_SCALE
	var tween := cell.create_tween()
	tween.tween_property(cell, "scale", Vector2.ONE, POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _fade_in() -> void:
	_kill_fade()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, FADE_TIME)


func _kill_fade() -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = null


# ── 약병 그림 ─────────────────────────────────────────────────────────

## rect 안에 약병을 그린다. fill 은 남은 양(0~1). 라벨에는 제조 연도(△○□)를 도형으로 적는다.
static func draw_bottle(target: CanvasItem, id: String, rect: Rect2, fill: float = 1.0) -> void:
	var color: Color = Medicine.color_of(id)
	var w: float = rect.size.x
	var h: float = rect.size.y
	var line: int = maxi(roundi(w * 0.055), 2)
	var radius: int = roundi(w * 0.25)
	var body := Rect2(rect.position + Vector2(0.0, h * 0.23), Vector2(w, h * 0.77))
	var inside: Rect2 = body.grow(-float(line))
	var full: bool = fill >= 1.0

	# 바닥 그림자
	target.draw_set_transform(Vector2(body.get_center().x, body.end.y - h * 0.01), 0.0, Vector2(1.0, 0.16))
	target.draw_circle(Vector2.ZERO, w * 0.56, Color(0.0, 0.0, 0.0, 0.3))
	target.draw_set_transform(Vector2.ZERO)

	# 유리 몸통
	var glass: StyleBoxFlat = _round_box(GLASS, radius, radius)
	glass.border_color = EDGE
	glass.set_border_width_all(line)
	target.draw_style_box(glass, body)
	# 목은 몸통과 이어지므로 몸통 윗선을 덮어 그린다
	var neck := Rect2(body.position.x + w * 0.29, rect.position.y + h * 0.16, w * 0.42, h * 0.07 + float(line))
	target.draw_rect(neck, EDGE)
	target.draw_rect(neck.grow_individual(-float(line), 0.0, -float(line), 0.0), color if full else EDGE.lightened(0.25))
	# 약
	if fill > 0.0:
		var top: float = lerpf(inside.end.y, inside.position.y, clampf(fill, 0.0, 1.0))
		var top_radius: int = maxi(radius - line - roundi(top - inside.position.y), 0)
		target.draw_style_box(
			_round_box(color, top_radius, radius - line), Rect2(inside.position.x, top, inside.size.x, inside.end.y - top)
		)
	# 라벨
	var label := Rect2(inside.position.x, rect.position.y + h * 0.48, inside.size.x, h * 0.32)
	target.draw_rect(label, LABEL)
	target.draw_rect(Rect2(label.position, Vector2(label.size.x, 1.0)), LABEL.darkened(0.3))
	target.draw_rect(Rect2(label.position + Vector2(0.0, label.size.y - 1.0), Vector2(label.size.x, 1.0)), LABEL.darkened(0.3))
	draw_shapes(target, Medicine.shapes(id), label.grow(-label.size.y * 0.12), INK)
	# 빛
	var shine: StyleBoxFlat = _round_box(Color(1.0, 1.0, 1.0, 0.45), line, line)
	var shine_x: float = inside.position.x + w * 0.05
	target.draw_style_box(shine, Rect2(shine_x, rect.position.y + h * 0.31, w * 0.10, h * 0.14))
	target.draw_style_box(shine, Rect2(shine_x, rect.position.y + h * 0.83, w * 0.10, h * 0.09))
	# 뚜껑
	var cap := Rect2(rect.position.x + w * 0.21, rect.position.y, w * 0.58, h * 0.19)
	var cap_box: StyleBoxFlat = _round_box(CAP, line, line)
	cap_box.border_color = EDGE
	cap_box.set_border_width_all(line)
	target.draw_style_box(cap_box, cap)
	target.draw_rect(Rect2(cap.position + Vector2(w * 0.09, h * 0.05), Vector2(w * 0.26, maxf(h * 0.03, 1.0))), CAP.lightened(0.4))


static func _round_box(color: Color, top_radius: int, bottom_radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.corner_radius_top_left = top_radius
	box.corner_radius_top_right = top_radius
	box.corner_radius_bottom_left = bottom_radius
	box.corner_radius_bottom_right = bottom_radius
	return box


## 도형 숫자(예: "△○")를 rect 가운데에 나란히 그린다.
static func draw_shapes(target: CanvasItem, text: String, rect: Rect2, color: Color) -> void:
	var count: int = text.length()
	if count == 0:
		return
	var unit: float = minf(rect.size.y, rect.size.x / (float(count) * 1.12))
	var step: float = unit * 1.12
	var start: float = rect.get_center().x - step * float(count - 1) * 0.5
	var line: float = maxf(unit * 0.12, 1.2)
	for i: int in count:
		var center := Vector2(start + step * float(i), rect.get_center().y)
		var r: float = unit * 0.40
		match text[i]:
			"△":
				var top := center + Vector2(0.0, -r)
				var left := center + Vector2(-r, r * 0.8)
				var right := center + Vector2(r, r * 0.8)
				target.draw_polyline(PackedVector2Array([top, right, left, top, right]), color, line, true)
			"○":
				target.draw_arc(center, r, 0.0, TAU, 24, color, line, true)
			"□":
				target.draw_rect(Rect2(center - Vector2(r, r) * 0.88, Vector2(r, r) * 1.76), color, false, line)
