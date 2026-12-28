extends GutTest
## 마을 맵: 갈 수 있어야 하는 곳에 모두 걸어갈 수 있고, 물 · 건물 · 나무는 막혀 있고,
## 덧그린 키 큰 물건이 맵 그림과 어긋나지 않는다. 좌표는 맵 그림(2000x1500)의 픽셀로 적는다.

const TOWN_SCENE: PackedScene = preload("res://scenes/field/room_town.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/field/room_lobby.tscn")
const TOWN_LINES: Script = preload("res://scripts/field/town_lines.gd")
## 좌표를 적은 기준 그림의 크기. 그림을 더 큰 것으로 바꿔도 이 좌표는 그대로 쓴다.
const MAP_SIZE: Vector2 = Vector2(2000, 1500)
## 길찾기 격자 한 칸(월드 픽셀).
const STEP: float = 20.0
const REACHABLE: Dictionary = {
	"병원 문 앞": Vector2(859, 253), "주차장": Vector2(580, 180), "상점 문 앞": Vector2(636, 500),
	"서쪽 산책로": Vector2(235, 350), "서쪽 다리 건너": Vector2(25, 630), "남쪽 다리": Vector2(825, 1070),
	"공원 안": Vector2(1262, 460), "북쪽 집 문 앞": Vector2(1312, 206), "벽돌집 문 앞": Vector2(1784, 246),
	"동쪽 집 문 앞": Vector2(1801, 482), "서쪽 집 문 앞": Vector2(395, 858), "카페 문 앞": Vector2(636, 894),
	"목조 집 문 앞": Vector2(989, 856), "헛간 문 앞": Vector2(1082, 890), "분수 앞": Vector2(1671, 905),
	"분수 뒤": Vector2(1671, 746), "강가 풀밭": Vector2(600, 1160), "이끼 집 문 앞": Vector2(142, 1360),
	"빨간 지붕 집 문 앞": Vector2(1540, 1155), "남색 지붕 집 문 앞": Vector2(1848, 1155), "남쪽 공원": Vector2(1610, 1420),
	"놀이터 앞": Vector2(1240, 1450), "동쪽 끝 길": Vector2(1980, 630), "광장 동쪽 길": Vector2(1975, 838),
}
const BLOCKED: Dictionary = {
	"서쪽 물길": Vector2(147, 300), "남쪽 물길": Vector2(500, 1080), "병원": Vector2(860, 150), "상점": Vector2(640, 400),
	"분수": Vector2(1671, 822), "카페": Vector2(620, 760), "공원 나무 밑동": Vector2(1270, 437), "가로등": Vector2(762, 1386),
	"공원 울타리 나무": Vector2(1100, 500), "빨간 지붕 집": Vector2(1540, 1060), "병원 기둥": Vector2(806, 258),
}

var _room: FieldRoom
## 그림 1픽셀이 월드에서 차지하는 크기.
var _scale: float


func before_each() -> void:
	_room = TOWN_SCENE.instantiate()
	# 방이 트리의 바로 밑에 있지 않으므로 단독 실행(F6) 경로를 타지 않는다.
	add_child_autofree(_room)
	_scale = _room.camera_bounds.size.x / MAP_SIZE.x
	await wait_physics_frames(2)


func test_map_fills_camera_bounds() -> void:
	var background: Sprite2D = _room.get_node("Background")
	assert_almost_eq(background.texture.get_size() * background.scale, _room.camera_bounds.size, Vector2(0.01, 0.01), "카메라 범위가 맵 그림과 다르다.")


## 맵 그림 1픽셀은 1920x1080 화면의 1픽셀과 같아야 한다. 늘어나면 인물 옆에서 맵만 흐려 보인다(4000x3000 그림은 1.44배였다).
func test_map_is_not_stretched_too_much() -> void:
	var background: Sprite2D = _room.get_node("Background")
	assert_lte(background.scale.x * _room.follow_zoom, 1.05, "맵 그림이 화면에서 너무 크게 늘어난다.")


func test_every_place_is_reachable_and_solids_block() -> void:
	var reached: Dictionary = _flood(_room.spawn_point)
	for place: String in REACHABLE.keys():
		assert_true(_near_reached(reached, REACHABLE[place] * _scale), "걸어갈 수 없다: %s" % place)
	for solid: String in BLOCKED.keys():
		assert_false(_is_free(BLOCKED[solid] * _scale), "뚫고 지나갈 수 있다: %s" % solid)
	for edge: Vector2 in [Vector2(-5, 630), Vector2(2005, 630), Vector2(385, 10), Vector2(480, 1505)]:
		assert_false(_is_free(edge * _scale), "맵 밖으로 나갈 수 있다: %s" % edge)


## 덧그린 물건은 맵 그림과 같은 그림 · 같은 자리 · 같은 배율이어야 한다. 어긋나면 나무가 두 겹으로 보인다.
func test_tall_props_line_up_with_map() -> void:
	var background: Sprite2D = _room.get_node("Background")
	var props: Array[Node] = _room.get_node("Props").get_children()
	assert_gt(props.size(), 0)
	for node: Node in props:
		var prop := node as Polygon2D
		assert_eq(prop.texture, background.texture, String(prop.name))
		assert_almost_eq(prop.texture_scale * background.scale, Vector2.ONE, Vector2(0.001, 0.001), String(prop.name))
		assert_almost_eq(prop.texture_offset, prop.position, Vector2(0.01, 0.01), String(prop.name))


func test_tree_fades_only_while_player_is_hidden() -> void:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	_room.add_child(player)
	_room.set_player(player)
	var props: TallProps = _room.get_node("Props")
	var tree: Polygon2D = props.get_node("SouthParkTreeA")
	player.global_position = tree.global_position + Vector2(0, -80.0 * _scale)
	await wait_seconds(0.4)
	assert_almost_eq(tree.modulate.a, TallProps.FADED_ALPHA, 0.01, "나무 뒤에 가려졌는데 그대로다.")
	player.global_position = tree.global_position + Vector2(0, 20.0 * _scale)
	await wait_seconds(0.4)
	assert_eq(tree.modulate.a, 1.0, "나무 앞에 섰는데 나무가 반투명하다.")
	var lamp: Polygon2D = props.get_node("SouthParkLampA")
	assert_false(props.hides(lamp, lamp.global_position + Vector2(0, -40.0 * _scale)), "가는 가로등은 반투명해질 필요가 없다.")


## 문마다 조사할 수 있는 자리에 걸어서 닿고, 이름표가 한국어 · 영어에 모두 있다. 의사의 집은 하나뿐이다.
func test_every_door_can_be_reached_and_has_a_name() -> void:
	var reached: Dictionary = _flood(_room.spawn_point)
	var ids: PackedStringArray = []
	for door: Interactable in _room.interactables():
		ids.append(door.id)
		assert_gt(_spots_in_reach(reached, door).size(), 0, "문 앞에 설 수 없다: %s" % door.name)
		for locale: String in ["ko", "en"]:
			var named: bool = TOWN_LINES.STRINGS[locale].has(door.label_key) or Localization.STRINGS[locale].has(door.label_key)
			assert_true(named, "이름표 문구가 없다(%s): %s" % [locale, door.label_key])
	for id: String in ["hospital_door", "home_door"]:
		assert_eq(ids.count(id), 1, id)
	assert_eq(ids.count("closed_door"), ids.size() - 2, "병원 · 의사의 집 말고는 모두 closed_door 여야 한다.")


## 길을 지나기만 할 때는 문이 잡히지 않는다.
func test_doors_are_not_triggered_from_the_street() -> void:
	var on_the_way: Dictionary = {
		"병원 앞 주차장 길": Vector2(859, 300), "상점 앞 보도": Vector2(636, 545), "카페 앞 보도": Vector2(636, 950),
		"목조 집 앞 보도": Vector2(900, 940), "주택가 보도": Vector2(1540, 1215), "남색 지붕 집 앞 보도": Vector2(1848, 1215),
		"북쪽 보도": Vector2(1312, 300), "동쪽 보도": Vector2(1700, 480),
	}
	for place: String in on_the_way.keys():
		for door: Interactable in _room.interactables():
			assert_false(_in_reach(door, on_the_way[place] * _scale), "%s 를 지나기만 해도 %s 이(가) 잡힌다." % [place, door.name])


## 병원 문에서 나와 의사의 집까지 걸어갈 수 있고, 문으로 나왔을 때 서는 자리는 막히지 않은 문 바로 앞이다.
func test_doctor_can_walk_from_hospital_to_home() -> void:
	for id: String in ["hospital_door", "home_door"]:
		var at: Vector2 = _room.arrival(id)
		assert_ne(at, _room.spawn_point, "도착 자리가 없다: %s" % id)
		assert_true(_is_free(at), "도착 자리가 막혀 있다: %s" % id)
		assert_true(_in_reach(_room.find_interactable(id), at), "도착한 자리에서 문을 조사할 수 없다: %s" % id)
	var reached: Dictionary = _flood(_room.arrival("hospital_door"))
	assert_true(_near_reached(reached, _room.arrival("home_door")), "병원에서 집까지 걸어갈 수 없다.")


## 마을 사람은 서로 · 대기실에 늘 있는 사람(Crowd)과 다른 그림이고, 막힌 곳에 끼어 있지 않다.
## (길을 끊지 않는지는 몸이 있는 채로 위의 길찾기 검사가 본다)
func test_townspeople_stand_in_free_spots_with_their_own_look() -> void:
	var seen: Dictionary = {}
	var lobby: FieldRoom = LOBBY_SCENE.instantiate()
	var lobby_names: PackedStringArray = []
	for figure: Node2D in lobby.figures():
		lobby_names.append(String(figure.name))
		var sheet: Texture2D = (figure as PlantFigure).sprite_sheet
		if sheet != null and figure.get_parent().name == &"Crowd":
			seen[sheet.resource_path] = "대기실 %s" % figure.name
	lobby.free()
	var people: Array[Node2D] = _room.figures()
	assert_between(people.size(), 6, 7)
	for figure: Node2D in people:
		var person := figure as PlantFigure
		var path: String = person.sprite_sheet.resource_path
		assert_false(seen.has(path), "%s 와 같은 그림이다: %s" % [seen.get(path, ""), person.name])
		seen[path] = person.name
		assert_false(lobby_names.has(String(person.name)), "혼잣말 구간 이름이 대기실과 겹친다: %s" % person.name)
		assert_true(person.is_blocking(), "뚫고 지나갈 수 있다: %s" % person.name)
		var body: StaticBody2D = person.get_node("Body")
		assert_true(_is_free(person.global_position, PlantFigure.BODY_RADIUS, [body.get_rid()]), "막힌 곳에 서 있다: %s" % person.name)


## 색조는 맵 전체와 인물 · 나무 위를 덮고, 마우스를 막지 않는다.
func test_tint_covers_the_map() -> void:
	var rect: ColorRect = _room.get_node("Tint")
	assert_eq(Rect2(rect.position, rect.size), _room.camera_bounds)
	assert_eq(rect.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(rect.color.a, 0.0)
	assert_gt(rect.z_index, 0)


# ── 도우미 ────────────────────────────────────────────────────────────

func _is_free(at: Vector2, radius: float = 16.0, exclude: Array[RID] = []) -> bool:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.exclude = exclude
	query.transform = Transform2D(0.0, at + Vector2(0, -4))
	return _room.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


## 의사 몸 크기로 걸어서 닿는 격자 칸을 모두 찾는다.
func _flood(from: Vector2) -> Dictionary:
	var start := Vector2i((from / STEP).round())
	assert_true(_is_free(Vector2(start) * STEP), "등장 위치가 막혀 있다.")
	var reached: Dictionary = {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + side
			if not reached.has(next) and _is_free(Vector2(next) * STEP):
				reached[next] = true
				frontier.append(next)
	return reached


func _near_reached(reached: Dictionary, at: Vector2) -> bool:
	var cell := Vector2i((at / STEP).round())
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if reached.has(cell + Vector2i(x, y)):
				return true
	return false


## at 에 선 의사(반지름 16, 발에서 4px 위)가 이 문의 조사 범위에 닿는지.
func _in_reach(door: Interactable, at: Vector2) -> bool:
	var shape: CollisionShape2D = door.get_node("Shape")
	var radius: float = (shape.shape as CircleShape2D).radius
	return shape.global_position.distance_to(at + Vector2(0, -4)) < radius + 16.0


## 걸어서 닿은 칸 가운데 이 문을 조사할 수 있는 자리.
func _spots_in_reach(reached: Dictionary, door: Interactable) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for cell: Vector2i in reached.keys():
		if _in_reach(door, Vector2(cell) * STEP):
			found.append(Vector2(cell) * STEP)
	return found
