extends GutTest
## 걸어서 드나드는 문(EpisodePlayer.DOORS). 문 하나가 빠지면 그 방에 갇히므로, 방 · 문 · 도착 자리가 모두 맞물리는지 본다.

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")

var _rooms: Dictionary = {}


func before_all() -> void:
	for room_id: String in EPISODE_PLAYER.ROOMS:
		_rooms[room_id] = (load(EPISODE_PLAYER.ROOMS[room_id]) as PackedScene).instantiate()


func after_all() -> void:
	for room: FieldRoom in _rooms.values():
		room.free()
	_rooms.clear()


## 문이 있는 방. 문 id 는 방마다 다르므로 하나만 나온다.
func _room_of(door_id: String) -> String:
	for room_id: String in _rooms:
		if (_rooms[room_id] as FieldRoom).find_interactable(door_id) != null:
			return room_id
	return ""


func test_every_door_exists_and_has_a_label() -> void:
	for door_id: String in EPISODE_PLAYER.DOORS:
		var room_id: String = _room_of(door_id)
		assert_ne(room_id, "", "어느 방에도 없는 문: %s" % door_id)
		if room_id.is_empty():
			continue
		var door: Interactable = (_rooms[room_id] as FieldRoom).find_interactable(door_id)
		assert_ne(door.label(), door.label_key, "문 이름이 번역 표에 없다: %s" % door.label_key)


## 문으로 나가면 건너편 문 앞에 서고, 그 문으로 되돌아오면 처음 방의 그 문 앞에 선다.
func test_doors_lead_back() -> void:
	for door_id: String in EPISODE_PLAYER.DOORS:
		var link: Array = EPISODE_PLAYER.DOORS[door_id]
		var back: Array = EPISODE_PLAYER.DOORS.get(link[1], [])
		assert_eq(back, [_room_of(door_id), door_id], "%s 로 나가면 돌아올 수 없다." % door_id)


func test_arrival_spots_are_set() -> void:
	for link: Array in EPISODE_PLAYER.DOORS.values():
		var room: FieldRoom = _rooms[link[0]]
		assert_not_null(room.get_node_or_null(NodePath("Arrivals/%s" % link[1])), "도착 자리가 없다: %s/%s" % link)


## 도착한 자리가 벽이나 가구 안이면 움직일 수 없다. 들어온 문으로 곧장 되돌아갈 수도 있어야 한다.
## 방은 모두 같은 좌표를 쓰므로 하나씩만 세워 놓고 본다.
func test_arrival_spots_are_free_and_reach_the_door() -> void:
	for link: Array in EPISODE_PLAYER.DOORS.values():
		var room: FieldRoom = (load(EPISODE_PLAYER.ROOMS[link[0]]) as PackedScene).instantiate()
		add_child(room)
		var door: Interactable = room.find_interactable(link[1])
		door.enabled = true
		var player: CharacterBody2D = PLAYER_SCENE.instantiate()
		room.add_child(player)
		room.set_player(player)
		player.global_position = room.arrival(link[1])
		await wait_physics_frames(3)
		await wait_process_frames(2)
		assert_false(player.test_move(player.global_transform, Vector2.ZERO), "%s/%s 도착 자리가 막혀 있다." % link)
		# 문 쪽으로 곧장 몇 걸음 걸으면 문에 손이 닿는다.
		var spot: Node2D = door.get_node("Shape")
		for step: int in 30:
			if room.focus() == door:
				break
			player.move_and_collide((spot.global_position - player.global_position).limit_length(4.0))
			await wait_physics_frames(2)
		assert_eq(room.focus(), door, "%s/%s 도착 자리에서 문으로 갈 수 없다." % link)
		room.free()
