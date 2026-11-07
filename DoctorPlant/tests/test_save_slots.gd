extends GutTest
## 저장소 창의 "처음부터": 진행이 있는 칸에만 보이고, 누르면 타이틀 화면이 정말 할지 묻는다.
## 실제 저장 파일을 지우지 않도록 SaveSystem 캐시만 바꿔 보고, 확인 창에서는 "아니오"까지만 누른다.

const SLOT_MENU: PackedScene = preload("res://scenes/save_slot_menu.tscn")
const TITLE_SCREEN: PackedScene = preload("res://scenes/title_screen.tscn")
const USED_SLOT: Dictionary = {"chapter": 1, "episode": 2, "playtime": 125.0, "saved_at": "2026-11-07 20:00:00"}

var _saved_cache: Dictionary = {}


func before_each() -> void:
	_saved_cache = SaveSystem._cache.duplicate(true)
	SaveSystem._cache[0] = USED_SLOT.duplicate(true)
	SaveSystem._cache[1] = {}


func after_each() -> void:
	SaveSystem._cache = _saved_cache


func test_restart_button_only_on_used_slots() -> void:
	var menu: Control = SLOT_MENU.instantiate()
	add_child_autofree(menu)
	menu.call("_update_rows")
	var restart_buttons: Array = menu.get("_restart_buttons")
	assert_eq(restart_buttons.size(), SaveSystem.SLOT_COUNT)
	assert_true((restart_buttons[0] as Button).visible, "진행이 있는 칸에 처음부터가 없다.")
	assert_false((restart_buttons[1] as Button).visible, "빈 칸에 처음부터가 보인다.")


func test_restart_button_asks_with_slot_number() -> void:
	var menu: Control = SLOT_MENU.instantiate()
	add_child_autofree(menu)
	menu.call("_update_rows")
	watch_signals(menu)
	(menu.get("_restart_buttons")[0] as Button).pressed.emit()
	assert_signal_emitted_with_parameters(menu, "slot_restart_chosen", [0])
	assert_signal_not_emitted(menu, "slot_chosen", "처음부터를 눌렀는데 이어 하기가 됐다.")


## 타이틀 화면: 처음부터를 고르면 확인 창이 뜨고, "아니오"면 저장소를 그대로 둔다.
func test_title_confirms_before_restart() -> void:
	var title: Control = TITLE_SCREEN.instantiate()
	add_child_autofree(title)
	var slot_menu: Control = title.get_node("SaveSlotMenu")
	var popup: Control = title.get_node("ConfirmPopup")
	slot_menu.show()
	slot_menu.emit_signal("slot_restart_chosen", 0)
	assert_true(popup.visible, "처음부터를 골랐는데 확인 창이 안 떴다.")
	var message: String = (popup.get_node("Center/Panel/Box/Message") as Label).text
	assert_string_contains(message, "1")
	(popup.get_node("Center/Panel/Box/Buttons/NoButton") as Button).pressed.emit()
	assert_false(popup.visible)
	assert_true(slot_menu.visible, "아니오를 눌렀는데 저장소 창이 닫혔다.")
	assert_eq(SaveSystem.get_slot_data(0), USED_SLOT, "아니오를 눌렀는데 저장소가 바뀌었다.")
	assert_false((title.get("_on_confirmed_action") as Callable).is_valid(), "취소했는데 처음부터 동작이 남아 있다.")
