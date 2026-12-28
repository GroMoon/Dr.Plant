extends Control
class_name ChoiceBox
## 선택지 창. 버튼으로 만들기 때문에 클릭·키보드·게임패드가 모두 그대로 동작한다.
## Dialogue Manager 의 선택지 줄을 받아, 그 줄의 본문을 질문으로, 응답들을 버튼으로 띄운다.
## 조건([if ... /])을 통과하지 못한 응답은 보여주지 않는다.

signal chosen(response: DialogueResponse)

@onready var _dim: ColorRect = $Dim
@onready var _prompt: Label = $Center/Panel/Rows/Prompt
@onready var _buttons_box: VBoxContainer = $Center/Panel/Rows/Buttons

var _line: DialogueLine = null
var _show_prompt: bool = true
var _responses: Array[DialogueResponse] = []
var _buttons: Array[Button] = []
## 고르던 선택지의 번호. 일시정지 메뉴를 닫았을 때 이 자리로 돌아온다.
var _focused: int = 0


func _ready() -> void:
	GameSettings.settings_changed.connect(_on_settings_changed)
	hide()


## 일시정지 메뉴는 포커스를 가져간 뒤 돌려주지 않는다. 되찾지 않으면 키보드 · 패드로는 아무것도 고를 수 없다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED and is_node_ready() and visible:
		_restore_focus.call_deferred()


## 줄의 본문이 비거나 show_prompt 가 false 면(인물이 대사창에서 이미 물었을 때) 질문 줄을 숨긴다.
func open(line: DialogueLine, show_prompt: bool = true) -> void:
	_line = line
	_show_prompt = show_prompt
	# 인물이 물은 경우 아래 대사창이 어두워지지 않도록 배경 어둡게 하기를 끈다.
	_dim.visible = show_prompt
	_clear_buttons()
	for response: DialogueResponse in line.responses:
		if response.is_allowed:
			_responses.append(response)
	for i: int in _responses.size():
		var button := Button.new()
		button.name = "Option%dButton" % i
		button.custom_minimum_size = Vector2(420, 52)
		button.pressed.connect(_on_option_pressed.bind(i))
		button.focus_entered.connect(_on_option_focused.bind(i))
		_buttons_box.add_child(button)
		_buttons.append(button)
	_render()
	show()
	_focused = 0
	_restore_focus()


func close() -> void:
	_clear_buttons()
	_line = null
	hide()


func _render() -> void:
	_prompt.visible = _show_prompt and not _line.text.is_empty()
	_prompt.text = _line.text
	for i: int in _buttons.size():
		_buttons[i].text = _responses[i].text


func _clear_buttons() -> void:
	for button: Button in _buttons:
		_buttons_box.remove_child(button)
		button.queue_free()
	_buttons.clear()
	_responses.clear()


func _restore_focus() -> void:
	if visible and _focused < _buttons.size():
		_buttons[_focused].grab_focus()


func _on_option_focused(index: int) -> void:
	_focused = index


func _on_option_pressed(index: int) -> void:
	# 마우스를 누른 채 스페이스로 고르면, 창을 숨길 때 누르고 있던 버튼이 한 번 더 눌린다.
	if not visible:
		return
	AudioManager.play_select()
	hide()
	chosen.emit(_responses[index])


func _on_settings_changed() -> void:
	# 언어를 바꾸면 질문과 버튼도 새 언어로 다시 쓴다.
	if not visible or _line == null:
		return
	_line.text = Localization.retranslate(_line.static_id, _line.text)
	for response: DialogueResponse in _responses:
		response.text = Localization.retranslate(response.static_id, response.text)
	_render()
