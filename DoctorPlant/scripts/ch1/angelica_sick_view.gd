extends Control
## 4화 장면1 이미지컷: 안젤리카의 나빠진 상태. 대본이 닫을 때까지 떠 있다(끝나는 신호는 없다).
## 원문: design/requirements/ch1/07-ep4-script.md
##
## 안젤리카의 전신 원화가 없어 같은 그림인 그리아 원화를 쓰고, 셰이더가 꽃만 크림색으로 바꾼다.
## 잎 끝이 검게 탄 자국과 붉은 반점도 셰이더가 덧그리므로 원화 파일은 그대로다.
## 정식 이미지컷이 오면 Art 의 그림만 바꾸고 재질(ShaderMaterial_sick)을 떼면 된다.

## 화면을 만든 기준 크기.
const DESIGN: Vector2 = Vector2(1920.0, 1080.0)
## 원화에서 화면 가운데로 잡는 곳(원화 픽셀)과 그 점이 놓이는 자리(화면 비율). 대사창에 안 가리게 위쪽에 둔다.
const FOCUS_PX: Vector2 = Vector2(392.0, 262.0)
const FOCUS_AT: Vector2 = Vector2(0.5, 0.385)
## 천천히 다가간다.
const ZOOM_FROM: float = 1.34
const ZOOM_TO: float = 1.56
const ZOOM_TIME: float = 16.0
## 대사 한 줄만 넘기고 닫힐 수 있어, 뜨자마자 나빠 보이는 만큼에서 시작해 몇 초 안에 더 번진다.
const SPREAD_FROM: float = 0.55
const SPREAD_TO: float = 0.92
const SPREAD_DELAY: float = 0.7
const SPREAD_TIME: float = 5.0
## 약한 두근거림. 한 번에 두 번 뛴다.
const BEAT_PERIOD: float = 1.35
const BEAT_SECOND: float = 0.24
const BEAT_ZOOM: float = 0.006
## 떨어지는 꽃잎. 병들수록 끝이 마른 잎이다.
const PETAL_COUNT: int = 16
const PETAL_COLOR: Color = Color(0.93, 0.90, 0.80)
const PETAL_DRY: Color = Color(0.30, 0.20, 0.14)

@onready var _art: Sprite2D = $Art
@onready var _petal_layer: Control = $Petals
@onready var _edge: TextureRect = $Edge

var _time: float = 0.0
var _petals: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261228
	for i: int in PETAL_COUNT:
		_petals.append({
			"x": rng.randf_range(0.12, 0.88),
			"start": rng.randf(),
			"fall": rng.randf_range(0.045, 0.085),
			"sway": rng.randf_range(24.0, 70.0),
			"turn": rng.randf_range(-1.3, 1.3),
			"size": rng.randf_range(7.0, 15.0),
			"dry": rng.randf(),
		})
	_petal_layer.draw.connect(_draw_petals)
	_apply()


func _process(delta: float) -> void:
	_time += delta
	_apply()


## 번진 정도(0~1).
func spread() -> float:
	var ratio: float = clampf((_time - SPREAD_DELAY) / SPREAD_TIME, 0.0, 1.0)
	return lerpf(SPREAD_FROM, SPREAD_TO, smoothstep(0.0, 1.0, ratio))


func _beat() -> float:
	var phase: float = fmod(_time, BEAT_PERIOD)
	var first: float = exp(-phase * 11.0)
	var second: float = exp(-(phase - BEAT_SECOND) * 9.0) * 0.6 if phase >= BEAT_SECOND else 0.0
	return clampf(first + second, 0.0, 1.0)


func _apply() -> void:
	var cover: float = maxf(size.x / DESIGN.x, size.y / DESIGN.y)
	var beat: float = _beat()
	var closer: float = 1.0 - pow(1.0 - clampf(_time / ZOOM_TIME, 0.0, 1.0), 2.0)
	var zoom: float = lerpf(ZOOM_FROM, ZOOM_TO, closer) * (1.0 + BEAT_ZOOM * beat) * cover
	_art.scale = Vector2(zoom, zoom)
	var breath := Vector2(sin(_time * 0.55) * 4.0, sin(_time * 0.9) * 3.0) * cover
	_art.position = size * FOCUS_AT + breath - FOCUS_PX * zoom
	var material_used := _art.material as ShaderMaterial
	material_used.set_shader_parameter("spread", spread())
	material_used.set_shader_parameter("beat", beat)
	_edge.modulate.a = 0.72 + 0.28 * beat
	_petal_layer.queue_redraw()


func _draw_petals() -> void:
	for petal: Dictionary in _petals:
		var fallen: float = fmod(float(petal["start"]) + _time * float(petal["fall"]), 1.0)
		var angle: float = float(petal["turn"]) * _time + float(petal["start"]) * TAU
		var at := Vector2(
			float(petal["x"]) * size.x + sin(_time * 0.8 + float(petal["start"]) * TAU) * float(petal["sway"]),
			lerpf(-0.04, 0.84, fallen) * size.y
		)
		var length: float = float(petal["size"]) * size.y / DESIGN.y
		var color: Color = PETAL_COLOR.lerp(PETAL_DRY, clampf(float(petal["dry"]) * 0.6 + spread() * 0.5, 0.0, 1.0))
		# 위아래 끝에서는 나타나고 사라지는 것이 보이지 않게 옅어진다.
		color.a = 0.62 * clampf(minf(fallen, 1.0 - fallen) / 0.12, 0.0, 1.0)
		var flat: float = 0.35 + 0.35 * absf(sin(angle * 1.7))
		var shape: PackedVector2Array = []
		for i: int in 10:
			var turn: float = TAU * float(i) / 10.0
			# 한쪽 끝이 뾰족한 물방울 모양
			var radius: float = length * (0.72 + 0.28 * cos(turn))
			shape.append(at + Vector2(cos(turn) * radius, sin(turn) * radius * flat).rotated(angle))
		_petal_layer.draw_colored_polygon(shape, color)
