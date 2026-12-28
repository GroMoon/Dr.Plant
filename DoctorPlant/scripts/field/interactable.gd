extends Area2D
class_name Interactable
## 필드에서 조사할 수 있는 지점. 다가가서 진행 입력(스페이스·클릭·패드 A)을 누르거나
## 마우스로 직접 눌러도 동작한다.
##
## 조사했을 때의 대사·선택지는 에피소드 대본의 "~ inspect_<id>" 구간에 쓴다.

signal interacted(source: Interactable)

## 대본이 구분에 쓰는 이름. 조사 대사는 대본의 inspect_<id> 구간.
@export var id: String = ""
## 화면에 뜨는 이름표 키.
@export var label_key: String = ""
## 꺼진 지점은 화면에서도 사라지고 조사할 수 없다.
@export var enabled: bool = true:
	set(value):
		enabled = value
		visible = value
## 배경 그림에서 이 물건을 마우스로 누를 수 있는 자리(이 노드 기준 좌표). 여기를 누르면 손이 닿지 않아도 조사한다.
## 다가감 판정(Shape)과는 따로다. 방을 옮기는 문에는 두지 않는다(멀리서 눌러 순간이동하게 된다). 비우면 쓰지 않는다.
@export var click_area: Rect2 = Rect2()

var _highlight: bool = false


func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)


func label() -> String:
	return tr(label_key) if not label_key.is_empty() else id


## 플레이어가 다가와 조사할 수 있게 된 지점. 지금은 화면 아래 안내 문구(InteractPrompt)로만 알린다.
## (11-22 노란 화살표 표시를 뺐다. 다른 표시 방식이 정해지면 여기서 켜고 끈다.)
func set_highlight(value: bool) -> void:
	_highlight = value


func has_click_area() -> bool:
	return click_area.has_area()


## 누른 자리(부모 기준 좌표)가 이 물건의 그림 위인지.
func is_picture_at(at: Vector2) -> bool:
	return click_area.has_point(at - position)


func trigger() -> void:
	if not enabled:
		return
	interacted.emit(self)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		trigger()
