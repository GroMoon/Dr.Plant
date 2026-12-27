extends GutTest
## 약물 보관실(room_storage.tscn): 대본이 부르는 조사 지점이 모두 있고 걸어서 닿으며,
## 약병 그림(MedicineRack)이 진열랙과 테이블 사이를 옮겨 다닌다.

const ROOM_SCENE: PackedScene = preload("res://scenes/field/room_storage.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")
const LINES: Script = preload("res://scripts/field/storage_lines.gd")
## 의사 발밑 충돌체(field_player.tscn)와 같은 크기 · 자리.
const BODY_RADIUS: float = 16.0
const BODY_OFFSET: Vector2 = Vector2(0.0, -4.0)
## 길찾기 격자 한 칸(월드 픽셀).
const STEP: float = 10.0
## 진열랙 앞을 지나갈 때 발이 놓이는 높이.
const LANE_Y: float = 252.0

var _room: FieldRoom
var _rack: MedicineRack


func before_each() -> void:
	_room = ROOM_SCENE.instantiate()
	add_child_autofree(_room)
	_rack = _room.get_node("Rack")
	await wait_physics_frames(2)


func test_every_promised_spot_exists_once() -> void:
	var ids: PackedStringArray = []
	for target: Interactable in _room.interactables():
		ids.append(target.id)
	var expected: PackedStringArray = ["storage_exit", "storage_rule", "storage_table", "medicine_book"]
	for id: String in Medicine.ids():
		expected.append("med_%s" % id)
	for id: String in expected:
		assert_eq(ids.count(id), 1, "조사 지점이 없거나 겹친다: %s" % id)
	assert_eq(ids.size(), expected.size())
	for node_name: String in ["Tint", "Npcs", "Arrivals/storage_exit"]:
		assert_not_null(_room.get_node_or_null(node_name), node_name)
	assert_eq(_room.arrival("storage_exit"), _room.spawn_point)


func test_labels_exist_in_both_languages() -> void:
	for locale: String in ["ko", "en"]:
		for target: Interactable in _room.interactables():
			var named: bool = LINES.STRINGS[locale].has(target.label_key) or Medicine.STRINGS[locale].has(target.label_key)
			assert_true(named, "이름표 문구가 없다(%s): %s" % [locale, target.label_key])


## 문으로 들어온 자리에서 모든 조사 지점까지 걸어갈 수 있다.
func test_every_spot_is_reachable_from_the_door() -> void:
	assert_true(_is_free(_room.spawn_point), "들어온 자리가 막혀 있다.")
	var reached: Array[Vector2] = _flood(_room.spawn_point)
	for target: Interactable in _room.interactables():
		var found: bool = reached.any(func(at: Vector2) -> bool: return _focus_at(at) == target)
		assert_true(found, "걸어가서 조사할 수 없다: %s" % target.id)


## 들어온 자리는 비어 있고, 그 자리에서 바로 문을 다시 조사할 수 있다(실제 의사를 세워 본다).
func test_arrival_spot_is_free_and_reaches_the_door() -> void:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	_room.add_child(player)
	_room.set_player(player)
	player.global_position = _room.arrival("storage_exit")
	await wait_physics_frames(3)
	await wait_process_frames(2)
	assert_false(player.test_move(player.global_transform, Vector2.ZERO), "들어온 자리가 막혀 있다.")
	assert_eq(_room.focus(), _room.find_interactable("storage_exit"), "들어온 자리에서 문에 손이 닿지 않는다.")


## 진열랙 앞을 옆으로 걸으면 끊기는 자리 없이 늘 바로 앞의 약이 잡힌다.
func test_nearest_bottle_is_picked_along_the_rack() -> void:
	for id: String in Medicine.ids():
		var x: float = MedicineRack.shelf_position(id).x
		assert_eq(_room.find_interactable("med_%s" % id).position.x, x, "병과 조사 지점의 자리가 어긋났다: %s" % id)
		for offset: float in [-46.0, -20.0, 0.0, 20.0, 46.0]:
			var target: Interactable = _focus_at(Vector2(x + offset, LANE_Y))
			assert_not_null(target, "%s 앞(%+d)에서 아무것도 안 잡힌다." % [id, offset])
			if target != null:
				assert_eq(target.id, "med_%s" % id, "%s 앞(%+d)에서 다른 것이 잡힌다." % [id, offset])


func test_refresh_moves_bottles() -> void:
	for id: String in Medicine.ids():
		assert_true(_rack.is_on_shelf(id), "처음에는 모두 진열랙에 있다: %s" % id)
	var held: Array[String] = ["mica"]
	var placed: Array[String] = ["larimar", "realgar"]
	var nothing: Array[String] = []
	_rack.refresh(held + nothing, placed)
	for id: String in Medicine.ids():
		assert_eq(_rack.is_on_shelf(id), not (id in held or id in placed), id)
	assert_eq(_rack.on_table(), placed)
	_rack.refresh(nothing, nothing)
	assert_true(_rack.is_on_shelf("mica"), "돌려놓으면 진열랙에 다시 보인다.")
	_rack.refresh(nothing, Medicine.ids())
	assert_eq(_rack.on_table().size(), Medicine.KEEP_COUNT, "테이블에는 다섯 개까지만 그린다.")
	assert_false(_rack.is_on_shelf(Medicine.ids()[-1]), "테이블에 못 그린 약도 진열랙에는 남지 않는다.")


## 테이블의 병은 테이블 그림 위에, 테이블 바로 다음 순서로 그려진다.
func test_bottles_stand_on_the_table() -> void:
	var table: Sprite2D = _room.get_node("Table")
	var area: Rect2 = table.get_rect()
	var top_left: Vector2 = table.position + area.position * table.scale
	var on_top := Rect2(top_left, Vector2(area.size.x * table.scale.x, 62.0))
	for index: int in Medicine.KEEP_COUNT:
		var base: Vector2 = MedicineRack.table_position(index)
		var half: float = MedicineRack.FRONT.get_width() * MedicineRack.PIXEL * 0.5
		for x: float in [base.x - half, base.x + half]:
			assert_true(on_top.has_point(Vector2(x, base.y)), "%d번째 병이 테이블 밖에 있다." % index)
	assert_between((_rack.get_node("OnTable") as Node2D).position.y - table.position.y, 0.0, 1.0)
	assert_true(_room.y_sort_enabled and _rack.y_sort_enabled, "y 정렬이 꺼지면 의사가 늘 테이블 앞에 그려진다.")


## 약 앞 · 테이블 앞에 바짝 서도 머리 위 "!" 말풍선이 라벨의 도형을 가리지 않는다.
func test_hint_bubble_does_not_cover_the_labels() -> void:
	var player: FieldPlayer = autofree(PLAYER_SCENE.instantiate())
	var icon: Node2D = player.get_node_or_null("InteractIcon")
	if icon == null:
		pass_test("말풍선을 외곽선 표시로 바꿨다면 볼 것이 없다.")
		return
	var bubble_top: float = icon.position.y - InteractIcon.BUBBLE_RADIUS - InteractIcon.BOB_HEIGHT
	var mark: Texture2D = MedicineRack.MARKS["△"]
	var marks_bottom: float = (MedicineRack.LABEL_CENTER_Y - MedicineRack.FRONT.get_height() + mark.get_height() * 0.5) * MedicineRack.PIXEL
	for bottle: Vector2 in [MedicineRack.shelf_position("dendritic"), MedicineRack.shelf_position("spinel"), MedicineRack.table_position(0), MedicineRack.table_position(4)]:
		var front: float = 420.0 if bottle.y > 200.0 else 270.0
		while _is_free(Vector2(bottle.x, front - 1.0)):
			front -= 1.0
		assert_gt(front + bubble_top, bottle.y + marks_bottom, "말풍선이 라벨을 가린다: %s" % bottle)


# ── 도우미 ────────────────────────────────────────────────────────────

func _is_free(at: Vector2) -> bool:
	var circle := CircleShape2D.new()
	circle.radius = BODY_RADIUS
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, at + BODY_OFFSET)
	return _room.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _flood(from: Vector2) -> Array[Vector2]:
	var seen: Dictionary = {Vector2i.ZERO: true}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var reached: Array[Vector2] = []
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		reached.append(from + Vector2(cell) * STEP)
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + side
			if not seen.has(next):
				seen[next] = true
				if _is_free(from + Vector2(next) * STEP):
					queue.append(next)
	return reached


## 그 자리에 섰을 때 잡히는 조사 지점(FieldRoom._update_focus 와 같은 규칙: 닿는 것 가운데 가장 가까운 것).
func _focus_at(at: Vector2) -> Interactable:
	var best: Interactable = null
	for target: Interactable in _room.interactables():
		if not _in_reach(target, at + BODY_OFFSET):
			continue
		if best == null or target.position.distance_to(at) < best.position.distance_to(at):
			best = target
	return best


func _in_reach(target: Interactable, body: Vector2) -> bool:
	var shape_node: CollisionShape2D = target.get_node("Shape")
	var circle := CircleShape2D.new()
	circle.radius = BODY_RADIUS
	return shape_node.shape.collide(shape_node.global_transform, circle, Transform2D(0.0, body))
