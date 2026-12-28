extends GutTest
## 4화 화면 UI: 비밀번호 창(KeypadPanel) · 조합 창(MixingPanel) · 소지품 줄(InventoryBar).

const KEYPAD_SCENE: PackedScene = preload("res://scenes/ui/keypad_panel.tscn")
const MIXING_SCENE: PackedScene = preload("res://scenes/ui/mixing_panel.tscn")
const BAR_SCENE: PackedScene = preload("res://scenes/ui/inventory_bar.tscn")
const PAUSE_SCENE: PackedScene = preload("res://scenes/pause_menu.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/field/field_player.tscn")
const LINES: Script = preload("res://scripts/ui/panel_lines.gd")
## 게임 화면(project.godot 의 viewport 크기)과, 그 안에서 대사창 · 조사 안내 문구가 차지하는 자리.
const SCREEN: Vector2 = Vector2(1920.0, 1080.0)
const DIALOGUE_AREA: Rect2 = Rect2(96.0, 792.0, 1728.0, 224.0)
const PROMPT_AREA: Rect2 = Rect2(600.0, 952.0, 720.0, 48.0)
const KEPT: Array[String] = ["larimar", "realgar", "unakite", "obsidian", "cinnabar"]


func _keypad() -> KeypadPanel:
	var panel: KeypadPanel = KEYPAD_SCENE.instantiate()
	add_child_autofree(panel)
	watch_signals(panel)
	return panel


func _mixing() -> MixingPanel:
	var panel: MixingPanel = MIXING_SCENE.instantiate()
	panel.bottles = KEPT
	add_child_autofree(panel)
	watch_signals(panel)
	return panel


## 게임과 같은 크기의 화면에 붙인 소지품 줄.
func _bar() -> InventoryBar:
	var screen := Control.new()
	screen.size = SCREEN
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child_autofree(screen)
	var bar: InventoryBar = BAR_SCENE.instantiate()
	screen.add_child(bar)
	return bar


func _type(panel: KeypadPanel, digits: String) -> void:
	for digit: String in digits:
		panel.press_digit(digit)


func _press_key(keycode: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = down
		get_viewport().push_input(event)


# ── 비밀번호 ──────────────────────────────────────────────────────────

func test_right_code_opens() -> void:
	var panel := _keypad()
	_type(panel, "0726")
	panel.submit()
	await wait_for_signal(panel.finished, 3.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"solved": true}])


func test_wrong_code_is_cleared_and_can_be_retried() -> void:
	var panel := _keypad()
	_type(panel, "1234")
	panel.submit()
	panel.press_digit("9")
	assert_eq(panel.typed(), "1234", "틀린 숫자를 보여 주는 동안에는 눌리지 않아야 한다.")
	await wait_seconds(KeypadPanel.WRONG_HOLD + 0.15)
	assert_eq(panel.typed(), "", "틀리면 지워져야 한다.")
	assert_signal_not_emitted(panel, "finished")
	_type(panel, "0726")
	panel.submit()
	await wait_for_signal(panel.finished, 3.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"solved": true}])


func test_keypad_cancel() -> void:
	var panel := _keypad()
	_type(panel, "07")
	panel.cancel()
	panel.cancel()
	await wait_for_signal(panel.finished, 2.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"solved": false}])
	assert_signal_emit_count(panel, "finished", 1)


func test_short_code_does_not_submit() -> void:
	var panel := _keypad()
	_type(panel, "072")
	panel.submit()
	await wait_seconds(0.2)
	assert_eq(panel.typed(), "072", "세 자리만 눌렀으면 그대로 두고 더 받는다.")
	panel.erase()
	assert_eq(panel.typed(), "07")
	assert_signal_not_emitted(panel, "finished")


## 숫자 키로 치고 엔터로 확인 · 방향키로 버튼 고르기 · ESC 로 닫기.
func test_keypad_with_keyboard() -> void:
	var panel := _keypad()
	await wait_process_frames(2)
	for key: Key in [KEY_0, KEY_7, KEY_KP_2, KEY_5]:
		_press_key(key)
	_press_key(KEY_BACKSPACE)
	_press_key(KEY_6)
	assert_eq(panel.typed(), "0726")
	assert_eq(panel.get_viewport().gui_get_focus_owner(), panel.get_node("Device/Keys/KeyEnter"))
	_press_key(KEY_W)
	assert_eq(panel.get_viewport().gui_get_focus_owner(), panel.get_node("Device/Keys/Key9"), "위로 가면 9다.")
	_press_key(KEY_DOWN)
	_press_key(KEY_ENTER)
	await wait_for_signal(panel.finished, 3.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"solved": true}])


## ESC 는 창만 닫는다. 같은 키를 쓰는 일시정지 메뉴가 함께 열리면 안 된다.
## 창을 여기서 free 하지 않는다: watch_signals 로 지켜보던 것을 한 테스트에서 둘 이상 지우면 GUT 이 정리하다 가끔 멈춘다.
func test_escape_closes_the_panel_without_pausing() -> void:
	var pause: Node = PAUSE_SCENE.instantiate()
	add_child_autofree(pause)
	var keypad := _keypad()
	await wait_process_frames(2)
	_press_key(KEY_ESCAPE)
	assert_false(get_tree().paused, "비밀번호 창에서 ESC 를 눌러도 일시정지되지 않는다.")
	await wait_for_signal(keypad.finished, 2.0)
	assert_signal_emitted_with_parameters(keypad, "finished", [{"solved": false}])

	var mixing := _mixing()
	await wait_process_frames(2)
	_press_key(KEY_ESCAPE)
	assert_false(get_tree().paused, "조합 창에서 ESC 를 눌러도 일시정지되지 않는다.")
	await wait_for_signal(mixing.finished, 2.0)
	assert_signal_emitted_with_parameters(mixing, "finished", [{"mixed": false, "picked": []}])

	_press_key(KEY_ESCAPE)
	assert_true(get_tree().paused, "창이 없을 때는 ESC 로 일시정지 메뉴가 열린다.")
	pause.call("close")


## 일시정지 메뉴가 포커스를 가져갔다가 닫히면 고르던 버튼으로 돌아온다.
func test_focus_returns_after_the_pause_menu() -> void:
	var pause: Node = PAUSE_SCENE.instantiate()
	add_child_autofree(pause)
	var panel := _keypad()
	await wait_process_frames(2)
	_press_key(KEY_LEFT)
	pause.call("open")
	pause.call("close")
	await wait_process_frames(2)
	assert_eq(panel.get_viewport().gui_get_focus_owner(), panel.get_node("Device/Keys/Key4"))


# ── 조합 ──────────────────────────────────────────────────────────────

func test_right_mix_makes_define() -> void:
	var panel := _mixing()
	for id: String in ["unakite", "realgar", "larimar"]:
		panel.toggle(id)
	panel.mix()
	await wait_for_signal(panel.finished, 4.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"mixed": true, "picked": ["unakite", "realgar", "larimar"]}])


func test_wrong_mix_empties_the_flask_and_can_be_retried() -> void:
	var panel := _mixing()
	for id: String in ["obsidian", "realgar", "larimar"]:
		panel.toggle(id)
	panel.mix()
	await wait_seconds(MixingPanel.WRONG_HOLD + 0.15)
	assert_eq(panel.picked(), [] as Array[String], "어긋난 조합은 비워져야 한다.")
	assert_signal_not_emitted(panel, "finished")
	panel.toggle("unakite")
	assert_eq(panel.picked(), ["unakite"] as Array[String])


func test_mixing_cancel_and_picking_rules() -> void:
	var panel := _mixing()
	panel.mix()
	panel.toggle("larimar")
	panel.toggle("obsidian")
	panel.toggle("larimar")
	assert_eq(panel.picked(), ["obsidian"] as Array[String], "다시 고르면 빠진다.")
	for id: String in ["larimar", "realgar", "unakite"]:
		panel.toggle(id)
	assert_eq(panel.picked().size(), MixingPanel.PICK_COUNT, "세 개까지만 들어간다.")
	panel.cancel()
	await wait_for_signal(panel.finished, 2.0)
	assert_signal_emitted_with_parameters(panel, "finished", [{"mixed": false, "picked": []}])


## 방향키와 스페이스만으로 세 개를 넣고 [조합한다]까지 누른다.
func test_mixing_with_keyboard() -> void:
	var panel := _mixing()
	await wait_process_frames(2)
	_press_key(KEY_SPACE)
	_press_key(KEY_RIGHT)
	_press_key(KEY_SPACE)
	_press_key(KEY_D)
	_press_key(KEY_SPACE)
	assert_eq(panel.picked(), ["larimar", "realgar", "unakite"] as Array[String])
	assert_true((panel.get_node("Frame/MixButton") as Button).has_focus(), "세 개가 차면 [조합한다]가 골라진다.")
	_press_key(KEY_SPACE)
	await wait_for_signal(panel.finished, 4.0)
	assert_signal_emitted(panel, "finished")


# ── 소지품 줄 ─────────────────────────────────────────────────────────

func test_bar_always_shows_every_slot() -> void:
	var bar := _bar()
	assert_false(bar.visible, "부르기 전에는 보이지 않는다.")
	bar.show_items([])
	assert_true(bar.visible, "비어 있어도 줄은 보인다.")
	assert_eq(bar.cell_count(), Medicine.KEEP_COUNT)
	bar.show_items(["larimar", "mica"])
	assert_eq(bar.items(), ["larimar", "mica"] as Array[String])
	assert_string_contains((bar.get_node("Panel/Rows/Title") as Label).text, "2 / 5")
	bar.show_items(["mica"], 3)
	assert_eq(bar.cell_count(), 3)
	bar.clear()
	assert_false(bar.visible)
	assert_eq(bar.items().size(), 0)


## 필드 위에 떠 있으므로 마우스를 막으면 조사 지점을 누를 수 없다.
func test_bar_lets_the_mouse_through() -> void:
	var bar := _bar()
	bar.show_items(["larimar"])
	var blocking: PackedStringArray = []
	for node: Node in bar.find_children("*", "Control", true, false) + [bar]:
		if (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			blocking.append(String(node.name))
	assert_eq(blocking.size(), 0, "마우스를 막는 노드: %s" % ", ".join(blocking))


## 카메라가 가장 왼쪽일 때 약병이 화면에서 가장 오른쪽에 온다. 그때도 약병 8개를 가리지 않아야 한다.
func test_bar_hides_no_medicine_on_the_shelf() -> void:
	var bar := _bar()
	bar.show_items(KEPT)
	await wait_process_frames(2)
	var area: Rect2 = (bar.get_node("Panel") as Control).get_global_rect()
	var room: FieldRoom = (load("res://scenes/field/room_storage.tscn") as PackedScene).instantiate()
	var zoom: float = room.follow_zoom
	var left: float = room.camera_bounds.position.x
	room.free()
	var half: float = MedicineRack.GLASS.get_width() * MedicineRack.PIXEL * 0.5
	for id: String in Medicine.ids():
		var right_edge: float = (MedicineRack.shelf_position(id).x + half - left) * zoom
		assert_lt(right_edge, area.position.x, "소지품 줄이 %s 병을 가린다." % id)
	assert_false(area.intersects(DIALOGUE_AREA), "대사창과 겹친다.")
	assert_false(area.intersects(PROMPT_AREA), "조사 안내 문구와 겹친다.")
	assert_true(Rect2(Vector2.ZERO, SCREEN).encloses(area), "화면 밖으로 나간다: %s" % area)


## 의사가 줄 뒤로 걸어 들어가면 비쳐 보이고, 나오면 돌아온다.
func test_bar_fades_while_the_doctor_is_behind_it() -> void:
	var player: FieldPlayer = PLAYER_SCENE.instantiate()
	add_child_autofree(player)
	player.global_position = Vector2(1836.0, 400.0)
	var bar := _bar()
	bar.show_items(KEPT)
	var panel: Control = bar.get_node("Panel")
	await wait_seconds(0.4)
	assert_almost_eq(panel.modulate.a, InventoryBar.BEHIND_ALPHA, 0.01)
	player.global_position = Vector2(900.0, 400.0)
	await wait_seconds(0.4)
	assert_almost_eq(panel.modulate.a, 1.0, 0.01)

	# 방을 옮기며 의사가 새로 만들어져도 알아본다.
	player.free()
	var next: FieldPlayer = PLAYER_SCENE.instantiate()
	add_child_autofree(next)
	next.global_position = Vector2(1836.0, 400.0)
	await wait_seconds(InventoryBar.FIND_INTERVAL + 0.4)
	assert_almost_eq(panel.modulate.a, InventoryBar.BEHIND_ALPHA, 0.01)


# ── 개발자용 건너뛰기 (DevSkip) ───────────────────────────────────────

func test_dev_skip_solves_the_panels() -> void:
	var keypad := _keypad()
	keypad.press_digit("9")
	keypad.dev_skip()
	await wait_for_signal(keypad.finished, 4.0)
	assert_signal_emitted_with_parameters(keypad, "finished", [{"solved": true}])
	var mixing := _mixing()
	mixing.toggle("obsidian")
	mixing.dev_skip()
	await wait_for_signal(mixing.finished, 5.0)
	var result: Dictionary = get_signal_parameters(mixing, "finished")[0]
	assert_true(bool(result["mixed"]))
	assert_true(Medicine.is_define(result["picked"]))


# ── 문구 ──────────────────────────────────────────────────────────────

func test_every_text_has_both_languages() -> void:
	var korean: Dictionary = LINES.STRINGS["ko"]
	var english: Dictionary = LINES.STRINGS["en"]
	assert_eq(korean.keys(), english.keys())
	for table: Dictionary in [korean, english]:
		for key: String in table.keys():
			assert_ne(String(table[key]).strip_edges(), "", key)
	for path: String in ["keypad_panel", "mixing_panel", "inventory_bar"]:
		var regex := RegEx.create_from_string("PANEL_[A-Z_]+")
		var source: String = FileAccess.get_file_as_string("res://scripts/ui/%s.gd" % path)
		source += FileAccess.get_file_as_string("res://scenes/ui/%s.tscn" % path)
		for found: RegExMatch in regex.search_all(source):
			assert_true(korean.has(found.get_string()), "문구가 없다: %s (%s)" % [found.get_string(), path])
