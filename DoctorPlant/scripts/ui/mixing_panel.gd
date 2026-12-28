extends Control
class_name MixingPanel
## 약 조합 창(4화 약물 보관실 테이블). 놓인 약 가운데 세 개를 골라 플라스크에 넣고 조합한다.
##
## bottles 를 정해 CanvasLayer 에 붙이면 스스로 나타나고, 닫힐 때 finished 로 결과를 알린다(MinigameHost 와 같은 쓰임).
##   치료제 재료를 맞힘 → {"mixed": true, "picked": [...]} · 닫기(버튼 · ESC · 패드 B) → {"mixed": false, "picked": []}
##   다른 조합이면 연기가 피어오르고 플라스크가 비워진다. 몇 번이든 다시 할 수 있다.
## 조작: 마우스 · 방향키/WASD/스틱으로 고르고 진행 입력으로 넣기. 넣은 약을 다시 고르면 빠진다.
## 플라스크 · 약병은 에셋이 없어 도형으로 그린다(약병은 InventoryBar.draw_bottle).

signal finished(result: Dictionary)

const PICK_COUNT: int = 3
const FADE_TIME: float = 0.25
const DONE_HOLD: float = 1.9
const WRONG_HOLD: float = 1.7
const MESSAGE_HOLD: float = 2.2
const DROP_TIME: float = 0.38
const MOVES: Dictionary = {
	"move_left": SIDE_LEFT, "move_right": SIDE_RIGHT, "move_up": SIDE_TOP, "move_down": SIDE_BOTTOM,
}
const CARD_SIZE: Vector2 = Vector2(204.0, 268.0)
const CARD_BOTTLE: Rect2 = Rect2(57.0, 18.0, 90.0, 117.0)
const CARD_NAME_Y: float = 172.0
const CARD_NAME_SIZE: int = 23
const CARD_EFFECT_Y: float = 201.0
const CARD_EFFECT_SIZE: int = 18
const POURED_FILL: float = 0.12

const COLOR_TEXT: Color = Color(0.859, 0.902, 0.831)
const COLOR_DIM: Color = Color(0.859, 0.902, 0.831, 0.72)
const COLOR_BAD: Color = Color(0.894, 0.42, 0.42)
const COLOR_GOOD: Color = Color(0.612, 0.827, 0.573)
const COLOR_WARN: Color = Color(0.937, 0.729, 0.325)
## 조합에 실패했을 때 · 성공했을 때의 플라스크 색.
const COLOR_MUDDY: Color = Color(0.36, 0.33, 0.28)
const COLOR_DEFINE: Color = Color(0.70, 0.97, 0.86)

## ── 플라스크(Board 안 좌표) ──
const FLASK_CENTER_X: float = 576.0
const FLASK_TOP: float = 26.0
const FLASK_NECK_HALF: float = 34.0
const FLASK_NECK_BOTTOM: float = 116.0
## 비스듬한 벽이 시작되는 곳(가운데 기준 오른쪽).
const FLASK_SHOULDER: Vector2 = Vector2(38.0, 132.0)
const FLASK_BOTTOM: float = 316.0
const FLASK_BASE_HALF: float = 138.0
## 바닥 모서리의 반지름과, 벽이 그 원에 매끄럽게 닿는 각도.
const FLASK_CORNER: float = 26.0
const FLASK_CORNER_ANGLE: float = -0.588
## 유리와 액체 사이의 틈.
const LIQUID_GAP: float = 7.0
const FLASK_LIQUID_BOTTOM: float = FLASK_BOTTOM - LIQUID_GAP
## 세 개를 다 넣었을 때 액면 높이.
const FLASK_LIQUID_FULL: float = 168.0
const WAVE_STEPS: int = 20
const CORNER_STEPS: int = 8
const GLOW_STEPS: int = 34
const GLASS_LINE: Color = Color(0.859, 0.902, 0.831, 0.75)

## 테이블에 놓인 약(Medicine 의 id). 트리에 붙이기 전에 정한다.
var bottles: Array[String] = []

@onready var _board: Control = $Frame/Board
@onready var _row: HBoxContainer = $Frame/Bottles
@onready var _mix_button: Button = $Frame/MixButton
@onready var _message: Label = $Message
@onready var _close_button: Button = $CloseButton

var _picked: Array[String] = []
var _cards: Dictionary = {}
## 실패 연기가 피어오르는 동안은 입력을 받지 않는다.
var _busy: bool = false
var _closing: bool = false
var _last_focus: Control = null
var _message_tween: Tween = null
var _fade: Tween = null

## 그림 효과 상태.
var _time: float = 0.0
var _level: float = 0.0
var _color: Color = COLOR_DEFINE
var _wave: float = 0.0
var _glow: float = 0.0
var _glowing: bool = false
var _muddy: bool = false
var _drops: Array[Dictionary] = []
var _bubbles: Array[Dictionary] = []
var _smoke: Array[Dictionary] = []
var _bubble_carry: float = 0.0
var _smoke_left: float = 0.0
var _smoke_carry: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_message.text = ""
	_board.draw.connect(_draw_board)
	for id: String in bottles:
		var card: Button = _make_card(id)
		_cards[id] = card
		_row.add_child(card)
	_mix_button.pressed.connect(mix)
	_close_button.pressed.connect(cancel)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	_render()

	modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, FADE_TIME)
	_restore_focus()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	# 일시정지 메뉴가 닫히면 고르던 버튼으로 돌아온다. 카드 글자는 직접 그리므로 언어를 바꾸면 다시 그린다.
	if what == NOTIFICATION_UNPAUSED and not _closing:
		_restore_focus.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED:
		_render()


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("ui_cancel"):
		cancel()
	elif not _move_focus(event):
		return
	get_viewport().set_input_as_handled()


func picked() -> Array[String]:
	return _picked.duplicate()


## 약을 플라스크에 넣는다. 이미 넣은 약이면 뺀다.
func toggle(id: String) -> void:
	if _busy or _closing or not _cards.has(id):
		return
	if _picked.has(id):
		_picked.erase(id)
		_drops = _drops.filter(func(d: Dictionary) -> bool: return String(d["id"]) != id)
		AudioManager.play_move()
	elif _picked.size() >= PICK_COUNT:
		AudioManager.play_move()
		_say("PANEL_MIX_FULL", COLOR_WARN, MESSAGE_HOLD)
		return
	else:
		_picked.append(id)
		AudioManager.play_sfx(&"bottle")
		_drops.append({"id": id, "from": _card_mouth(id), "t": 0.0})
	_render()
	if _picked.size() == PICK_COUNT:
		_mix_button.grab_focus()


## 플라스크에 든 세 가지를 섞는다.
func mix() -> void:
	if _busy or _closing or _picked.size() != PICK_COUNT:
		return
	if Medicine.is_define(_picked):
		_succeed()
	else:
		_fail()


## 개발자용 건너뛰기(DevSkip): 치료제 재료를 넣고 섞은 것으로 한다.
func dev_skip() -> void:
	if _busy or _closing:
		return
	_picked.clear()
	_drops.clear()
	for id: String in Medicine.DEFINE_RECIPE:
		toggle(id)
	mix()


func cancel() -> void:
	if _closing:
		return
	AudioManager.play_select()
	_close(false)


## 넣은 순서대로 섞인 색. 나중에 넣은 색이 더 짙게 남는다.
static func mixed_color(ids: Array[String]) -> Color:
	if ids.is_empty():
		return COLOR_DEFINE
	var color: Color = Medicine.color_of(ids[0])
	for i: int in range(1, ids.size()):
		color = color.lerp(Medicine.color_of(ids[i]), 0.5)
	return color


func _succeed() -> void:
	_closing = true
	_release_focus()
	_mix_button.hide()
	_glowing = true
	_wave = 1.0
	AudioManager.play_sfx(&"chime")
	_say("PANEL_MIX_DONE", COLOR_GOOD, 0.0)
	await get_tree().create_timer(DONE_HOLD, false).timeout
	_close(true)


func _fail() -> void:
	_busy = true
	_muddy = true
	_wave = 1.0
	_smoke_left = 0.8
	_mix_button.hide()
	AudioManager.play_sfx(&"buzz")
	_say("PANEL_MIX_WRONG", COLOR_BAD, WRONG_HOLD + 0.6)
	await get_tree().create_timer(WRONG_HOLD, false).timeout
	if _closing:
		return
	_busy = false
	_muddy = false
	_picked.clear()
	_render()
	if not _cards.is_empty():
		(_cards[bottles[0]] as Button).grab_focus()


func _close(mixed: bool) -> void:
	_closing = true
	_release_focus()
	_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	await _fade.finished
	var kept: Array[String] = _picked.duplicate() if mixed else ([] as Array[String])
	finished.emit({"mixed": mixed, "picked": kept})


# ── 고르기 ────────────────────────────────────────────────────────────

## 이동 입력으로 카드 · 버튼을 고른다. 고른 것을 누르는 것은 Button 이 알아서 한다(ui_accept).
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
	if current != null and is_ancestor_of(current) and current.is_visible_in_tree():
		return
	if is_instance_valid(_last_focus) and _last_focus.is_visible_in_tree():
		_last_focus.grab_focus()
	elif not bottles.is_empty():
		(_cards[bottles[0]] as Button).grab_focus()
	else:
		_close_button.grab_focus()


func _release_focus() -> void:
	var current: Control = get_viewport().gui_get_focus_owner()
	if current != null and is_ancestor_of(current):
		current.release_focus()


func _on_focus_changed(control: Control) -> void:
	if is_ancestor_of(control):
		_last_focus = control


# ── 약 카드 ───────────────────────────────────────────────────────────

func _make_card(id: String) -> Button:
	var card := Button.new()
	card.name = "Card_%s" % id
	card.custom_minimum_size = CARD_SIZE
	card.pressed.connect(toggle.bind(id))
	card.add_theme_stylebox_override("focus", _mix_button.get_theme_stylebox(&"focus"))

	var picture := Control.new()
	picture.name = "Picture"
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.draw.connect(_draw_card.bind(picture, id))
	card.add_child(picture)
	return card


func _card_style(id: String, state: String) -> StyleBoxFlat:
	var chosen: bool = _picked.has(id)
	var tone: Color = Medicine.color_of(id).lerp(Color.WHITE, 0.15)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.110, 0.153, 0.133)
	if chosen:
		style.bg_color = style.bg_color.lerp(tone, 0.22)
	elif state == "hover":
		style.bg_color = Color(0.169, 0.243, 0.196)
	style.border_color = tone if chosen else Color(0.325, 0.475, 0.361, 0.7)
	style.set_border_width_all(4 if chosen else 2)
	style.set_corner_radius_all(14)
	return style


func _draw_card(picture: Control, id: String) -> void:
	var order: int = _picked.find(id)
	InventoryBar.draw_bottle(picture, id, CARD_BOTTLE, 1.0 if order < 0 else POURED_FILL)
	_draw_card_text(picture, tr(Medicine.name_key(id)), CARD_NAME_Y, &"HeaderLabel", CARD_NAME_SIZE, COLOR_TEXT)
	_draw_card_text(picture, tr(Medicine.effect_key(id)), CARD_EFFECT_Y, &"Label", CARD_EFFECT_SIZE, COLOR_DIM)
	if order < 0:
		return
	# 넣은 순서
	var center := Vector2(CARD_SIZE.x - 28.0, 28.0)
	picture.draw_circle(center, 17.0, Medicine.color_of(id).lerp(Color.WHITE, 0.25))
	_draw_centered(picture, str(order + 1), center, 21, Color(0.08, 0.11, 0.095))


## 카드 폭에 맞춰 가운데 정렬로 적는다. 한글은 자동 줄바꿈이 낱말 중간에서 끊으므로 빈칸에서만 줄을 바꾼다.
func _draw_card_text(picture: Control, text: String, baseline: float, type: StringName, font_size: int, color: Color) -> void:
	var font: Font = get_theme_font(&"font", type)
	var width: float = CARD_SIZE.x - 20.0
	var line: String = ""
	var lines: PackedStringArray = []
	for word: String in text.split(" ", false):
		var longer: String = word if line.is_empty() else "%s %s" % [line, word]
		if not line.is_empty() and font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
			lines.append(line)
			line = word
		else:
			line = longer
	lines.append(line)
	for i: int in lines.size():
		var at := Vector2(10.0, baseline + font.get_height(font_size) * float(i))
		picture.draw_string(font, at, lines[i], HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)


func _render() -> void:
	for id: String in _cards.keys():
		var card: Button = _cards[id]
		for state: String in ["normal", "hover", "pressed"]:
			card.add_theme_stylebox_override(state, _card_style(id, state))
		card.get_node("Picture").queue_redraw()
	var full: bool = _picked.size() == PICK_COUNT
	if not full and _mix_button.has_focus():
		_restore_from_mix_button.call_deferred()
	_mix_button.visible = full and not _busy
	_board.queue_redraw()


## 약을 빼서 [조합한다] 버튼이 사라지면 카드로 돌아간다.
func _restore_from_mix_button() -> void:
	_last_focus = null
	_restore_focus()


## 카드의 병 주둥이 위치(Board 안 좌표). 약이 여기서 플라스크로 날아간다.
func _card_mouth(id: String) -> Vector2:
	var card: Button = _cards[id]
	return card.global_position + CARD_BOTTLE.position + Vector2(CARD_BOTTLE.size.x * 0.5, 0.0) - _board.global_position


# ── 플라스크 ──────────────────────────────────────────────────────────

func _process(delta: float) -> void:
	_time += delta
	_wave = maxf(_wave - delta * 0.8, 0.0)
	_glow = move_toward(_glow, 1.0 if _glowing else 0.0, delta * 1.6)
	for drop: Dictionary in _drops:
		drop["t"] = float(drop["t"]) + delta / DROP_TIME
		if float(drop["t"]) >= 1.0:
			_wave = 1.0
	_drops = _drops.filter(func(d: Dictionary) -> bool: return float(d["t"]) < 1.0)

	# 날아가는 약이 도착한 만큼만 액면이 오른다.
	var landed: int = maxi(_picked.size() - _drops.size(), 0)
	_level = move_toward(_level, float(landed) / float(PICK_COUNT), delta * 1.4)
	# 비워지는 동안에는 있던 색 그대로 빠진다.
	var target: Color = _color
	if _muddy:
		target = COLOR_MUDDY
	elif _glowing:
		target = COLOR_DEFINE
	elif not _picked.is_empty():
		target = mixed_color(_picked.slice(0, maxi(landed, 1)))
	if _level < 0.02:
		_color = target
	else:
		_color = _color.lerp(target, 1.0 - exp(-5.0 * delta))
	_update_bubbles(delta)
	_update_smoke(delta)
	_board.queue_redraw()


func _update_bubbles(delta: float) -> void:
	if _level > 0.05:
		_bubble_carry += delta * (22.0 if _muddy or _glowing else 3.0 + _wave * 14.0)
	while _bubble_carry >= 1.0:
		_bubble_carry -= 1.0
		var half: float = _corner_center().x - 4.0
		_bubbles.append({
			"pos": Vector2(FLASK_CENTER_X + randf_range(-half, half), FLASK_LIQUID_BOTTOM - 4.0),
			"r": randf_range(2.0, 5.0), "speed": randf_range(45.0, 95.0),
		})
	var surface: float = _surface_y()
	for bubble: Dictionary in _bubbles:
		var pos: Vector2 = bubble["pos"]
		pos.y -= float(bubble["speed"]) * delta
		var half: float = maxf(_flask_half(pos.y, LIQUID_GAP) - 6.0, 2.0)
		pos.x = clampf(pos.x, FLASK_CENTER_X - half, FLASK_CENTER_X + half)
		bubble["pos"] = pos
	_bubbles = _bubbles.filter(func(b: Dictionary) -> bool: return (b["pos"] as Vector2).y > surface + 3.0)


func _update_smoke(delta: float) -> void:
	if _smoke_left > 0.0:
		_smoke_left -= delta
		_smoke_carry += delta * 26.0
		while _smoke_carry >= 1.0:
			_smoke_carry -= 1.0
			_smoke.append({
				"pos": Vector2(FLASK_CENTER_X + randf_range(-16.0, 16.0), FLASK_TOP + 4.0),
				"vel": Vector2(randf_range(-30.0, 30.0), randf_range(-105.0, -45.0)),
				"r": randf_range(10.0, 18.0), "t": 0.0,
			})
	for puff: Dictionary in _smoke:
		puff["t"] = float(puff["t"]) + delta / 1.5
		puff["pos"] = (puff["pos"] as Vector2) + (puff["vel"] as Vector2) * delta
		puff["r"] = float(puff["r"]) + 22.0 * delta
	_smoke = _smoke.filter(func(p: Dictionary) -> bool: return float(p["t"]) < 1.0)


func _surface_y() -> float:
	return lerpf(FLASK_LIQUID_BOTTOM, FLASK_LIQUID_FULL, clampf(_level, 0.0, 1.0))


## 높이 y 에서 유리(gap 만큼 안쪽)의 반너비.
func _flask_half(y: float, gap: float = 0.0) -> float:
	if y <= FLASK_SHOULDER.y:
		var t: float = clampf((y - FLASK_NECK_BOTTOM) / (FLASK_SHOULDER.y - FLASK_NECK_BOTTOM), 0.0, 1.0)
		return lerpf(FLASK_NECK_HALF, FLASK_SHOULDER.x, t) - gap
	var corner: Vector2 = _corner_center()
	var r: float = FLASK_CORNER - gap
	var touch: Vector2 = corner + Vector2.from_angle(FLASK_CORNER_ANGLE) * r
	if y <= touch.y:
		return touch.x + (y - touch.y) * -tan(FLASK_CORNER_ANGLE)
	return corner.x + sqrt(maxf(r * r - (y - corner.y) * (y - corner.y), 0.0))


func _corner_center() -> Vector2:
	return Vector2(FLASK_BASE_HALF - FLASK_CORNER, FLASK_BOTTOM - FLASK_CORNER)


func _draw_board() -> void:
	_draw_recipe()
	if _glow > 0.0:
		_draw_glow()
	# 받침 그림자
	_board.draw_set_transform(Vector2(FLASK_CENTER_X, FLASK_BOTTOM + 4.0), 0.0, Vector2(1.0, 0.12))
	_board.draw_circle(Vector2.ZERO, FLASK_BASE_HALF + 14.0, Color(0.0, 0.0, 0.0, 0.35))
	_board.draw_set_transform(Vector2.ZERO)
	var glass: PackedVector2Array = _flask_outline()
	_board.draw_colored_polygon(glass, Color(0.88, 0.95, 0.92, 0.07))
	if _level > 0.01:
		_draw_liquid()
	_draw_flask_lines(glass)
	for drop: Dictionary in _drops:
		_draw_drop(drop)
	for puff: Dictionary in _smoke:
		var fade: float = 1.0 - float(puff["t"])
		_board.draw_circle(puff["pos"], float(puff["r"]), Color(0.72, 0.72, 0.68, 0.34 * fade))


## 왼쪽에 넣은 약과 효과를 순서대로 적는다.
func _draw_recipe() -> void:
	for i: int in PICK_COUNT:
		var center := Vector2(66.0, 78.0 + 92.0 * float(i))
		if i >= _picked.size():
			_board.draw_arc(center, 19.0, 0.0, TAU, 32, Color(0.478, 0.706, 0.49, 0.35), 2.0, true)
			_board.draw_line(center + Vector2(40.0, 0.0), center + Vector2(210.0, 0.0), Color(0.478, 0.706, 0.49, 0.25), 2.0)
			continue
		var id: String = _picked[i]
		_board.draw_circle(center, 19.0, Medicine.color_of(id).lerp(Color.WHITE, 0.2))
		_draw_centered(_board, str(i + 1), center, 22, Color(0.08, 0.11, 0.095))
		var font: Font = get_theme_font(&"font", &"HeaderLabel")
		_board.draw_string(font, center + Vector2(38.0, -4.0), tr(Medicine.name_key(id)), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, COLOR_TEXT)
		_board.draw_string(
			get_theme_font(&"font", &"Label"), center + Vector2(38.0, 24.0), tr(Medicine.effect_key(id)),
			HORIZONTAL_ALIGNMENT_LEFT, 300.0, 18, COLOR_DIM
		)


func _draw_glow() -> void:
	var center := Vector2(FLASK_CENTER_X, 236.0)
	var pulse: float = 1.0 + 0.04 * sin(_time * 5.0)
	for i: int in GLOW_STEPS:
		var r: float = lerpf(240.0, 70.0, float(i) / float(GLOW_STEPS - 1)) * pulse * (0.6 + 0.4 * _glow)
		_board.draw_circle(center, r, Color(COLOR_DEFINE, 0.013 * _glow))
	for i: int in 10:
		var angle: float = TAU * float(i) / 10.0 + _time * 0.35
		var reach: float = 176.0 + 22.0 * sin(_time * 2.1 + float(i) * 1.7)
		var at: Vector2 = center + Vector2(cos(angle) * reach, sin(angle) * reach * 0.8)
		var spark: float = (0.55 + 0.45 * sin(_time * 6.0 + float(i) * 2.3)) * _glow
		var arm: float = 9.0 * spark
		_board.draw_line(at - Vector2(arm, 0.0), at + Vector2(arm, 0.0), Color(1.0, 1.0, 0.92, spark), 2.0)
		_board.draw_line(at - Vector2(0.0, arm), at + Vector2(0.0, arm), Color(1.0, 1.0, 0.92, spark), 2.0)


func _flask_outline() -> PackedVector2Array:
	var right: PackedVector2Array = [
		Vector2(FLASK_NECK_HALF, FLASK_TOP), Vector2(FLASK_NECK_HALF, FLASK_NECK_BOTTOM), FLASK_SHOULDER,
	]
	right.append_array(_corner_arc(FLASK_CORNER, FLASK_CORNER_ANGLE))
	return _mirrored(right)


## 바닥 모서리의 호(위에서 바닥으로).
func _corner_arc(r: float, from: float) -> PackedVector2Array:
	var arc: PackedVector2Array = []
	for i: int in CORNER_STEPS + 1:
		arc.append(_corner_center() + Vector2.from_angle(lerpf(from, PI * 0.5, float(i) / float(CORNER_STEPS))) * r)
	return arc


## 가운데 기준 오른쪽 선을 좌우로 이어 닫힌 윤곽으로 만든다.
func _mirrored(right: PackedVector2Array) -> PackedVector2Array:
	var outline: PackedVector2Array = []
	for point: Vector2 in right:
		outline.append(Vector2(FLASK_CENTER_X + point.x, point.y))
	for i: int in range(right.size() - 1, -1, -1):
		outline.append(Vector2(FLASK_CENTER_X - right[i].x, right[i].y))
	return outline


func _draw_liquid() -> void:
	var points: PackedVector2Array = _liquid_outline(_surface_y(), _wave, _time)
	_board.draw_colored_polygon(points, Color(_color, 0.92))
	_board.draw_polyline(points.slice(0, WAVE_STEPS + 1), _color.lightened(0.45), 3.0, true)
	for bubble: Dictionary in _bubbles:
		_board.draw_arc(bubble["pos"], float(bubble["r"]), 0.0, TAU, 12, Color(1.0, 1.0, 1.0, 0.45), 1.5, true)


## 플라스크 속 액체의 윤곽. 앞의 WAVE_STEPS + 1 개가 출렁이는 액면이고, 나머지는 유리 안쪽을 따라간다.
func _liquid_outline(surface: float, wave: float, time: float) -> PackedVector2Array:
	# 얕을 때 물결이 바닥 아래로 내려가면 다각형이 꼬인다.
	var height: float = minf(1.2 + 5.0 * wave, (FLASK_LIQUID_BOTTOM - surface) * 0.3)
	var top_half: float = _flask_half(surface, LIQUID_GAP)
	var points: PackedVector2Array = []
	for i: int in WAVE_STEPS + 1:
		var t: float = float(i) / float(WAVE_STEPS)
		var edge: float = 1.0 - absf(t * 2.0 - 1.0)
		var sway: float = sin(time * 7.0 + t * 9.0) * height * minf(edge * 4.0, 1.0)
		points.append(Vector2(FLASK_CENTER_X - top_half + top_half * 2.0 * t, surface + sway))
	var r: float = FLASK_CORNER - LIQUID_GAP
	var from: float = asin(clampf((surface - _corner_center().y) / r, -1.0, 1.0))
	var walls: PackedVector2Array = _mirrored(_corner_arc(r, maxf(from, FLASK_CORNER_ANGLE)))
	# 액면이 모서리까지 내려오면 호의 양 끝이 액면의 양 끝과 겹친다.
	points.append_array(walls.slice(1, -1) if from >= FLASK_CORNER_ANGLE else walls)
	return points


func _draw_flask_lines(glass: PackedVector2Array) -> void:
	_board.draw_polyline(glass, GLASS_LINE, 4.0, true)
	# 주둥이
	var lip := Rect2(FLASK_CENTER_X - FLASK_NECK_HALF - 9.0, FLASK_TOP - 8.0, FLASK_NECK_HALF * 2.0 + 18.0, 12.0)
	_board.draw_rect(lip, Color(0.78, 0.84, 0.79, 0.9))
	# 눈금 셋
	for i: int in PICK_COUNT:
		var y: float = lerpf(FLASK_LIQUID_BOTTOM, FLASK_LIQUID_FULL, float(i + 1) / float(PICK_COUNT))
		var x: float = FLASK_CENTER_X + _flask_half(y, 5.0)
		_board.draw_line(Vector2(x - 30.0, y), Vector2(x, y), Color(0.95, 0.98, 0.93, 0.6), 2.0)
	# 빛
	var shine: PackedVector2Array = [
		Vector2(FLASK_CENTER_X - _flask_half(178.0, 20.0), 178.0), Vector2(FLASK_CENTER_X - _flask_half(258.0, 20.0), 258.0),
	]
	_board.draw_line(shine[0], shine[1], Color(1.0, 1.0, 1.0, 0.35), 7.0, true)


func _draw_drop(drop: Dictionary) -> void:
	var t: float = float(drop["t"])
	var from: Vector2 = drop["from"]
	var to := Vector2(FLASK_CENTER_X, FLASK_TOP + 10.0)
	var middle := Vector2(lerpf(from.x, to.x, 0.55), minf(from.y, to.y) - 60.0)
	for i: int in 5:
		var u: float = clampf(t - float(i) * 0.05, 0.0, 1.0)
		var at: Vector2 = from.lerp(middle, u).lerp(middle.lerp(to, u), u)
		_board.draw_circle(at, 11.0 - float(i) * 1.8, Color(Medicine.color_of(String(drop["id"])), 1.0 - float(i) * 0.18))


func _draw_centered(target: CanvasItem, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font: Font = get_theme_font(&"font", &"HeaderLabel")
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline: float = center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	target.draw_string(font, Vector2(center.x - width * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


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
