extends Control
class_name KeypadPanel
## 비밀번호 입력 창(4화 지하 연구실 문). 숫자 네 자리를 누르고 확인하면 code 와 견준다.
##
## MinigameHost 처럼 CanvasLayer 에 붙이면 스스로 나타나고, 닫힐 때 finished 로 결과를 알린다.
##   맞음 → {"solved": true} · 닫기(버튼 · ESC · 패드 B) → {"solved": false}. 틀리면 지워지고 다시 누른다.
## 조작: 마우스 · 숫자 키(숫자판 포함) · 방향키/WASD/스틱으로 고르고 진행 입력으로 누르기 · 백스페이스로 지우기.

signal finished(result: Dictionary)

const DIGITS: int = 4
const EMPTY: String = "_"
const FADE_TIME: float = 0.25
const OPEN_HOLD: float = 1.0
const WRONG_HOLD: float = 0.7
const MESSAGE_HOLD: float = 1.8
const SHAKE: float = 14.0
const MOVES: Dictionary = {
	"move_left": SIDE_LEFT, "move_right": SIDE_RIGHT, "move_up": SIDE_TOP, "move_down": SIDE_BOTTOM,
}
const COLOR_DIGIT: Color = Color(0.72, 0.92, 0.66)
const COLOR_IDLE: Color = Color(0.478, 0.706, 0.49, 0.45)
const COLOR_BAD: Color = Color(0.894, 0.42, 0.42)
const COLOR_GOOD: Color = Color(0.612, 0.827, 0.573)
const LED_LOCKED: Color = Color(0.82, 0.28, 0.25)
const LED_OPEN: Color = Color(0.45, 0.95, 0.5)

## 맞춰야 하는 숫자.
@export var code: String = "0726"

@onready var _device: Panel = $Device
@onready var _led: Panel = $Device/Led
@onready var _digit_labels: Array[Label] = [
	$Device/Screen/Digits/Digit0, $Device/Screen/Digits/Digit1, $Device/Screen/Digits/Digit2, $Device/Screen/Digits/Digit3,
]
@onready var _dot: Label = $Device/Screen/Digits/Dot
@onready var _keys: GridContainer = $Device/Keys
@onready var _erase_button: Button = $Device/Keys/KeyErase
@onready var _enter_button: Button = $Device/Keys/KeyEnter
@onready var _message: Label = $Message
@onready var _close_button: Button = $CloseButton

var _typed: String = ""
## 틀린 숫자를 보여 주며 흔들리는 동안은 입력을 받지 않는다.
var _busy: bool = false
## 닫히는 중이다. 두 번 닫히지 않게 한다.
var _closing: bool = false
var _led_style: StyleBoxFlat = null
var _last_focus: Control = null
var _message_tween: Tween = null
var _fade: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_led_style = _led.get_theme_stylebox(&"panel").duplicate() as StyleBoxFlat
	_led.add_theme_stylebox_override(&"panel", _led_style)
	_set_led(LED_LOCKED)
	_message.text = ""
	for key: Node in _keys.get_children():
		var button := key as Button
		if button == null or button == _erase_button or button == _enter_button:
			continue
		button.pressed.connect(press_digit.bind(button.text))
	_erase_button.pressed.connect(erase)
	_enter_button.pressed.connect(submit)
	_close_button.pressed.connect(cancel)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	_render()

	modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, FADE_TIME)
	($Device/Keys/Key5 as Button).grab_focus()


## 일시정지 메뉴가 닫히면 고르던 버튼으로 돌아온다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED and is_node_ready() and not _closing:
		_restore_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("ui_cancel"):
		cancel()
	elif event is InputEventKey and (event as InputEventKey).pressed and _type_key(event as InputEventKey):
		pass
	elif not _move_focus(event):
		return
	get_viewport().set_input_as_handled()


func typed() -> String:
	return _typed


func press_digit(digit: String) -> void:
	if _busy or _closing or _typed.length() >= DIGITS:
		return
	AudioManager.play_sfx(&"keypad")
	_typed += digit
	_render()
	if _typed.length() == DIGITS:
		_enter_button.grab_focus()


func erase() -> void:
	if _busy or _closing or _typed.is_empty():
		return
	AudioManager.play_move()
	_typed = _typed.left(-1)
	_render()


func submit() -> void:
	if _busy or _closing:
		return
	if _typed.length() < DIGITS:
		AudioManager.play_move()
		_say("PANEL_KEYPAD_SHORT", COLOR_IDLE.lightened(0.4), MESSAGE_HOLD)
		return
	if _typed == code:
		_open()
	else:
		_reject()


## 개발자용 건너뛰기(DevSkip): 맞는 번호를 누른 것으로 한다.
func dev_skip() -> void:
	if _busy or _closing:
		return
	_typed = code
	_render()
	_open()


func cancel() -> void:
	if _closing:
		return
	AudioManager.play_select()
	_close(false)


## 숫자 키와 백스페이스. 처리했으면 true.
func _type_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_BACKSPACE or event.physical_keycode == KEY_BACKSPACE:
		erase()
		return true
	var digit: int = _digit_of(event)
	if digit < 0:
		return false
	if not event.echo:
		press_digit(str(digit))
		# 숫자 키로 치는 동안에는 확인 버튼을 골라 두어 스페이스 · 엔터로 바로 확인할 수 있게 한다.
		if not _busy and not _closing:
			_enter_button.grab_focus()
	return true


static func _digit_of(event: InputEventKey) -> int:
	for pressed_key: int in [event.keycode, event.physical_keycode]:
		if pressed_key >= KEY_0 and pressed_key <= KEY_9:
			return pressed_key - KEY_0
		if pressed_key >= KEY_KP_0 and pressed_key <= KEY_KP_9:
			return pressed_key - KEY_KP_0
	return -1


## 이동 입력으로 버튼을 고른다. 처리했으면 true. 고른 버튼을 누르는 것은 Button 이 알아서 한다(ui_accept).
func _move_focus(event: InputEvent) -> bool:
	for action: String in MOVES.keys():
		if not event.is_action_pressed(action, true):
			continue
		if event is InputEventJoypadMotion and not Input.is_action_just_pressed(action):
			return true
		_restore_focus()
		var current: Control = get_viewport().gui_get_focus_owner()
		var next: Control = current.find_valid_focus_neighbor(MOVES[action]) if current != null else null
		if next != null and is_ancestor_of(next):
			next.grab_focus()
			AudioManager.play_move()
		return true
	return false


func _restore_focus() -> void:
	var current: Control = get_viewport().gui_get_focus_owner()
	if current != null and is_ancestor_of(current):
		return
	var target: Control = _last_focus if is_instance_valid(_last_focus) else _enter_button
	target.grab_focus()


func _on_focus_changed(control: Control) -> void:
	if is_ancestor_of(control):
		_last_focus = control


func _open() -> void:
	_closing = true
	_disable_buttons()
	AudioManager.play_sfx(&"unlock")
	_set_led(LED_OPEN)
	_tint_screen(LED_OPEN)
	_say("PANEL_KEYPAD_OPEN", COLOR_GOOD, 0.0)
	await get_tree().create_timer(OPEN_HOLD, false).timeout
	_close(true)


func _reject() -> void:
	_busy = true
	AudioManager.play_sfx(&"buzz")
	_tint_screen(COLOR_BAD)
	_say("PANEL_KEYPAD_WRONG", COLOR_BAD, MESSAGE_HOLD)
	var home: float = _device.position.x
	var shake := create_tween()
	for i: int in 6:
		var side: float = SHAKE * (1.0 - float(i) / 6.0) * (1.0 if i % 2 == 0 else -1.0)
		shake.tween_property(_device, "position:x", home + side, 0.05)
	shake.tween_property(_device, "position:x", home, 0.05)
	await get_tree().create_timer(WRONG_HOLD, false).timeout
	if _closing:
		return
	_busy = false
	_typed = ""
	_render()


func _close(solved: bool) -> void:
	_closing = true
	_disable_buttons()
	_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	await _fade.finished
	finished.emit({"solved": solved})


func _disable_buttons() -> void:
	for key: Node in _keys.get_children():
		if key is Button:
			(key as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_close_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var current: Control = get_viewport().gui_get_focus_owner()
	if current != null and is_ancestor_of(current):
		current.release_focus()


func _render() -> void:
	for i: int in DIGITS:
		var filled: bool = i < _typed.length()
		_digit_labels[i].text = _typed[i] if filled else EMPTY
		_digit_labels[i].add_theme_color_override("font_color", COLOR_DIGIT if filled else COLOR_IDLE)
	_dot.add_theme_color_override("font_color", COLOR_DIGIT if _typed.length() >= 2 else COLOR_IDLE)


func _tint_screen(color: Color) -> void:
	for label: Label in _digit_labels:
		label.add_theme_color_override("font_color", color)
	_dot.add_theme_color_override("font_color", color)


func _set_led(color: Color) -> void:
	_led_style.bg_color = color
	_led_style.shadow_color = Color(color, 0.55)


## hold 가 0 이면 닫힐 때까지 남겨 둔다. 문구는 키로 넣어 언어를 바꾸면 저절로 바뀐다.
func _say(key: String, color: Color, hold: float) -> void:
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	_message.text = key
	_message.add_theme_color_override("font_color", color)
	_message.modulate.a = 1.0
	if hold <= 0.0:
		return
	_message_tween = create_tween()
	_message_tween.tween_interval(hold)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.3)
