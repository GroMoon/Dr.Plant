extends Minigame
## 아픈 곳 찾기(청진). 환자 몸 어딘가에 숨은 아픈 곳에서 "웅-쿵쿵" 소리가 난다.
## 청진기를 가까이 댈수록 소리가 커지고 박동이 빨라진다. 가장 크게 들리는 곳에서 진단한다.
## 제한 시간 안에 ROUNDS 곳을 찾으면 끝난다. 틀린 곳을 진단하거나 시간이 다 되면 실수로 센다.
## 시간이 다 되면 그 자리를 잠깐 보여 주고 새 곳에서 다시 찾는다(게임 오버 없음).

const ROUNDS: int = 3
## 곳마다 제한 시간(초). 찾을수록 짧아진다.
const TIME_LIMITS: Array[float] = [12.0, 10.0, 9.0]
## 아픈 곳에서 이 거리 안을 진단하면 맞힌 것으로 본다.
const FIND_RADIUS: float = 46.0
## 이 거리보다 멀면 아주 작게(MIN_GAIN)만 들린다.
const HEAR_RADIUS: float = 430.0
const MIN_GAIN: float = 0.05
const MAX_DB: float = -2.0
## 가까울수록 박동이 빨라진다(재생 속도 배율).
const PITCH_FAR: float = 0.85
const PITCH_NEAR: float = 1.35
## 키보드·패드로 움직이는 청진기 속도.
const SCOPE_SPEED: float = 520.0
const START_POS: Vector2 = Vector2(560.0, 612.0)
## 새 아픈 곳은 직전 곳·청진기에서 이만큼 떨어진 곳에 둔다(곧바로 맞히지 않게).
const SPOT_GAP: float = 180.0
const SCOPE_GAP: float = 160.0
const MISS_COOLDOWN: float = 0.5
const FOUND_PAUSE: float = 0.9
const REVEAL_TIME: float = 1.2
## 소리 루프 한 바퀴 길이(audio_manager.gd 의 _make_throb_loop 와 같다). 잔물결 박자에 쓴다.
const THROB_PERIOD: float = 0.9

## 환자 몸. 아픈 곳은 이 부위들 안에서 고른다(가장자리 SPOT_MARGIN 은 피한다).
const HEAD_CENTER: Vector2 = Vector2(560.0, 178.0)
const HEAD_RADIUS: Vector2 = Vector2(118.0, 98.0)
const TORSO: Rect2 = Rect2(470.0, 282.0, 180.0, 190.0)
const ARMS: Array[Rect2] = [Rect2(398.0, 296.0, 66.0, 150.0), Rect2(656.0, 296.0, 66.0, 150.0)]
const LEGS: Array[Rect2] = [Rect2(500.0, 470.0, 46.0, 122.0), Rect2(574.0, 470.0, 46.0, 122.0)]
const SPOT_MARGIN: float = 18.0

const TIME_BAR: Rect2 = Rect2(80.0, 16.0, 960.0, 14.0)
const SKIN_COLOR: Color = Color(0.45, 0.66, 0.4)
const SKIN_EDGE: Color = Color(0.27, 0.45, 0.25)
const GOWN_COLOR: Color = Color(0.66, 0.8, 0.86)
const GOWN_EDGE: Color = Color(0.42, 0.56, 0.62)
const LEAF_COLOR: Color = Color(0.36, 0.6, 0.3)
const SCOPE_METAL: Color = Color(0.8, 0.83, 0.86)
const SCOPE_DARK: Color = Color(0.2, 0.22, 0.24)

var _found: int = 0
var _spot: Vector2 = Vector2.ZERO
var _scope: Vector2 = START_POS
var _time_left: float = 0.0
var _cooldown: float = 0.0
var _pause: float = 0.0
var _reveal: float = 0.0
var _gain: float = 0.0
var _clock: float = 0.0
var _marks: Array[Vector2] = []
var _sound: AudioStreamPlayer = null
var _gown_style: StyleBoxFlat


func _setup() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_gown_style = StyleBoxFlat.new()
	_gown_style.bg_color = GOWN_COLOR
	_gown_style.set_corner_radius_all(40)
	_gown_style.set_border_width_all(4)
	_gown_style.border_color = GOWN_EDGE
	_gown_style.anti_aliasing = true
	_sound = AudioManager.make_loop_player(&"pain")
	add_child(_sound)
	_spot = _pick_spot(Vector2(-9999.0, -9999.0))
	_time_left = TIME_LIMITS[0]
	_report()


func _on_begin() -> void:
	if _sound.stream != null:
		_sound.play()


## 지금 찾아야 하는 아픈 곳(테스트용).
func spot() -> Vector2:
	return _spot


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_scope = (event as InputEventMouseMotion).position
	elif event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			_scope = click.position
			diagnose()
			accept_event()


## 마우스 클릭은 _gui_input 에서 받으므로 여기서는 키보드·패드 진단만 받는다.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		return
	if event.is_action_pressed("advance"):
		diagnose()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_clock += delta
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		_scope += direction * SCOPE_SPEED * delta
	_scope = _scope.clamp(Vector2.ZERO, BOARD_SIZE)
	_cooldown = maxf(_cooldown - delta, 0.0)

	if active:
		if _pause > 0.0:
			_pause -= delta
			if _pause <= 0.0:
				_next_spot()
		elif _reveal > 0.0:
			_reveal -= delta
			if _reveal <= 0.0:
				_next_spot()
		else:
			_time_left -= delta
			if _time_left <= 0.0:
				_time_out()
	_update_sound(delta)
	queue_redraw()


## 청진기 자리에서 진단한다. 맞히면 true.
func diagnose() -> bool:
	if not active or _pause > 0.0 or _reveal > 0.0 or _cooldown > 0.0:
		return false
	if _scope.distance_to(_spot) > FIND_RADIUS:
		_cooldown = MISS_COOLDOWN
		_mistake("MG_LISTEN_WRONG")
		return false
	_marks.append(_spot)
	_found += 1
	AudioManager.play_select()
	_report()
	if _found >= ROUNDS:
		_complete()
	else:
		_say("MG_LISTEN_FOUND")
		_pause = FOUND_PAUSE
	return true


func _time_out() -> void:
	_mistake("MG_LISTEN_TIMEOUT")
	_reveal = REVEAL_TIME


func _next_spot() -> void:
	_spot = _pick_spot(_spot)
	_time_left = TIME_LIMITS[mini(_found, TIME_LIMITS.size() - 1)]


func _pick_spot(previous: Vector2) -> Vector2:
	var candidate: Vector2 = HEAD_CENTER
	for attempt: int in 120:
		candidate = _random_point_on_body()
		if candidate.distance_to(previous) >= SPOT_GAP and candidate.distance_to(_scope) >= SCOPE_GAP:
			return candidate
	return candidate


## 몸 부위를 넓이에 비례해 고른 뒤 그 안의 한 점.
func _random_point_on_body() -> Vector2:
	var head_area: float = PI * HEAD_RADIUS.x * HEAD_RADIUS.y
	var rects: Array[Rect2] = [TORSO]
	rects.append_array(ARMS)
	rects.append_array(LEGS)
	var total: float = head_area
	for rect: Rect2 in rects:
		total += rect.get_area()
	var pick: float = randf() * total
	if pick < head_area:
		var angle: float = randf() * TAU
		var reach: float = sqrt(randf())
		var radius: Vector2 = HEAD_RADIUS - Vector2(SPOT_MARGIN, SPOT_MARGIN)
		return HEAD_CENTER + Vector2(cos(angle) * radius.x, sin(angle) * radius.y) * reach
	pick -= head_area
	for rect: Rect2 in rects:
		if pick < rect.get_area():
			var inner: Rect2 = rect.grow(-SPOT_MARGIN * 0.6)
			return Vector2(
				randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y)
			)
		pick -= rect.get_area()
	return TORSO.get_center()


## 청진기와 아픈 곳의 거리로 소리 크기(0~1)를 정한다. 가까울수록 가파르게 커진다.
func hearing_gain(at: Vector2) -> float:
	var near: float = clampf(1.0 - at.distance_to(_spot) / HEAR_RADIUS, 0.0, 1.0)
	return MIN_GAIN + (1.0 - MIN_GAIN) * near * near


func _update_sound(delta: float) -> void:
	var target: float = 0.0
	if active and _pause <= 0.0 and _reveal <= 0.0:
		target = hearing_gain(_scope)
	_gain = lerpf(_gain, target, clampf(delta * 10.0, 0.0, 1.0))
	if _sound == null or _sound.stream == null:
		return
	if _gain > 0.01:
		if not _sound.playing:
			_sound.play()
		_sound.volume_db = MAX_DB + linear_to_db(_gain)
		var near: float = clampf((_gain - MIN_GAIN) / (1.0 - MIN_GAIN), 0.0, 1.0)
		_sound.pitch_scale = lerpf(PITCH_FAR, PITCH_NEAR, sqrt(near))
	elif _sound.playing:
		# 찾은 직후·시간 초과 직후에는 잠깐 조용히, 끝났으면 멈춘다.
		_sound.volume_db = -80.0
		if not active:
			_sound.stop()


func _report() -> void:
	_report_progress(tr("MG_LISTEN_PROGRESS").format([_found, ROUNDS]))


# ── 그리기 ────────────────────────────────────────────────────────────

func _draw() -> void:
	_draw_time_bar()
	_draw_patient()
	for mark: Vector2 in _marks:
		_draw_bandage(mark)
	if _reveal > 0.0:
		var pulse: float = 0.6 + 0.4 * sin(_clock * 14.0)
		draw_arc(_spot, FIND_RADIUS, 0.0, TAU, 40, Color(COLOR_BAD, pulse), 4.0, true)
		_draw_text_centered(tr("MG_LISTEN_HERE"), _spot + Vector2(0.0, -FIND_RADIUS - 22.0), 22, COLOR_BAD)
	_draw_stethoscope()


func _draw_time_bar() -> void:
	var limit: float = TIME_LIMITS[mini(_found, TIME_LIMITS.size() - 1)]
	var ratio: float = clampf(_time_left / limit, 0.0, 1.0) if active else 0.0
	if _pause > 0.0:
		ratio = 1.0
	var color: Color = COLOR_GOOD if ratio > 0.5 else (COLOR_WARN if ratio > 0.25 else COLOR_BAD)
	draw_rect(TIME_BAR, Color(1.0, 1.0, 1.0, 0.08))
	draw_rect(Rect2(TIME_BAR.position, Vector2(TIME_BAR.size.x * ratio, TIME_BAR.size.y)), color)
	draw_rect(TIME_BAR, Color(COLOR_TEXT, 0.4), false, 2.0)
	_draw_text_centered(tr("MG_LISTEN_TIME"), Vector2(TIME_BAR.position.x - 40.0, TIME_BAR.get_center().y), 20, COLOR_DIM)


func _draw_patient() -> void:
	# 다리 → 팔 → 몸통 → 머리 순서로 겹친다.
	for leg: Rect2 in LEGS:
		_draw_limb(leg)
	for arm: Rect2 in ARMS:
		_draw_limb(arm)
	draw_style_box(_gown_style, TORSO)
	draw_line(
		Vector2(TORSO.get_center().x, TORSO.position.y + 20.0), Vector2(TORSO.get_center().x, TORSO.end.y - 16.0),
		Color(GOWN_EDGE, 0.6), 3.0
	)
	# 잎 머리: 뒤쪽 잎 몇 장 + 둥근 머리(표정은 그리지 않는다)
	for i: int in 5:
		var angle: float = lerpf(-2.5, -0.64, float(i) / 4.0)
		var tip: Vector2 = HEAD_CENTER + Vector2.from_angle(angle) * (HEAD_RADIUS.x + 46.0)
		var base: Vector2 = HEAD_CENTER + Vector2.from_angle(angle) * (HEAD_RADIUS.y * 0.6)
		var side: Vector2 = (tip - base).orthogonal().normalized() * 24.0
		var leaf := PackedVector2Array()
		for s: int in 9:
			var t: float = float(s) / 8.0
			leaf.append(base.lerp(tip, t) + side * sin(PI * t))
		for s: int in range(7, 0, -1):
			var t: float = float(s) / 8.0
			leaf.append(base.lerp(tip, t) - side * sin(PI * t))
		draw_colored_polygon(leaf, LEAF_COLOR)
		draw_line(base, tip, Color(SKIN_EDGE, 0.6), 2.0, true)
	var head := _ellipse(HEAD_CENTER, HEAD_RADIUS, 48)
	draw_colored_polygon(head, SKIN_COLOR)
	head.append(head[0])
	draw_polyline(head, SKIN_EDGE, 4.0, true)


func _draw_limb(rect: Rect2) -> void:
	var radius: float = rect.size.x * 0.5
	var top := Vector2(rect.get_center().x, rect.position.y + radius)
	var bottom := Vector2(rect.get_center().x, rect.end.y - radius)
	draw_line(top, bottom, SKIN_EDGE, rect.size.x + 6.0)
	draw_circle(top, radius + 3.0, SKIN_EDGE)
	draw_circle(bottom, radius + 3.0, SKIN_EDGE)
	draw_line(top, bottom, SKIN_COLOR, rect.size.x)
	draw_circle(top, radius, SKIN_COLOR)
	draw_circle(bottom, radius, SKIN_COLOR)


func _ellipse(center: Vector2, radius: Vector2, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i: int in steps:
		var angle: float = TAU * float(i) / float(steps)
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	return points


## 찾은 곳에 붙이는 반창고.
func _draw_bandage(at: Vector2) -> void:
	var color := Color(0.96, 0.86, 0.72)
	for angle: float in [PI * 0.25, -PI * 0.25]:
		var direction: Vector2 = Vector2.from_angle(angle)
		draw_line(at - direction * 22.0, at + direction * 22.0, Color(0.55, 0.42, 0.32), 16.0, true)
		draw_line(at - direction * 21.0, at + direction * 21.0, color, 12.0, true)
	draw_circle(at, 5.0, Color(0.85, 0.7, 0.55))


func _draw_stethoscope() -> void:
	# 귀에 꽂는 쪽(화면 오른쪽 위 밖)에서 내려오는 줄
	var ear := Vector2(BOARD_SIZE.x + 40.0, -40.0)
	var control := Vector2(_scope.x + 80.0, ear.y + 60.0)
	var tube := PackedVector2Array()
	for i: int in 25:
		var t: float = float(i) / 24.0
		tube.append(ear.lerp(control, t).lerp(control.lerp(_scope, t), t))
	draw_polyline(tube, SCOPE_DARK, 7.0, true)

	# 들리는 소리 크기만큼 청진기 둘레로 잔물결이 퍼진다(박동에 맞춰).
	var near: float = clampf((_gain - MIN_GAIN) / (1.0 - MIN_GAIN), 0.0, 1.0)
	if near > 0.02 and _sound != null:
		var period: float = THROB_PERIOD / maxf(_sound.pitch_scale, 0.01)
		var phase: float = fmod(_clock, period) / period
		draw_arc(_scope, 30.0 + 40.0 * phase * near, 0.0, TAU, 36, Color(COLOR_WARN, 0.6 * near * (1.0 - phase)), 3.0, true)

	var hit: bool = _cooldown > 0.0
	draw_circle(_scope, 26.0, SCOPE_DARK)
	draw_circle(_scope, 22.0, COLOR_BAD if hit else SCOPE_METAL)
	draw_circle(_scope, 13.0, Color(SCOPE_DARK, 0.85))
	draw_circle(_scope + Vector2(-7.0, -8.0), 4.0, Color(1.0, 1.0, 1.0, 0.6))
