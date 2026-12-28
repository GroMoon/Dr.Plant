extends Minigame
## 디파인 계량. 재료 세 가지를 차례로 비커에 부어 초록 눈금 안에 맞춘다.
## 누르고 있으면 부어지고, 오래 누를수록 빨라진다. 손을 떼도 잠깐 더 흘러내리므로
## 눈금 가까이에서는 짧게 끊어 붓는 집중이 필요하다. 눈금을 넘기면 비우고 다시 붓는다.

const INGREDIENTS: Array[Dictionary] = [
	{"key": "MG_MEASURE_SUN", "color": Color(0.98, 0.8, 0.3), "band": 0.09},
	{"key": "MG_MEASURE_DEW", "color": Color(0.55, 0.8, 0.95), "band": 0.075},
	{"key": "MG_MEASURE_ROOT", "color": Color(0.76, 0.42, 0.32), "band": 0.06},
]
## 붓는 속도(비커 높이 비율/초). 누르는 동안 BASE 에서 MAX 까지 빨라진다.
const BASE_FLOW: float = 0.1
const FLOW_ACCEL: float = 0.55
const MAX_FLOW: float = 0.7
## 손을 뗀 뒤에도 흘러내리는 시간.
const DRIP_TIME: float = 0.18
## 눈금 안에서 이만큼 가만히 있으면 계량 완료.
const SETTLE_TIME: float = 0.5
const SPILL_TIME: float = 0.8
const BAND_MIN: float = 0.4
const BAND_MAX: float = 0.78

const BEAKER_X: Array[float] = [250.0, 560.0, 870.0]
const BEAKER_SIZE: Vector2 = Vector2(170.0, 300.0)
const BEAKER_BOTTOM: float = 580.0
const BOTTLE_TOP: float = 86.0
const NOZZLE_Y: float = 222.0
const GLASS_COLOR: Color = Color(0.859, 0.902, 0.831, 0.7)

## ── 그림 효과 ──
## 액면 출렁임: 부을수록 커지고(최대 WAVE_MAX px) 멈추면 WAVE_CALM 초에 걸쳐 잔잔해진다.
const WAVE_MAX: float = 7.0
const WAVE_CALM: float = 1.2
const WAVE_STEPS: int = 24
## 기포: 붓는 동안 초당 이만큼 생긴다(멈춰 있을 때는 가끔).
const BUBBLE_RATE_POURING: float = 16.0
const BUBBLE_RATE_IDLE: float = 1.5
## 물줄기가 닿는 곳에서 튀는 방울.
const SPLASH_RATE: float = 22.0
const SPLASH_GRAVITY: float = 900.0
## 계량을 마쳤을 때 반짝이는 시간.
const DONE_GLOW_TIME: float = 0.9

var _index: int = 0
var _levels: Array[float] = []
var _bands: Array[float] = []
var _holding: bool = false
var _flow: float = BASE_FLOW
var _drip: float = 0.0
var _drip_flow: float = 0.0
var _settle: float = 0.0
var _spill: float = 0.0
## 그림 효과 상태.
var _time: float = 0.0
var _waves: Array[float] = []
var _glows: Array[float] = []
var _bubbles: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []
var _bubble_carry: float = 0.0
var _splash_carry: float = 0.0


func _setup() -> void:
	for i: int in INGREDIENTS.size():
		_levels.append(0.0)
		_bands.append(randf_range(BAND_MIN, BAND_MAX))
		_waves.append(0.0)
		_glows.append(0.0)
	_report()


## 멈추면 붓던 손도 뗀다. 창이 닫히는 동안 물줄기가 이어지거나 비커가 넘치지 않는다.
func stop() -> void:
	super()
	_holding = false
	_drip = 0.0
	_settle = 0.0


func _input(event: InputEvent) -> void:
	if not active or _index >= INGREDIENTS.size():
		return
	if event.is_action_pressed("advance"):
		if _spill <= 0.0 and not _is_outside(event):
			_holding = true
			_flow = BASE_FLOW
	elif event.is_action_released("advance") and _holding:
		_release()


func _process(delta: float) -> void:
	# 일시정지 중에 손을 뗐다면 뗀 이벤트를 못 받았을 수 있다.
	if _holding and not Input.is_action_pressed("advance"):
		_release()
	if _spill > 0.0:
		_spill = maxf(_spill - delta, 0.0)
		_levels[_index] = maxf(_levels[_index] - delta / SPILL_TIME * 1.2, 0.0)
	elif active:
		_pour(delta)
	_update_effects(delta)
	queue_redraw()


## 판 밖을 누른 클릭인지. "생략" 같은 버튼을 누른 클릭으로는 붓지 않는다.
func _is_outside(event: InputEvent) -> bool:
	if not event is InputEventMouseButton:
		return false
	return not Rect2(Vector2.ZERO, size).has_point((make_input_local(event) as InputEventMouseButton).position)


func _release() -> void:
	_holding = false
	_drip_flow = _flow
	_drip = DRIP_TIME


func _pour(delta: float) -> void:
	var level: float = _levels[_index]
	if _holding:
		_flow = minf(_flow + FLOW_ACCEL * delta, MAX_FLOW)
		level += _flow * delta
	elif _drip > 0.0:
		level += _drip_flow * delta * (_drip / DRIP_TIME)
		_drip = maxf(_drip - delta, 0.0)
	_levels[_index] = level

	if level > band_top(_index):
		_overflow()
	elif not _holding and _drip <= 0.0 and level >= band_bottom(_index):
		_settle += delta
		if _settle >= SETTLE_TIME:
			_finish_beaker()
	else:
		_settle = 0.0


func band_top(index: int) -> float:
	return _bands[index] + float(INGREDIENTS[index]["band"]) * 0.5


func band_bottom(index: int) -> float:
	return _bands[index] - float(INGREDIENTS[index]["band"]) * 0.5


func _overflow() -> void:
	_mistake("MG_MEASURE_OVERFLOW")
	_holding = false
	_drip = 0.0
	_flow = BASE_FLOW
	_settle = 0.0
	_spill = SPILL_TIME


func _finish_beaker() -> void:
	AudioManager.play_select()
	_say("MG_MEASURE_GOOD")
	_glows[_index] = DONE_GLOW_TIME
	_index += 1
	_holding = false
	_drip = 0.0
	_flow = BASE_FLOW
	_settle = 0.0
	_report()
	if _index >= INGREDIENTS.size():
		_complete()


func _report() -> void:
	_report_progress(tr("MG_MEASURE_PROGRESS").format([_index, INGREDIENTS.size()]))


# ── 그림 효과 ─────────────────────────────────────────────────────────

func _beaker_rect(index: int) -> Rect2:
	return Rect2(
		BEAKER_X[index] - BEAKER_SIZE.x * 0.5, BEAKER_BOTTOM - BEAKER_SIZE.y, BEAKER_SIZE.x, BEAKER_SIZE.y
	)


func _surface_y(index: int) -> float:
	var beaker: Rect2 = _beaker_rect(index)
	return beaker.end.y - beaker.size.y * clampf(_levels[index], 0.0, 1.0)


## 지금 붓고 있는 물줄기의 세기(0이면 안 붓는 중).
func _current_flow() -> float:
	if _index >= INGREDIENTS.size() or _spill > 0.0:
		return 0.0
	if _holding:
		return _flow
	if _drip > 0.0:
		return _drip_flow * (_drip / DRIP_TIME)
	return 0.0


func _update_effects(delta: float) -> void:
	_time += delta
	var flow: float = _current_flow()
	for i: int in _waves.size():
		_waves[i] = maxf(_waves[i] - delta / WAVE_CALM, 0.0)
		_glows[i] = maxf(_glows[i] - delta, 0.0)
	if flow > 0.0:
		_waves[_index] = minf(_waves[_index] + delta * (1.5 + 3.0 * flow / MAX_FLOW), 1.0)

	if _index < INGREDIENTS.size() and _levels[_index] > 0.03:
		_bubble_carry += delta * (BUBBLE_RATE_POURING if flow > 0.0 else BUBBLE_RATE_IDLE)
		while _bubble_carry >= 1.0:
			_bubble_carry -= 1.0
			_spawn_bubble(_index, flow > 0.0)
	if flow > 0.0:
		_splash_carry += delta * SPLASH_RATE * (0.4 + flow / MAX_FLOW)
		while _splash_carry >= 1.0:
			_splash_carry -= 1.0
			_splashes.append({
				"pos": Vector2(BEAKER_X[_index] + randf_range(-6.0, 6.0), _surface_y(_index)),
				"vel": Vector2(randf_range(-150.0, 150.0), randf_range(-260.0, -110.0)),
				"life": randf_range(0.25, 0.45),
				"color": INGREDIENTS[_index]["color"],
			})

	for bubble: Dictionary in _bubbles:
		bubble["pos"] = (bubble["pos"] as Vector2) + Vector2(
			sin(_time * 5.0 + float(bubble["phase"])) * 14.0 * delta, -float(bubble["speed"]) * delta
		)
	_bubbles = _bubbles.filter(_bubble_alive)
	for splash: Dictionary in _splashes:
		splash["vel"] = (splash["vel"] as Vector2) + Vector2(0.0, SPLASH_GRAVITY * delta)
		splash["pos"] = (splash["pos"] as Vector2) + (splash["vel"] as Vector2) * delta
		splash["life"] = float(splash["life"]) - delta
	_splashes = _splashes.filter(func(s: Dictionary) -> bool: return float(s["life"]) > 0.0)


## 기포는 액면에 닿으면 터진다(비커가 비워지는 중이면 같이 사라진다).
func _bubble_alive(bubble: Dictionary) -> bool:
	return (bubble["pos"] as Vector2).y > _surface_y(int(bubble["beaker"])) + float(bubble["radius"])


func _spawn_bubble(index: int, pouring: bool) -> void:
	var beaker: Rect2 = _beaker_rect(index)
	var surface: float = _surface_y(index)
	var depth: float = beaker.end.y - surface
	var x: float = randf_range(beaker.position.x + 14.0, beaker.end.x - 14.0)
	var y: float = beaker.end.y - randf_range(4.0, depth * 0.35)
	if pouring and randf() < 0.6:
		# 물줄기가 닿는 곳 바로 아래에서 많이 생긴다.
		x = BEAKER_X[index] + randf_range(-16.0, 16.0)
		y = minf(surface + randf_range(14.0, 46.0), beaker.end.y - 4.0)
	_bubbles.append({
		"beaker": index,
		"pos": Vector2(x, y),
		"radius": randf_range(2.0, 5.0),
		"speed": randf_range(50.0, 110.0),
		"phase": randf() * TAU,
	})


# ── 그리기 ────────────────────────────────────────────────────────────

func _draw() -> void:
	for i: int in INGREDIENTS.size():
		_draw_station(i)
	for splash: Dictionary in _splashes:
		var alpha: float = clampf(float(splash["life"]) / 0.3, 0.0, 1.0)
		draw_circle(splash["pos"], 4.0, Color(splash["color"] as Color, 0.85 * alpha))


func _draw_station(index: int) -> void:
	var center_x: float = BEAKER_X[index]
	var ingredient: Dictionary = INGREDIENTS[index]
	var color: Color = ingredient["color"]
	var current: bool = index == _index
	var done: bool = index < _index
	var dim: float = 1.0 if (current or done) else 0.45

	# 재료 이름과 병
	_draw_text_centered(tr(String(ingredient["key"])), Vector2(center_x, BOTTLE_TOP - 34.0), 24, Color(COLOR_TEXT, dim))
	var bottle := Rect2(center_x - 42.0, BOTTLE_TOP, 84.0, 96.0)
	draw_rect(bottle, Color(color, 0.85 * dim))
	draw_rect(Rect2(bottle.position + Vector2(10.0, 8.0), Vector2(10.0, bottle.size.y - 16.0)), Color(1.0, 1.0, 1.0, 0.28 * dim))
	draw_rect(bottle, Color(GLASS_COLOR, dim), false, 3.0)
	draw_rect(Rect2(center_x - 10.0, bottle.end.y, 20.0, NOZZLE_Y - bottle.end.y), Color(GLASS_COLOR, 0.6 * dim))
	if current and active:
		var bob: float = sin(_time * 5.5) * 4.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x - 14.0, BOTTLE_TOP - 70.0 + bob),
			Vector2(center_x + 14.0, BOTTLE_TOP - 70.0 + bob),
			Vector2(center_x, BOTTLE_TOP - 56.0 + bob),
		]), COLOR_WARN)

	var beaker: Rect2 = _beaker_rect(index)
	var surface_y: float = _surface_y(index)

	# 계량을 마친 비커 뒤로 번지는 빛
	if _glows[index] > 0.0:
		var t: float = 1.0 - _glows[index] / DONE_GLOW_TIME
		for ring: int in 3:
			var radius: float = lerpf(60.0, 190.0, t) + 26.0 * ring
			draw_circle(beaker.get_center(), radius, Color(COLOR_GOOD, 0.1 * (1.0 - t) / float(ring + 1)))

	# 붓는 물줄기(살짝 흔들리고 가운데가 밝다)
	if current and _current_flow() > 0.0:
		var flow: float = _current_flow()
		var width: float = 5.0 + 14.0 * clampf(flow / MAX_FLOW, 0.0, 1.0)
		var points := PackedVector2Array()
		var steps: int = 10
		for side: int in 2:
			for s: int in steps + 1:
				var k: int = s if side == 0 else steps - s
				var y: float = lerpf(NOZZLE_Y, surface_y, float(k) / float(steps))
				var sway: float = sin(_time * 18.0 + y * 0.05) * 1.6 * float(k) / float(steps)
				var half: float = width * 0.5 * (1.0 + 0.25 * float(k) / float(steps))
				points.append(Vector2(center_x + sway + (half if side == 0 else -half), y))
		draw_colored_polygon(points, Color(color, 0.85))
		draw_line(Vector2(center_x, NOZZLE_Y), Vector2(center_x, surface_y), Color(1.0, 1.0, 1.0, 0.35), maxf(width * 0.2, 1.5))

	# 목표 눈금
	var band_rect := Rect2(
		beaker.position.x, beaker.end.y - beaker.size.y * band_top(index),
		beaker.size.x, beaker.size.y * float(ingredient["band"])
	)
	draw_rect(band_rect, Color(COLOR_GOOD, 0.22 * dim))
	# 눈금 안에서 멈춰 있는 동안 눈금이 차오르듯 빛난다(계량 진행 표시).
	if current and _settle > 0.0:
		var fill: float = clampf(_settle / SETTLE_TIME, 0.0, 1.0)
		draw_rect(band_rect, Color(COLOR_GOOD, 0.25 * fill))
		draw_rect(Rect2(band_rect.position, Vector2(band_rect.size.x * fill, band_rect.size.y)), Color(COLOR_GOOD, 0.3))

	# 내용물(출렁이는 액면)
	var liquid := Color(color, 0.85)
	if current and _spill > 0.0:
		liquid = liquid.lerp(COLOR_BAD, 0.5)
	if beaker.end.y - surface_y > 1.0:
		var amplitude: float = WAVE_MAX * _waves[index] + (0.6 if (current or done) else 0.0)
		amplitude = minf(amplitude, (beaker.end.y - surface_y) * 0.5)
		var surface := PackedVector2Array()
		for s: int in WAVE_STEPS + 1:
			var x: float = lerpf(beaker.position.x, beaker.end.x, float(s) / float(WAVE_STEPS))
			var y: float = surface_y \
				+ sin(x * 0.07 + _time * 6.0) * amplitude \
				+ sin(x * 0.13 - _time * 4.3) * amplitude * 0.5
			surface.append(Vector2(x, y))
		var body := surface.duplicate()
		body.append(beaker.end)
		body.append(Vector2(beaker.position.x, beaker.end.y))
		draw_colored_polygon(body, liquid)
		# 바닥 쪽으로 갈수록 조금씩 짙게 해서 깊이감을 준다(겹겹이 쌓아 부드럽게).
		var deep: float = minf(beaker.end.y - surface_y, 90.0)
		for layer: int in 6:
			var height: float = deep * float(layer + 1) / 6.0
			draw_rect(Rect2(beaker.position.x, beaker.end.y - height, beaker.size.x, height), Color(0.0, 0.0, 0.0, 0.025))
		draw_polyline(surface, Color(color.lightened(0.45), 0.9), 3.0, true)

	# 기포
	for bubble: Dictionary in _bubbles:
		if int(bubble["beaker"]) != index:
			continue
		draw_circle(bubble["pos"], float(bubble["radius"]), Color(1.0, 1.0, 1.0, 0.18))
		draw_arc(bubble["pos"], float(bubble["radius"]), 0.0, TAU, 12, Color(1.0, 1.0, 1.0, 0.55), 1.2, true)

	draw_line(band_rect.position, Vector2(band_rect.end.x, band_rect.position.y), Color(COLOR_GOOD, dim), 3.0)
	draw_line(Vector2(band_rect.position.x, band_rect.end.y), band_rect.end, Color(COLOR_GOOD, dim), 3.0)

	# 눈금자
	for step: int in range(1, 10):
		var y: float = beaker.end.y - beaker.size.y * float(step) / 10.0
		var length: float = 22.0 if step % 5 == 0 else 12.0
		draw_line(Vector2(beaker.position.x, y), Vector2(beaker.position.x + length, y), Color(GLASS_COLOR, 0.5 * dim), 2.0)

	# 유리 반사광과 테두리(위는 열려 있다)
	draw_rect(Rect2(beaker.end.x - 26.0, beaker.position.y + 16.0, 8.0, beaker.size.y - 40.0), Color(1.0, 1.0, 1.0, 0.12 * dim))
	draw_rect(Rect2(beaker.end.x - 38.0, beaker.position.y + 16.0, 3.0, beaker.size.y - 40.0), Color(1.0, 1.0, 1.0, 0.08 * dim))
	var glass := Color(GLASS_COLOR, dim)
	draw_line(beaker.position, Vector2(beaker.position.x, beaker.end.y), glass, 4.0)
	draw_line(Vector2(beaker.end.x, beaker.position.y), beaker.end, glass, 4.0)
	draw_line(Vector2(beaker.position.x, beaker.end.y), beaker.end, glass, 4.0)

	# 넘쳐 흘러내리는 방울
	if current and _spill > 0.0:
		var t: float = 1.0 - _spill / SPILL_TIME
		for side: float in [-1.0, 1.0]:
			for drop: int in 3:
				var x: float = center_x + side * (BEAKER_SIZE.x * 0.5 + 10.0 + 8.0 * drop)
				var y: float = beaker.position.y + t * (120.0 + 40.0 * drop)
				draw_circle(Vector2(x, y), 6.0, Color(color, 1.0 - t))

	if done:
		var mark := Vector2(center_x, BEAKER_BOTTOM + 30.0)
		draw_polyline(PackedVector2Array([
			mark + Vector2(-16.0, 0.0), mark + Vector2(-4.0, 12.0), mark + Vector2(18.0, -12.0),
		]), COLOR_GOOD, 5.0, true)
		# 다 맞춘 비커 위에서 반짝임이 잠깐 튄다.
		if _glows[index] > 0.0:
			var t: float = 1.0 - _glows[index] / DONE_GLOW_TIME
			var sparkle_center := Vector2(center_x + 40.0, surface_y - 30.0)
			var reach: float = lerpf(10.0, 40.0, t)
			for i: int in 4:
				var direction: Vector2 = Vector2.from_angle(TAU * float(i) / 4.0 + PI * 0.25)
				draw_line(
					sparkle_center + direction * reach * 0.35, sparkle_center + direction * reach,
					Color(1.0, 1.0, 0.86, 1.0 - t), 3.0, true
				)
