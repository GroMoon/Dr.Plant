extends Control
## 저장소 4칸 선택 창. 빈 칸은 "새로 시작"으로 보여준다.
## 진행이 있는 칸은 누르면 이어 하고, 옆의 "처음부터"를 누르면 확인을 거쳐 그 칸을 처음부터 다시 시작한다
## (확인 창과 실제 초기화는 타이틀 화면이 맡는다).

signal slot_chosen(slot: int)
signal slot_restart_chosen(slot: int)
signal closed

@onready var _slots_box: VBoxContainer = $Center/Panel/Box/Slots
@onready var _back_button: Button = $Center/Panel/Box/Buttons/BackButton

var _slot_buttons: Array[Button] = []
var _restart_buttons: Array[Button] = []
var _return_focus: Control = null


func _ready() -> void:
	_build_slot_buttons()
	_back_button.pressed.connect(_on_back_pressed)
	hide()


func _build_slot_buttons() -> void:
	for slot: int in SaveSystem.SLOT_COUNT:
		var row := HBoxContainer.new()
		row.name = "Slot%dRow" % (slot + 1)
		row.add_theme_constant_override("separation", 10)
		_slots_box.add_child(row)

		var button := Button.new()
		button.name = "Slot%dButton" % (slot + 1)
		button.custom_minimum_size = Vector2(0, 58)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_slot_pressed.bind(slot))
		row.add_child(button)
		_slot_buttons.append(button)

		var restart := Button.new()
		restart.name = "Slot%dRestartButton" % (slot + 1)
		restart.custom_minimum_size = Vector2(140, 58)
		restart.text = "SLOT_RESTART"
		restart.pressed.connect(_on_restart_pressed.bind(slot))
		row.add_child(restart)
		_restart_buttons.append(restart)


func open(return_focus: Control = null) -> void:
	_return_focus = return_focus
	refresh()
	show()
	if not _slot_buttons.is_empty():
		_slot_buttons[0].grab_focus()


func close() -> void:
	if not visible:
		return
	hide()
	if is_instance_valid(_return_focus):
		_return_focus.grab_focus()
	closed.emit()


func refresh() -> void:
	SaveSystem.refresh()
	_update_rows()


## 칸마다 글자를 고치고, 진행이 있는 칸에만 "처음부터"를 보인다.
func _update_rows() -> void:
	for slot: int in _slot_buttons.size():
		_slot_buttons[slot].text = _slot_text(slot)
		_restart_buttons[slot].visible = SaveSystem.has_slot(slot)


func _slot_text(slot: int) -> String:
	var label: String = tr("SLOT_LABEL").format([slot + 1])
	var data: Dictionary = SaveSystem.get_slot_data(slot)
	if data.is_empty():
		return "%s    —    %s" % [label, tr("SLOT_EMPTY")]
	var chapter: String = "%s · %s" % [
		tr("SLOT_CHAPTER").format([int(data.get("chapter", 1))]),
		tr("SLOT_EPISODE").format([int(data.get("episode", 1))]),
	]
	var playtime: String = tr("SLOT_PLAYTIME").format([SaveSystem.format_playtime(float(data.get("playtime", 0.0)))])
	return "%s    %s    %s    %s" % [label, chapter, playtime, String(data.get("saved_at", ""))]


func _on_slot_pressed(slot: int) -> void:
	AudioManager.play_select()
	slot_chosen.emit(slot)


func _on_restart_pressed(slot: int) -> void:
	AudioManager.play_select()
	slot_restart_chosen.emit(slot)


func _on_back_pressed() -> void:
	AudioManager.play_select()
	close()
