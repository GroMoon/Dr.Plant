extends Node2D
class_name FieldRoom
## 필드(맵) 한 칸. 배경·충돌·조사 지점을 들고 있고,
## 플레이어가 어느 조사 지점 앞에 서 있는지 알려준다.

## 지금 조사할 수 있는 지점이 바뀌었을 때(없으면 null).
signal focus_changed(target: Interactable)
## 조사 지점이 실제로 선택되었을 때.
signal interaction_requested(target: Interactable)

## 인물(NPC)을 모아 두는 노드 이름. Npcs 는 대본이 켜고 끄는 인물, Crowd 는 배경 인물.
const FIGURE_HOLDERS: Array[String] = ["Npcs", "Crowd"]
## 마우스로 누른 자리가 물건에서 이만큼 안쪽이면 그 물건을 직접 누른 것으로 본다(월드 픽셀).
const CLICK_RADIUS: float = 60.0

## 카메라가 벗어나지 않을 범위.
@export var camera_bounds: Rect2 = Rect2(0.0, 0.0, 960.0, 640.0)
## 플레이어 등장 위치.
@export var spawn_point: Vector2 = Vector2(480.0, 420.0)
## 카메라가 플레이어를 따라다닐 때의 확대. 넓은 바깥 맵은 실내보다 작게 둔다.
@export var follow_zoom: float = 1.6

var _player: Node2D = null
var _nearby: Array[Interactable] = []
var _focus: Interactable = null
## 지금 필드 구간의 목표 지점 id. 손이 닿으면 더 가까운 지점보다 먼저 잡는다.
var _goal_id: String = ""
## 방 씬만 따로 실행(에디터 F6)했을 때 붙이는 카메라. 게임에서는 EpisodePlayer 가 카메라를 맡는다.
var _solo_camera: Camera2D = null


func _ready() -> void:
	for target: Interactable in interactables():
		target.body_entered.connect(_on_body_entered.bind(target))
		target.body_exited.connect(_on_body_exited.bind(target))
		target.interacted.connect(_on_interacted)
		target.set_highlight(false)
	if get_parent() == get_tree().root:
		_start_solo()


## 방 씬만 따로 실행했을 때(에디터 F6) 의사와 카메라를 붙여 바로 걸어 다닐 수 있게 한다.
## 게임에서는 EpisodePlayer 가 방을 자기 밑에 붙이므로 이 경로를 타지 않는다.
## 카메라 추적 빠르기는 EpisodePlayer.CAMERA_FOLLOW_SPEED 와 같게 맞췄다.
func _start_solo() -> void:
	var player: Node2D = (load("res://scenes/field/field_player.tscn") as PackedScene).instantiate()
	add_child(player)
	set_player(player)
	player.set("controllable", true)
	set_input_enabled(true)
	_solo_camera = Camera2D.new()
	_solo_camera.zoom = Vector2(follow_zoom, follow_zoom)
	_solo_camera.limit_left = int(camera_bounds.position.x)
	_solo_camera.limit_top = int(camera_bounds.position.y)
	_solo_camera.limit_right = int(camera_bounds.end.x)
	_solo_camera.limit_bottom = int(camera_bounds.end.y)
	add_child(_solo_camera)
	_solo_camera.global_position = player.global_position
	_solo_camera.make_current()


func interactables() -> Array[Interactable]:
	var found: Array[Interactable] = []
	var holder: Node = get_node_or_null("Interactables")
	for child: Node in (holder if holder != null else self).get_children():
		if child is Interactable:
			found.append(child)
	return found


## 방 안의 인물(Npcs·Crowd 아래 노드). 말풍선 혼잣말 대상이다.
func figures() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for holder_name: String in FIGURE_HOLDERS:
		var holder: Node = get_node_or_null(holder_name)
		if holder == null:
			continue
		for child: Node in holder.get_children():
			if child is Node2D:
				found.append(child)
	return found


func find_interactable(id: String) -> Interactable:
	for target: Interactable in interactables():
		if target.id == id:
			return target
	return null


## 문으로 들어왔을 때 서는 자리. Arrivals 아래의 Marker2D 이름은 이 방에서 그 문의 조사 지점 id 와 같다.
## 자리가 없으면 등장 위치(spawn_point)를 돌려준다.
func arrival(door_id: String) -> Vector2:
	var marker := get_node_or_null(NodePath("Arrivals/%s" % door_id)) as Node2D
	return marker.position if marker != null else spawn_point


func set_player(player: Node2D) -> void:
	_player = player
	if _player != null:
		_player.global_position = spawn_point


func player() -> Node2D:
	return _player


func focus() -> Interactable:
	return _focus


## 필드 구간의 목표 지점(예: 해바라기 때의 "sun_button")을 정한다. 이 방에 없는 id 나 빈 값이면 가까운 순서대로만 잡는다.
func set_goal(id: String) -> void:
	_goal_id = id
	_update_focus()


## 대사 중에는 조사 지점의 마우스 클릭까지 막는다.
func set_input_enabled(active: bool) -> void:
	for target: Interactable in interactables():
		target.input_pickable = active


## 진행 입력이 들어왔을 때 호출. 무언가를 조사했으면 true.
## 마우스로 물건 그림을 눌렀으면(clicked_at) 손이 닿지 않아도 그 물건을, 그 밖에는 앞에 선 지점을 조사한다.
## 그림 자리가 없는 지점은 닿는 것 가운데 누른 쪽을 더 가까운 쪽보다 먼저 고른다.
func try_interact(clicked_at: Vector2 = Vector2.INF) -> bool:
	var picture: Interactable = _picture_at(clicked_at) if clicked_at.is_finite() else null
	if picture != null:
		picture.trigger()
		return true
	if _focus == null:
		return false
	var clicked: Interactable = _nearby_at(clicked_at) if clicked_at.is_finite() else null
	(clicked if clicked != null else _focus).trigger()
	return true


## 누른 자리(방 안 좌표)에 그려진 물건. 없거나 꺼져 있으면 null.
func _picture_at(at: Vector2) -> Interactable:
	for target: Interactable in interactables():
		if target.enabled and target.is_picture_at(at):
			return target
	return null


## 지금 닿는 지점 가운데 누른 자리(방 안 좌표)에 있는 물건. 여럿이면 가장 가까운 것, 없으면 null.
## 그림 자리(click_area)가 있는 물건은 그 자리로만 가리므로(_picture_at) 여기서는 뺀다.
func _nearby_at(at: Vector2) -> Interactable:
	var found: Interactable = null
	var best: float = CLICK_RADIUS
	for target: Interactable in _nearby:
		var distance: float = target.position.distance_to(at)
		if target.enabled and not target.has_click_area() and distance <= best:
			best = distance
			found = target
	return found


func _process(delta: float) -> void:
	_update_focus()
	if _solo_camera != null and _player != null:
		var weight: float = 1.0 - exp(-8.0 * delta)
		_solo_camera.global_position = _solo_camera.global_position.lerp(_player.global_position, weight)


func _update_focus() -> void:
	var next: Interactable = null
	if _player != null:
		var best: float = INF
		for target: Interactable in _nearby:
			if not target.enabled:
				continue
			if not _goal_id.is_empty() and target.id == _goal_id:
				next = target
				break
			var distance: float = target.global_position.distance_to(_player.global_position)
			if distance < best:
				best = distance
				next = target
	if next == _focus:
		return
	if _focus != null:
		_focus.set_highlight(false)
	_focus = next
	if _focus != null:
		_focus.set_highlight(true)
		AudioManager.play_move()
	focus_changed.emit(_focus)


func _on_body_entered(body: Node, target: Interactable) -> void:
	if body != _player or _nearby.has(target):
		return
	_nearby.append(target)


func _on_body_exited(body: Node, target: Interactable) -> void:
	if body != _player:
		return
	_nearby.erase(target)


func _on_interacted(target: Interactable) -> void:
	interaction_requested.emit(target)
