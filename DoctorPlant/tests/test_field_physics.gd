extends GutTest
## 필드 이동 · 충돌: 플레이어는 화면 프레임마다 움직이고, 보이는 인물은 뚫고 지나갈 수 없다.

const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/field/room_lobby.tscn")


func after_each() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)


func _spawn_player(at: Vector2) -> FieldPlayer:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	add_child_autofree(player)
	player.global_position = at
	player.controllable = true
	return player


func test_visible_people_block_and_hidden_people_do_not() -> void:
	var room: FieldRoom = LOBBY_SCENE.instantiate()
	add_child_autofree(room)
	await wait_physics_frames(2)
	var walker: PlantFigure = room.get_node("Crowd/DoorWait")
	var gria: PlantFigure = room.get_node("Npcs/Gria")
	assert_true(walker.is_blocking(), "대기실 행인을 뚫고 지나갈 수 있다.")
	gria.visible = false
	await wait_physics_frames(2)
	assert_false(gria.is_blocking(), "숨어 있는 그리아에 부딪힌다.")
	gria.visible = true
	await wait_physics_frames(2)
	assert_true(gria.is_blocking(), "보이게 된 그리아를 뚫고 지나갈 수 있다.")


func test_player_placeholder_has_no_body() -> void:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	add_child_autofree(player)
	assert_null(player.get_node("Placeholder").get_node_or_null("Body"), "플레이어 도형 대체가 플레이어와 부딪힌다.")


func test_player_moves_every_frame_and_turns_quickly() -> void:
	var player := _spawn_player(Vector2(0, 0))
	Input.action_press("move_right")
	await wait_seconds(0.4)
	assert_almost_eq(player.velocity.x, FieldPlayer.SPEED, 1.0, "최고 속도에 닿지 못했다.")
	assert_gt(player.global_position.x, 50.0)
	# 반대로 틀면 멈추는 힘까지 더해 빨리 돌아선다 (예전에는 0.2초 걸렸다).
	Input.action_release("move_right")
	Input.action_press("move_left")
	await wait_seconds(0.12)
	assert_lt(player.velocity.x, 0.0, "반대 방향으로 돌아서는 데 너무 오래 걸린다.")
	Input.action_release("move_left")
	await wait_seconds(0.2)
	assert_eq(player.velocity, Vector2.ZERO, "손을 떼도 멈추지 않는다.")


func test_player_stops_at_a_person() -> void:
	var person := PlantFigure.new()
	person.sprite_sheet = load("res://assets/characters/sprite/npc_fern.png")
	add_child_autofree(person)
	person.global_position = Vector2(120, 0)
	var player := _spawn_player(Vector2(0, 0))
	await wait_physics_frames(2)
	Input.action_press("move_right")
	await wait_seconds(0.8)
	var gap: float = person.global_position.x - player.global_position.x
	assert_lt(player.global_position.x, 120.0, "사람을 뚫고 지나갔다.")
	assert_almost_eq(gap, 16.0 + PlantFigure.BODY_RADIUS, 2.0, "사람 앞에서 멈추는 거리가 이상하다.")


## 조사 지점 앞에 서면 의사 머리 위에 "!" 말풍선이 뜬다(임시 표시). 노란 화살표는 쓰지 않는다.
func test_interact_icon_shows_over_player() -> void:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	add_child_autofree(player)
	var icon: InteractIcon = player.get_node("InteractIcon")
	assert_false(icon.is_shown(), "처음부터 말풍선이 떠 있다.")
	player.set_interact_hint(true)
	assert_true(icon.is_shown())
	assert_true(icon.visible)
	player.set_interact_hint(false)
	assert_false(icon.is_shown())
	for scene_path: String in ["res://scenes/field/room_lobby.tscn", "res://scenes/field/room_clinic.tscn"]:
		var room: FieldRoom = load(scene_path).instantiate()
		for target: Interactable in room.interactables():
			assert_null(target.get_node_or_null("Marker"), "노란 화살표가 남아 있다: %s" % target.id)
		room.free()


## 두 지점에 모두 손이 닿는 자리에서 한쪽을 마우스로 직접 누르면, 더 가까운 쪽이 아니라 누른 쪽이 조사된다.
## 닿지 않는 문이나 빈 바닥을 누르면 앞에 선 지점이 조사된다. 물건 그림을 누르는 것은 test_clinic_clicks.gd 가 본다.
func test_clicked_point_wins_over_the_nearer_one() -> void:
	var room: FieldRoom = load("res://scenes/field/room_clinic.tscn").instantiate()
	add_child_autofree(room)
	await wait_physics_frames(2)
	var pair: Array[Interactable] = [room.find_interactable("computer"), room.find_interactable("sun_button")]
	var far: Interactable = room.find_interactable("clinic_exit")
	for target: Interactable in room.interactables():
		target.enabled = pair.has(target) or target == far
	var stand: Vector2 = Vector2.INF
	for at: Vector2 in _walkable_from(room, room.spawn_point):
		var gaps: Array = pair.map(func(target: Interactable) -> float:
			var shape := target.get_node("Shape") as CollisionShape2D
			return (at + Vector2(0, -4)).distance_to(shape.global_position) - (shape.shape as CircleShape2D).radius - 16.0
		)
		if maxf(gaps[0], gaps[1]) < -4.0:
			stand = at
			break
	assert_true(stand.is_finite(), "두 지점에 함께 닿는 자리가 없다.")
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	room.add_child(player)
	room.set_player(player)
	player.global_position = stand
	await wait_physics_frames(3)
	await wait_process_frames(2)
	var near: Interactable = room.focus()
	assert_has(pair, near)
	var other: Interactable = pair[1 - pair.find(near)]
	var picked: Array[Interactable] = []
	room.interaction_requested.connect(func(target: Interactable) -> void: picked.append(target))
	for clicked_at: Vector2 in [Vector2.INF, other.position, far.position, Vector2(-500, -500)]:
		assert_true(room.try_interact(clicked_at))
	assert_eq(picked, [near, other, near, near] as Array[Interactable])


## 대기실에서는 발이 더 아래에 있는 쪽이 앞에 그려진다. 의사가 벤치 사람 뒤로 지나가고, 접수대는 간호사 앞 · 손님 뒤다.
func test_lobby_draws_by_foot_position() -> void:
	var room: FieldRoom = load("res://scenes/field/room_lobby.tscn").instantiate()
	add_child_autofree(room)
	for path: String in [".", "Crowd", "Npcs", "Interactables"]:
		assert_true((room.get_node(path) as Node2D).y_sort_enabled, "앞뒤 정렬이 꺼져 있다: %s" % path)
	var counter: float = (room.get_node("CounterFront") as Node2D).position.y
	for nurse: String in ["Gria", "Angelica"]:
		assert_lt((room.get_node("Npcs/%s" % nurse) as Node2D).position.y, counter, "접수대가 간호사를 가리지 않는다.")
	assert_gt(room.find_interactable("phone").position.y, counter, "전화기가 접수대에 가려진다.")
	for figure: Node2D in room.get_node("Crowd").get_children():
		assert_gt(figure.position.y, counter, "접수대 앞 손님이 접수대에 가려진다: %s" % figure.name)
	assert_gt(room.spawn_point.y, counter)


## 배경 그림을 바꾸거나 가구 충돌을 고쳐도, 등장 위치에서 모든 조사 지점까지 걸어갈 수 있어야 한다.
func test_every_interactable_is_reachable() -> void:
	for scene_path: String in ["res://scenes/field/room_lobby.tscn", "res://scenes/field/room_clinic.tscn"]:
		var room: FieldRoom = load(scene_path).instantiate()
		add_child_autofree(room)
		await wait_physics_frames(2)
		var reached: Array[Vector2] = _walkable_from(room, room.spawn_point)
		for target: Interactable in room.interactables():
			var shape := target.get_node("Shape") as CollisionShape2D
			var radius: float = (shape.shape as CircleShape2D).radius
			var nearest: float = INF
			for at: Vector2 in reached:
				nearest = minf(nearest, (at + Vector2(0, -4)).distance_to(shape.global_position))
			# 의사 몸(반지름 16)이 조사 범위에 닿으면 조사할 수 있다. 스치기만 해도 되는 자리는 빼려고 4 를 남긴다.
			assert_lt(nearest, radius + 12.0, "%s: 걸어가서 조사할 수 없다 — %s" % [scene_path.get_file(), target.id])
		room.queue_free()
		await wait_physics_frames(2)


## 의사 몸 크기로 걸어서 갈 수 있는 자리들. 로비 통로 여유가 7~8px 인 곳이 있어 격자를 그보다 촘촘히 둔다.
func _walkable_from(room: FieldRoom, from: Vector2) -> Array[Vector2]:
	const STEP: float = 6.0
	var body := CircleShape2D.new()
	body.radius = 16.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body
	var space: PhysicsDirectSpaceState2D = room.get_world_2d().direct_space_state
	var seen: Dictionary = {Vector2i.ZERO: true}
	var frontier: Array[Vector2i] = [Vector2i.ZERO]
	var found: Array[Vector2] = []
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		var at: Vector2 = from + Vector2(cell) * STEP
		query.transform = Transform2D(0.0, at + Vector2(0, -4))
		if not space.intersect_shape(query, 1).is_empty():
			continue
		found.append(at)
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not seen.has(cell + side):
				seen[cell + side] = true
				frontier.append(cell + side)
	return found
