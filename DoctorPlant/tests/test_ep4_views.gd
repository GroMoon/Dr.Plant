extends GutTest
## 4화 전면 연출 두 개(안젤리카 이미지컷 · 재개 영상)가 뜨고, 영상이 정해진 때에 끝나는지 확인한다.
## 보이는 모습은 화면으로 확인해야 하므로 여기서는 크기 · 시간 · 신호 · 동선만 본다.

const SICK_PATH: String = "res://scenes/ch1/angelica_sick_view.tscn"
const REOPENING_PATH: String = "res://scenes/ch1/reopening_view.tscn"
const LOBBY_PATH: String = "res://scenes/field/room_lobby.tscn"
const Reopening: GDScript = preload("res://scripts/ch1/reopening_view.gd")

var _layer: CanvasLayer


func before_each() -> void:
	_layer = CanvasLayer.new()
	add_child_autofree(_layer)


func after_each() -> void:
	Input.action_release("advance")
	AudioManager.stop_all_ambience()


func _open(path: String, speed: float = 1.0) -> Control:
	var view: Control = (load(path) as PackedScene).instantiate()
	if "speed" in view:
		view.set("speed", speed)
	_layer.add_child(view)
	return view


func test_views_cover_the_screen_without_blocking_input() -> void:
	for path: String in [SICK_PATH, REOPENING_PATH]:
		var view: Control = _open(path)
		await wait_process_frames(2)
		assert_eq(view.size, view.get_viewport_rect().size, "%s 가 화면을 다 덮지 않는다." % path)
		assert_eq(view.mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s 가 입력을 가로챈다." % path)
		view.free()


func test_sick_view_stays_until_closed_and_marks_spread() -> void:
	var view: Control = _open(SICK_PATH)
	assert_false(view.has_signal("played"), "이미지컷은 대본이 닫을 때까지 떠 있어야 한다.")
	var before: float = view.call("spread")
	assert_gt(before, 0.4, "뜨자마자 나빠진 상태가 보여야 한다.")
	view.call("_process", 10.0)
	assert_gt(float(view.call("spread")), before, "시간이 지나도 병든 자국이 번지지 않는다.")
	assert_true(view.visible)


func test_reopening_is_twelve_to_sixteen_seconds() -> void:
	assert_between(Reopening.LENGTH, 12.0, 16.0)
	for sound: Dictionary in Reopening.SOUNDS:
		assert_true(AudioManager._sfx_table.has(sound["id"]), "영상에 쓰는 효과음이 없다: %s" % sound["id"])


## 여덟 배로 빨리 돌려 처음부터 끝까지 그려 본다(그리다가 오류가 나면 GUT 가 실패로 친다).
func test_reopening_ends_once() -> void:
	var view: Control = _open(REOPENING_PATH, 8.0)
	watch_signals(view)
	await wait_for_signal(view.get("played"), 5.0)
	await wait_seconds(0.2)
	assert_signal_emit_count(view, "played", 1, "played 는 한 번만 나야 한다.")
	assert_eq((view.get_node("Dark") as ColorRect).color.a, 1.0, "끝난 뒤에는 검은 화면으로 남아야 한다.")


func test_holding_advance_skips() -> void:
	var view: Control = _open(REOPENING_PATH)
	watch_signals(view)
	await wait_process_frames(2)
	Input.action_press("advance")
	await wait_for_signal(view.get("played"), 4.0)
	assert_signal_emit_count(view, "played", 1, "진행 입력을 누르고 있어도 건너뛰지 않는다.")
	assert_lt(float(view.get("_time")), Reopening.LENGTH * 0.5)


func test_advance_held_from_before_does_not_skip() -> void:
	Input.action_press("advance")
	var view: Control = _open(REOPENING_PATH)
	watch_signals(view)
	await wait_seconds(Reopening.SKIP_HOLD + 0.3)
	assert_lt(float(view.get("_skip_from")), 0.0, "대사를 넘기던 입력이 그대로 건너뛰기가 되면 안 된다.")
	assert_signal_not_emitted(view, "played")


func test_lobby_shows_only_nurses_and_patients() -> void:
	var view: Control = _open(REOPENING_PATH)
	for figure: Node in view.get_node("Lobby/Npcs").get_children():
		assert_eq((figure as CanvasItem).visible, Reopening.LOBBY_NURSES.has(String(figure.name)), "재개 영상에 나오면 안 되는 인물: %s" % figure.name)
	assert_eq(view.get_node("Lobby/Walkers").get_child_count(), Reopening.PATIENTS.size())


## 환자들이 의자 · 탁자 · 화분을 뚫고 걷지 않는다. 방 씬의 벽 모양과 견준다. 벤치 인물은 도착하면 벤치에 앉는다.
func test_patients_walk_around_furniture() -> void:
	var room: Node = (load(LOBBY_PATH) as PackedScene).instantiate()
	add_child_autofree(room)
	var blocks: Dictionary = {}
	for shape: Node in room.get_node("Walls").get_children():
		if shape is CollisionShape2D and (shape as CollisionShape2D).shape is RectangleShape2D and not String(shape.name).begins_with("Wall") and shape.name != &"EntranceDoor":
			var box: Vector2 = ((shape as CollisionShape2D).shape as RectangleShape2D).size
			blocks[String(shape.name)] = Rect2((shape as CollisionShape2D).position - box * 0.5, box)
	assert_gt(blocks.size(), 5, "방 씬에서 가구를 읽지 못했다.")
	for index: int in Reopening.PATIENTS.size():
		var patient: Dictionary = Reopening.PATIENTS[index]
		var hit: String = ""
		var at: float = 0.0
		while at < Reopening.LENGTH - Reopening.LOBBY_AT and hit.is_empty():
			var state: Dictionary = Reopening.patient_state(index, at)
			if patient.has("bench") and float(state["arrived"]) >= 0.0:
				break
			for block_name: String in blocks:
				if float(state["alpha"]) > 0.0 and (blocks[block_name] as Rect2).has_point(state["position"]):
					hit = "%s (%.1f초, %s)" % [block_name, at, state["position"]]
			at += 0.05
		assert_eq(hit, "", "%s 이(가) 가구를 뚫고 걷는다: %s" % [patient["sheet"], hit])
		if patient.has("bench"):
			var last: Dictionary = Reopening.patient_state(index, Reopening.LENGTH - Reopening.LOBBY_AT)
			assert_eq(last["pose"], "sit", "%s 이(가) 벤치 앞에 서 있다." % patient["sheet"])
			var seat: String = ""
			for block_name: String in blocks:
				if block_name.begins_with("Bench") and (blocks[block_name] as Rect2).grow(1.0).has_point(last["position"]):
					seat = block_name
			assert_ne(seat, "", "%s 이(가) 벤치가 아닌 곳에 앉는다: %s" % [patient["sheet"], last["position"]])
