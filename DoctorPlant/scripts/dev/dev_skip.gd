extends CanvasLayer
class_name DevSkip
## 개발자용 건너뛰기. 지금 하는 단계(약 고르기 · 조합 · 계량 · 진찰 · 비밀번호)를 맞힌 것으로 끝낸다.
##
## 쓰는 법: 건너뛸 수 있을 때 화면 왼쪽 아래에 뜨는 버튼을 누르거나 F9.
## 에디터에서 실행했을 때와 디버그 내보내기에서만 쓸 수 있다. 출시 빌드(release)에는 만들어지지 않는다.
## 무엇을 건너뛸지는 EpisodePlayer 가 정한다: 열린 창은 그 창의 dev_skip(), 필드에서는 대본의 inspect_dev_skip 구간.

signal requested

const KEY: Key = KEY_F9
## 필드에서 건너뛸 때 조사한 것으로 치는 지점 id. 대본의 inspect_dev_skip 구간이 실행된다.
const POINT_ID: String = "dev_skip"
## 미니게임 · 조작 창(MinigameLayer 15) 위, 일시정지 메뉴 아래.
const LAYER: int = 16
## 1920×1080 화면에서 버튼 자리(왼쪽 아래). 안내 문구 · 대사창 · 창들과 겹치지 않는 곳이다.
const MARGIN: Vector2 = Vector2(32.0, 32.0)

## 필드에서 조사 지점 대신 넘기는 자리표. 방에는 없다.
var point: Interactable = null

var _button: Button = null


static func is_available() -> bool:
	return OS.is_debug_build()


func _init() -> void:
	name = "DevSkip"
	layer = LAYER
	point = Interactable.new()
	point.id = POINT_ID
	add_child(point)
	_button = Button.new()
	_button.name = "Button"
	_button.text = "DEV_SKIP"
	_button.theme = preload("res://assets/theme/menu_theme.tres")
	# 스페이스 · 방향키는 게임 조작에 쓰이므로 포커스를 받지 않는다.
	_button.focus_mode = Control.FOCUS_NONE
	_button.add_theme_font_size_override("font_size", 20)
	_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_button.offset_left = MARGIN.x
	_button.offset_bottom = -MARGIN.y
	_button.pressed.connect(requested.emit)
	add_child(_button)
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not (event as InputEventKey).pressed or event.is_echo():
		return
	if (event as InputEventKey).keycode == KEY or (event as InputEventKey).physical_keycode == KEY:
		get_viewport().set_input_as_handled()
		requested.emit()
