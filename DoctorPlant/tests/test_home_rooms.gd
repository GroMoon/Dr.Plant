extends GutTest
## 의사의 집 · 지하 연구실: 대본이 부르는 조사 지점이 모두 있고, 문으로 들어온 자리에서
## 어디든 걸어서 닿고, 이름표가 한국어 · 영어에 모두 있다.

const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")
const LINES: Script = preload("res://scripts/field/indoor_lines.gd")
## 방 이름 → [씬, {조사 지점 id: 개수}, 문으로 들어와 서는 자리(= 그 문의 조사 지점 id)]
const ROOMS: Dictionary = {
	"집": [
		preload("res://scenes/field/room_home.tscn"),
		{"home_exit": 1, "bed": 1, "home_window": 1, "home_desk": 1, "lab_door": 1},
		["home_exit", "lab_door"],
	],
	"연구실": [
		preload("res://scenes/field/room_lab.tscn"),
		{"lab_exit": 1, "book_skin_rate": 1, "book_organic": 1, "book_pandemic": 1, "book_notes": 1, "book_dusty": 3},
		["lab_exit"],
	],
}
## 길찾기 격자 한 칸(월드 픽셀).
const STEP: float = 8.0
## 확대 1.6 · 1920x1080 에서 한 번에 보이는 넓이. 방이 이보다 작으면 화면 가장자리가 빈다.
const VIEW: Vector2 = Vector2(1200, 675)
const PLAYER_RADIUS: float = 16.0
const PLAYER_BODY_OFFSET: Vector2 = Vector2(0, -4)

var _room: FieldRoom


func _open(room_name: String) -> void:
	_room = ROOMS[room_name][0].instantiate()
	# 방이 트리의 바로 밑에 있지 않으므로 단독 실행(F6) 경로를 타지 않는다.
	add_child_autofree(_room)
	await wait_physics_frames(2)


func _close() -> void:
	remove_child(_room)
	_room.queue_free()
	await wait_physics_frames(1)


## 대본(inspect_<id>)과 문 연결(EpisodePlayer.DOORS)이 부르는 이름이 빠짐없이 있다.
func test_promised_points_exist_with_names() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		var counts: Dictionary = {}
		for target: Interactable in _room.interactables():
			counts[target.id] = int(counts.get(target.id, 0)) + 1
			for locale: String in ["ko", "en"]:
				assert_true(LINES.STRINGS[locale].has(target.label_key), "이름표가 없다(%s): %s" % [locale, target.label_key])
		assert_eq_deep(counts, ROOMS[room_name][1])
		assert_not_null(_room.get_node_or_null("Npcs"), "인물을 세울 자리가 없다: %s" % room_name)
		await _close()


## 문으로 들어온 자리는 막히지 않은 문 바로 앞이고, 거기서 모든 조사 지점까지 걸어서 닿는다.
func test_every_point_can_be_reached_from_every_door() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		var doors: Array = ROOMS[room_name][2]
		assert_eq(_room.spawn_point, _room.arrival(doors[0]), "등장 위치가 문 앞이 아니다: %s" % room_name)
		for door: String in doors:
			assert_not_null(_room.get_node_or_null("Arrivals/%s" % door), "도착 자리가 없다: %s" % door)
			var at: Vector2 = _room.arrival(door)
			assert_true(_is_free(at), "도착 자리가 막혀 있다: %s" % door)
			for target: Interactable in _room.interactables():
				assert_eq(_in_reach(target, at), target.id == door, "%s 에 들어선 자리에서 %s" % [door, target.name])
			var reached: Dictionary = _flood(at)
			for target: Interactable in _room.interactables():
				assert_true(_reaches(reached, target), "%s 에서 걸어갈 수 없다: %s" % [door, target.name])
		await _close()


## 방 밖으로 나갈 수 없고, 가구는 뚫고 지나갈 수 없다.
func test_walls_and_furniture_block() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		var walls: StaticBody2D = _room.get_node("Walls")
		for shape: CollisionShape2D in walls.get_children():
			assert_false(_is_free(shape.position - PLAYER_BODY_OFFSET), "뚫고 지나갈 수 있다: %s" % shape.name)
		var inside: Rect2 = _room.camera_bounds
		for cell: Vector2i in _flood(_room.spawn_point).keys():
			if not inside.has_point(Vector2(cell) * STEP):
				fail_test("방 밖으로 나갈 수 있다: %s %s" % [room_name, Vector2(cell) * STEP])
				break
		await _close()


## 가구(Props)는 의사와 앞뒤가 맞게 그려진다: 기준선이 발 닿는 자리이고, 가구 뒤에 서면 가려진다.
func test_furniture_is_sorted_with_the_doctor() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		var props: Node2D = _room.get_node("Props")
		assert_true(_room.y_sort_enabled and props.y_sort_enabled, "앞뒤 정렬이 꺼져 있다: %s" % room_name)
		for prop: Sprite2D in props.get_children():
			var bottom: float = prop.position.y + (prop.offset.y + prop.texture.get_height()) * prop.scale.y
			assert_almost_eq(bottom, prop.position.y, 6.0, "기준선이 그림 아래와 어긋난다: %s" % prop.name)
			var front: Vector2 = Vector2(prop.position.x + prop.texture.get_width() * prop.scale.x * 0.5, prop.position.y)
			assert_false(_is_free(front - Vector2(0, 8)), "가구 밑동으로 들어갈 수 있다: %s" % prop.name)
		await _close()


func test_room_fills_the_screen_and_tint_covers_it() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		assert_eq(_room.follow_zoom, 1.6)
		assert_true(_room.camera_bounds.size.x >= VIEW.x and _room.camera_bounds.size.y >= VIEW.y, "방이 화면보다 작다: %s" % room_name)
		var background: Sprite2D = _room.get_node("Background")
		var drawn := Rect2(background.position, background.texture.get_size() * background.scale)
		assert_true(_room.camera_bounds.encloses(drawn), "배경이 카메라 범위를 넘는다: %s" % room_name)
		var tint: ColorRect = _room.get_node("Tint")
		assert_eq(Rect2(tint.position, tint.size), _room.camera_bounds)
		assert_eq(tint.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq(tint.color.a, 0.0)
		assert_gt(tint.z_index, 0)
		await _close()


## 실제 의사를 세워 걸어 보면 문 앞에서 그 문이 잡힌다.
func test_doctor_standing_at_a_door_focuses_it() -> void:
	for room_name: String in ROOMS.keys():
		await _open(room_name)
		var player: Node2D = PLAYER_SCENE.instantiate()
		_room.add_child(player)
		_room.set_player(player)
		for door: String in ROOMS[room_name][2]:
			player.global_position = _room.arrival(door)
			await wait_physics_frames(3)
			await wait_process_frames(2)
			assert_not_null(_room.focus(), "문 앞에 섰는데 아무것도 잡히지 않는다: %s" % door)
			if _room.focus() != null:
				assert_eq(_room.focus().id, door)
		await _close()


# ── 도우미 ────────────────────────────────────────────────────────────

func _is_free(at: Vector2) -> bool:
	var shape := CircleShape2D.new()
	shape.radius = PLAYER_RADIUS
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, at + PLAYER_BODY_OFFSET)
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


func _reaches(reached: Dictionary, target: Interactable) -> bool:
	for cell: Vector2i in reached.keys():
		if _in_reach(target, Vector2(cell) * STEP):
			return true
	return false


## at 에 선 의사가 이 지점의 조사 범위에 닿는지.
func _in_reach(target: Interactable, at: Vector2) -> bool:
	var shape: CollisionShape2D = target.get_node("Shape")
	var radius: float = (shape.shape as CircleShape2D).radius
	return shape.global_position.distance_to(at + PLAYER_BODY_OFFSET) < radius + PLAYER_RADIUS
