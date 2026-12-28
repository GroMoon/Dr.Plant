extends GutTest
## 진료실에서 마우스로 누른 물건이 조사되는지. 화 씬의 카메라 배율이 걸린 화면 좌표로 실제 마우스 입력을 넣는다.

const EPISODE_SCENE: PackedScene = preload("res://scenes/ch1/ep1.tscn")
## 진료가 끝난 뒤 의사가 서 있는 책상 앞. 컴퓨터에만 손이 닿는다(해바라기 단추가 켜지면 둘 다).
const DESK: Vector2 = Vector2(536.0, 248.0)
## 어느 물건에도 손이 닿지 않는 바닥.
const FAR_FLOOR: Vector2 = Vector2(850.0, 440.0)
## 배경 그림에서 물건이 그려진 자리(방 안 좌표). 가운데와 가장자리 안쪽.
const PICTURES: Dictionary = {
	"frame_a": [Vector2(723, 101), Vector2(702, 79), Vector2(745, 124)],
	"frame_b": [Vector2(799, 115), Vector2(775, 88), Vector2(823, 142)],
	"scheduler": [Vector2(871, 96), Vector2(852, 77), Vector2(885, 150)],
	"computer": [Vector2(516, 292), Vector2(482, 280), Vector2(530, 321)],
	"sun_button": [Vector2(497, 105), Vector2(376, 66), Vector2(609, 139)],
}

var _episode: EpisodePlayer
var _room: FieldRoom
var _picked: Array[String] = []
var _gut_layer: CanvasLayer


## GUT 의 로그 창이 화면 오른쪽 위를 덮어 클릭을 가로채므로 그동안 숨긴다.
func before_all() -> void:
	_gut_layer = get_tree().root.find_child("GutLayer", true, false) as CanvasLayer
	if _gut_layer != null:
		_gut_layer.hide()


func after_all() -> void:
	if _gut_layer != null:
		_gut_layer.show()


func before_each() -> void:
	_picked.clear()
	_episode = EPISODE_SCENE.instantiate()
	# 대본을 처음부터 돌리지 않고 필요한 구간만 만든다.
	_episode.dialogue = null
	add_child_autofree(_episode)
	assert_push_error("실행할 대본이 지정되지 않았다.")
	# 조사 대사가 없는 대본이라 조사하자마자 필드가 다시 열린다. 그래서 한 번 누른 것이 두 번 실행되면 바로 드러난다.
	_episode.dialogue = DialogueResource.new()
	await _episode.room("clinic")
	_room = _episode._room
	_room.interaction_requested.connect(func(target: Interactable) -> void: _picked.append(target.id))


func after_each() -> void:
	StoryState.reset()
	AudioManager.stop_all_ambience()


## 의사를 그 자리에 세우고 필드 구간을 시작한다. exit_id 는 대본의 stage.field 와 같다.
func _start(at: Vector2, exit_id: String = EpisodePlayer.CALL_NEXT_EXIT) -> void:
	_episode.enable("sun_button", exit_id == "sun_button")
	_episode.player_at(at)
	_episode.field("EP1_HINT_CLINIC", exit_id)
	await _settle()


## 걸어온 것처럼 자리를 옮긴다.
func _stand(at: Vector2) -> void:
	_episode.player_at(at)
	await _settle()


func _settle() -> void:
	await wait_physics_frames(3)
	await wait_process_frames(2)
	# 카메라가 의사를 따라잡은 뒤의 좌표로 누른다.
	_episode._camera.global_position = _episode._player.global_position
	_episode._camera.force_update_scroll()
	await wait_process_frames(2)


func _focus_id() -> String:
	return _room.focus().id if _room.focus() != null else ""


## 방 안 좌표 at 이 보이는 화면 자리를 마우스로 한 번 누르고 뗀다.
func _click(at: Vector2) -> void:
	var on_screen: Vector2 = get_viewport().get_screen_transform() * _room.get_global_transform_with_canvas() * at
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		event.pressed = down
		event.position = on_screen
		event.global_position = on_screen
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	# Area2D 의 input_event 는 다음 물리 프레임에 온다. 거기서 한 번 더 실행되지 않는지도 함께 본다.
	await wait_physics_frames(3)


func _press_space() -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_SPACE
		event.physical_keycode = KEY_SPACE
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await wait_physics_frames(3)


func test_clicking_a_frame_from_the_desk_opens_the_frame() -> void:
	await _start(DESK)
	assert_eq(_focus_id(), "computer")
	assert_ne(_episode._camera.zoom, Vector2.ONE, "카메라 배율이 걸리지 않은 채로 확인하고 있다.")
	await _click(PICTURES["frame_a"][0])
	assert_eq(_picked, ["frame_a"] as Array[String])


func test_every_picture_answers_from_near_and_far(params: Array = use_parameters([
	["frame_a", DESK], ["frame_b", DESK], ["scheduler", DESK], ["computer", DESK],
	["frame_a", FAR_FLOOR], ["frame_b", FAR_FLOOR], ["scheduler", FAR_FLOOR], ["computer", FAR_FLOOR],
	["sun_button", DESK], ["sun_button", FAR_FLOOR],
])) -> void:
	var id: String = params[0]
	await _start(params[1], "sun_button" if id == "sun_button" else EpisodePlayer.CALL_NEXT_EXIT)
	assert_eq(_focus_id().is_empty(), params[1] == FAR_FLOOR, "확인하려는 자리가 아니다.")
	for at: Vector2 in PICTURES[id]:
		_picked.clear()
		# 해바라기 단추는 누르면 구간이 끝나므로 다시 시작한다.
		if not _episode._field_active:
			await _start(params[1], "sun_button")
		await _click(at)
		assert_eq(_picked, [id] as Array[String], "%s 을(를) %s 에서 눌렀다." % [id, at])


func test_space_uses_the_focused_point_even_with_the_mouse_elsewhere() -> void:
	await _start(DESK)
	await _press_space()
	assert_eq(_picked, ["computer"] as Array[String])


func test_empty_floor_click_is_unchanged() -> void:
	await _start(DESK)
	await _click(Vector2(640, 440))
	assert_eq(_picked, ["computer"] as Array[String], "앞에 선 물건이 조사되지 않는다.")
	_picked.clear()
	await _stand(FAR_FLOOR)
	await _click(Vector2(800, 440))
	assert_eq(_picked, [] as Array[String], "닿는 물건이 없는데 무언가 조사됐다.")


func test_sunbathing_step_prefers_the_sun_button() -> void:
	await _start(DESK, "sun_button")
	for y: float in [200.0, 215.0, 230.0, 245.0]:
		await _stand(Vector2(515, y))
		assert_eq(_focus_id(), "sun_button", "y %d 에서 다른 물건이 잡힌다." % y)
	assert_string_contains((_episode.get_node("Ui/InteractPrompt") as Label).text, tr("EP1_OBJ_SUN_BUTTON"))
	await _press_space()
	assert_eq(_picked, ["sun_button"] as Array[String])


func test_computer_picture_still_works_during_sunbathing() -> void:
	await _start(DESK, "sun_button")
	await _click(PICTURES["computer"][0])
	assert_eq(_picked, ["computer"] as Array[String])


## 목표 지점이 없는 구간에서는 전처럼 가까운 쪽이 잡힌다.
func test_without_a_goal_the_nearest_point_is_focused() -> void:
	await _start(DESK)
	_episode.enable("sun_button", true)
	await _stand(Vector2(515, 245))
	assert_eq(_focus_id(), "computer")
	await _stand(Vector2(497, 190))
	assert_eq(_focus_id(), "sun_button")


func test_disabled_or_busy_points_ignore_clicks() -> void:
	_episode.dialogue = load("res://dialogue/ch1/ep1.dialogue")
	await _start(FAR_FLOOR)
	await _click(PICTURES["sun_button"][0])
	assert_eq(_picked, [] as Array[String], "꺼진 지점이 조사됐다.")
	# 액자를 조사하면 대사가 뜬다. 대사 중에 다른 물건을 눌러도 대사만 넘어간다.
	await _click(PICTURES["frame_a"][0])
	assert_eq(_picked, ["frame_a"] as Array[String])
	assert_false(_episode._field_active)
	await _click(PICTURES["scheduler"][0])
	assert_eq(_picked, ["frame_a"] as Array[String], "대사 중에 다른 물건이 조사됐다.")


func test_open_panel_blocks_clicks() -> void:
	await _start(FAR_FLOOR)
	_episode._enable_field(false)
	_episode.panel("keypad")
	await wait_process_frames(2)
	await _click(PICTURES["frame_a"][0])
	assert_eq(_picked, [] as Array[String], "창이 열렸는데 물건이 조사됐다.")
	await wait_seconds(KeypadPanel.FADE_TIME + 0.1)
	(_episode._minigame as KeypadPanel).cancel()
	await wait_seconds(KeypadPanel.FADE_TIME + 0.2)


## 그림을 눌러 멀리서 조사하는 것은 물건만이다. 방을 옮기는 문에는 클릭 영역을 두지 않는다.
func test_doors_have_no_click_area() -> void:
	for room_id: String in EpisodePlayer.ROOMS:
		var room: FieldRoom = (load(EpisodePlayer.ROOMS[room_id]) as PackedScene).instantiate()
		for target: Interactable in room.interactables():
			if EpisodePlayer.DOORS.has(target.id):
				assert_false(target.has_click_area(), "문을 멀리서 눌러 지나갈 수 있다: %s" % target.id)
		room.free()
