extends GutTest
## 선택지 창(ChoiceBox): 일시정지 메뉴를 다녀와도 키보드로 고를 수 있고, 한 번 누르면 한 번만 고르고,
## 설정을 바꿔도 끼워 넣은 값({{변수}})이 그대로 보인다.

const BOX_SCENE: PackedScene = preload("res://scenes/ui/choice_box.tscn")
const PAUSE_SCENE: PackedScene = preload("res://scenes/pause_menu.tscn")

var _box: ChoiceBox
var _dialogue: DialogueResource = preload("res://dialogue/ch1/ep4.dialogue")


func before_each() -> void:
	_box = BOX_SCENE.instantiate()
	add_child_autofree(_box)
	watch_signals(_box)


func after_each() -> void:
	get_tree().paused = false


func _open(cue: String, states: Array = []) -> DialogueLine:
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(_dialogue, cue, states)
	_box.open(line)
	await wait_process_frames(2)
	return line


func _button(index: int) -> Button:
	return _box.get_node("Center/Panel/Rows/Buttons").get_child(index)


func test_focus_returns_after_the_pause_menu() -> void:
	var menu: CanvasLayer = PAUSE_SCENE.instantiate()
	add_child_autofree(menu)
	await _open("open_notes")
	assert_eq(get_viewport().gui_get_focus_owner(), _button(0), "처음에는 첫 번째 선택지를 고르고 있어야 한다.")
	_button(2).grab_focus()
	menu.open()
	assert_ne(get_viewport().gui_get_focus_owner(), _button(2))
	menu.close()
	await wait_process_frames(2)
	assert_eq(get_viewport().gui_get_focus_owner(), _button(2), "메뉴를 닫은 뒤 키보드로 선택지를 고를 수 없다.")


func test_one_press_picks_once() -> void:
	var line: DialogueLine = await _open("open_notes")
	_button(1).pressed.emit()
	# 창이 숨은 뒤 다른 버튼에서 늦게 온 눌림은 고르지 않은 것으로 친다.
	_button(0).pressed.emit()
	assert_signal_emit_count(_box, "chosen", 1)
	assert_eq((get_signal_parameters(_box, "chosen")[0] as DialogueResponse).static_id, line.responses[1].static_id)


func test_changed_settings_keep_filled_in_text() -> void:
	var stage: EpisodePlayer = preload("res://tests/recording_stage.gd").new()
	stage.look_at_medicine("larimar")
	var line: DialogueLine = await _open("look_medicine", [{"stage": stage}])
	var shown: String = line.text
	assert_string_contains(shown, Medicine.shapes("larimar"))
	GameSettings.settings_changed.emit()
	var prompt: Label = _box.get_node("Center/Panel/Rows/Prompt")
	assert_eq(prompt.text, shown, "끼워 넣은 값이 사라졌다.")
	stage.free()
