extends Node
## BGM / 효과음 재생 담당.
## 오디오 파일이 없는 소리는 코드로 생성한 단순 톤을 임시로 쓴다.
## 에셋이 들어오면 아래 경로 상수만 바꾸면 된다.

## BGM. 파일이 없으면 코드로 만든 패드 루프로 대신한다. 모두 반복 재생한다.
const BGM_TITLE_PATH: String = "res://assets/audio/bgm/ch0_intro_01.mp3"
const BGM_CH1_PATH: String = "res://assets/audio/bgm/ch1_property_02.mp3"
## 대사 타이핑음 · 효과음 밑에 깔리도록 BGM 은 조금 낮춰 튼다.
const BGM_VOLUME_DB: float = -6.0
const BGM_SILENT_DB: float = -40.0
const SFX_SELECT_PATH: String = "res://assets/audio/sfx/ui_select.wav"
const SFX_MOVE_PATH: String = "res://assets/audio/sfx/ui_move.wav"

## 챕터 연출용 효과음. 파일이 있으면 쓰고, 없으면 코드로 만든 임시음으로 대체한다.
const SFX_DOOR_OPEN_PATH: String = "res://assets/audio/sfx/door_open.mp3"
const SFX_DOOR_CLOSE_PATH: String = "res://assets/audio/sfx/door_close.mp3"
const SFX_STEPS_PATH: String = "res://assets/audio/sfx/steps.mp3"
const SFX_KNOCK_PATH: String = "res://assets/audio/sfx/knock.wav"
const SFX_CHIME_PATH: String = "res://assets/audio/sfx/chime.wav"
## 해바라기 시간 알림. 다른 알림음(chime)과 구분되게 따로 둔다.
const SFX_SUNBATH_CHIME_PATH: String = "res://assets/audio/sfx/sunbath_chime.wav"
const SFX_WINDOW_PATH: String = "res://assets/audio/sfx/window_open.wav"
const SFX_BUZZ_PATH: String = "res://assets/audio/sfx/buzz.wav"
## 4화. 같은 이름의 파일을 넣으면 임시음 대신 그 파일을 쓴다.
const SFX_TRUCK_PATH: String = "res://assets/audio/sfx/truck.wav"
const SFX_PHONE_RING_PATH: String = "res://assets/audio/sfx/phone_ring.wav"
const SFX_PHONE_DOWN_PATH: String = "res://assets/audio/sfx/phone_down.wav"
const SFX_BOTTLE_PATH: String = "res://assets/audio/sfx/bottle.wav"
const SFX_KEYPAD_PATH: String = "res://assets/audio/sfx/keypad.wav"
const SFX_UNLOCK_PATH: String = "res://assets/audio/sfx/unlock.wav"
const SFX_PAPER_PATH: String = "res://assets/audio/sfx/paper.wav"
const AMB_MURMUR_PATH: String = "res://assets/audio/ambience/murmur.ogg"
const SFX_TYPING_PATH: String = "res://assets/audio/sfx/typing.wav"
## 미니게임이 크기를 직접 조절하며 반복 재생하는 소리.
const LOOP_LEAF_RUB_PATH: String = "res://assets/audio/sfx/leaf_rub.wav"
const LOOP_PAIN_PATH: String = "res://assets/audio/sfx/pain_throb.wav"

## 대사 타이핑음이 너무 촘촘하면 "토도도"가 아니라 윙 소리가 되므로 최소 간격을 둔다.
const TYPING_MIN_INTERVAL: float = 0.05
const TYPING_PITCH_JITTER: float = 0.06
## 타이핑음 전체 음높이(반음 단위). 인물별 목소리 높이는 이 위에 곱해진다.
const TYPING_SEMITONES: float = -2.0
const TYPING_VOLUME_DB: float = -4.0

const MIX_RATE: int = 22050
const AMBIENCE_FADE: float = 0.6
## 전화벨은 서서히 커지거나 작아지지 않고 바로 울리고 바로 끊긴다.
const PHONE_FADE: float = 0.05
## 전화벨을 되풀이할 때 벨과 벨 사이에 비워 두는 시간.
const PHONE_RING_GAP: float = 1.6

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _steps_player: AudioStreamPlayer
var _murmur_player: AudioStreamPlayer
var _phone_player: AudioStreamPlayer
var _typing_player: AudioStreamPlayer
var _last_typing_msec: int = -100000
var _sfx_select: AudioStream
var _sfx_move: AudioStream
var _bgm_table: Dictionary = {}
var _bgm_tween: Tween = null
var _sfx_table: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "BGM"
	_bgm_player.name = "BgmPlayer"
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	_sfx_player.name = "SfxPlayer"
	add_child(_sfx_player)

	_steps_player = AudioStreamPlayer.new()
	_steps_player.bus = "SFX"
	_steps_player.name = "StepsPlayer"
	add_child(_steps_player)

	_murmur_player = AudioStreamPlayer.new()
	_murmur_player.bus = "SFX"
	_murmur_player.name = "MurmurPlayer"
	add_child(_murmur_player)

	_phone_player = AudioStreamPlayer.new()
	_phone_player.bus = "SFX"
	_phone_player.name = "PhonePlayer"
	add_child(_phone_player)

	_typing_player = AudioStreamPlayer.new()
	_typing_player.bus = "SFX"
	_typing_player.name = "TypingPlayer"
	add_child(_typing_player)
	_typing_player.stream = _load_or_generate(SFX_TYPING_PATH, _make_typing_blip())

	_sfx_select = _load_or_generate(SFX_SELECT_PATH, _make_blip(880.0, 0.07, 0.35))
	_sfx_move = _load_or_generate(SFX_MOVE_PATH, _make_blip(1320.0, 0.04, 0.2))
	var pad: AudioStream = _make_pad_loop()
	_bgm_table = {
		&"title": _looped(_load_or_generate(BGM_TITLE_PATH, pad)),
		&"ch1": _looped(_load_or_generate(BGM_CH1_PATH, pad)),
	}

	_steps_player.stream = _looped(_load_or_generate(SFX_STEPS_PATH, _make_steps_loop()))
	_murmur_player.stream = _looped(_load_or_generate(AMB_MURMUR_PATH, _make_murmur_loop()))

	_sfx_table = {
		&"door_open": _load_or_generate(SFX_DOOR_OPEN_PATH, _make_creak()),
		&"door_close": _load_or_generate(SFX_DOOR_CLOSE_PATH, _make_creak()),
		&"knock": _load_or_generate(SFX_KNOCK_PATH, _make_knock()),
		&"chime": _load_or_generate(SFX_CHIME_PATH, _make_chime()),
		&"sunbath_chime": _load_or_generate(SFX_SUNBATH_CHIME_PATH, _make_sunbath_chime()),
		&"window_open": _load_or_generate(SFX_WINDOW_PATH, _make_whoosh()),
		&"buzz": _load_or_generate(SFX_BUZZ_PATH, _make_buzz()),
		&"truck": _load_or_generate(SFX_TRUCK_PATH, _make_truck()),
		&"phone_ring": _load_or_generate(SFX_PHONE_RING_PATH, _make_phone_ring()),
		&"phone_down": _load_or_generate(SFX_PHONE_DOWN_PATH, _make_phone_down()),
		&"bottle": _load_or_generate(SFX_BOTTLE_PATH, _make_bottle_clink()),
		&"keypad": _load_or_generate(SFX_KEYPAD_PATH, _make_keypad_beep()),
		&"unlock": _load_or_generate(SFX_UNLOCK_PATH, _make_unlock()),
		&"paper": _load_or_generate(SFX_PAPER_PATH, _make_paper()),
	}
	_phone_player.stream = _looped_with_gap(_sfx_table[&"phone_ring"], PHONE_RING_GAP)


func play_bgm_title() -> void:
	play_bgm(&"title")


## BGM 을 튼다. 같은 곡이 이미 나오고 있으면 그대로 둔다. kind: title / ch1
func play_bgm(kind: StringName, fade: float = 0.0) -> void:
	var stream: AudioStream = _bgm_table.get(kind)
	if stream == null:
		push_warning("등록되지 않은 BGM: %s" % kind)
		return
	if _bgm_player.stream == stream and _bgm_player.playing:
		return
	_kill_bgm_tween()
	_bgm_player.stream = stream
	_bgm_player.volume_db = BGM_SILENT_DB if fade > 0.0 else BGM_VOLUME_DB
	_bgm_player.play()
	if fade > 0.0:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_VOLUME_DB, fade)


func stop_bgm(fade: float = 0.0) -> void:
	_kill_bgm_tween()
	if fade <= 0.0 or not _bgm_player.playing:
		_bgm_player.stop()
		return
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, fade)
	_bgm_tween.tween_callback(_bgm_player.stop)


func _kill_bgm_tween() -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = null


func play_select() -> void:
	_play_sfx(_sfx_select)


func play_move() -> void:
	_play_sfx(_sfx_move)


## 대사가 한 글자 찍힐 때의 "토" 소리. 간격이 너무 짧으면 건너뛴다.
## pitch 는 말하는 인물의 목소리 높이(말풍선 NPC 마다 다르게 준다).
func play_typing(pitch: float = 1.0, volume_db: float = TYPING_VOLUME_DB) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_typing_msec < int(TYPING_MIN_INTERVAL * 1000.0):
		return
	_last_typing_msec = now
	var base: float = pow(2.0, TYPING_SEMITONES / 12.0)
	_typing_player.pitch_scale = base * pitch * (1.0 + randf_range(-TYPING_PITCH_JITTER, TYPING_PITCH_JITTER))
	_typing_player.volume_db = volume_db
	_typing_player.play()


## 챕터 연출용 효과음. id: door_open / door_close / knock / chime / sunbath_chime / window_open / buzz
## 4화: truck(트럭이 다가와 선다) / phone_ring(벨 한 번) / phone_down(뚝) / bottle(유리병) / keypad(삑) / unlock(철컥) / paper(책장)
## 대사·발소리와 겹칠 수 있어 일회용 플레이어로 재생한다.
func play_sfx(id: StringName) -> void:
	var stream: AudioStream = _sfx_table.get(id, null)
	if stream == null:
		push_warning("등록되지 않은 효과음: %s" % id)
		return
	var player := AudioStreamPlayer.new()
	player.bus = "SFX"
	player.stream = stream
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


## 크기·높이를 호출한 쪽이 직접 조절하는 반복음 플레이어를 만들어 준다.
## kind: leaf_rub(잎 문지르는 소리) / pain(아픈 곳의 욱신거리는 소리)
## 돌려받은 플레이어는 호출한 쪽이 자식으로 붙여 쓰므로, 그 노드가 멈추면(일시정지) 같이 멈추고
## 그 노드가 사라지면 같이 사라진다. 처음 크기는 -80dB(안 들림)이다.
func make_loop_player(kind: StringName) -> AudioStreamPlayer:
	var stream: AudioStream = null
	match kind:
		&"leaf_rub":
			stream = _looped(_load_or_generate(LOOP_LEAF_RUB_PATH, _make_rub_loop()))
		&"pain":
			stream = _looped(_load_or_generate(LOOP_PAIN_PATH, _make_throb_loop()))
		_:
			push_warning("등록되지 않은 반복음: %s" % kind)
	var player := AudioStreamPlayer.new()
	player.bus = "SFX"
	player.stream = stream
	player.volume_db = -80.0
	return player


## 발소리·웅성거림 같은 반복 환경음. kind: steps / murmur / phone_ring
func start_ambience(kind: StringName, volume_db: float = -6.0) -> void:
	var player: AudioStreamPlayer = _ambience_player(kind)
	if player == null or player.stream == null:
		return
	player.volume_db = -60.0
	if not player.playing:
		player.play()
	var tween := create_tween()
	tween.tween_property(player, "volume_db", volume_db, _ambience_fade(kind))


func stop_ambience(kind: StringName) -> void:
	var player: AudioStreamPlayer = _ambience_player(kind)
	if player == null or not player.playing:
		return
	var tween := create_tween()
	tween.tween_property(player, "volume_db", -60.0, _ambience_fade(kind))
	tween.tween_callback(player.stop)


func stop_all_ambience() -> void:
	stop_ambience(&"steps")
	stop_ambience(&"murmur")
	stop_ambience(&"phone_ring")


func _ambience_player(kind: StringName) -> AudioStreamPlayer:
	match kind:
		&"steps":
			return _steps_player
		&"murmur":
			return _murmur_player
		&"phone_ring":
			return _phone_player
	push_warning("등록되지 않은 환경음: %s" % kind)
	return null


func _ambience_fade(kind: StringName) -> float:
	return PHONE_FADE if kind == &"phone_ring" else AMBIENCE_FADE


## 반복 재생하도록 복제한 스트림을 돌려준다.
func _looped(stream: AudioStream) -> AudioStream:
	if stream == null:
		return null
	var copy: AudioStream = stream.duplicate()
	if copy is AudioStreamMP3 or copy is AudioStreamOggVorbis:
		copy.set("loop", true)
	elif copy is AudioStreamWAV:
		var wav := copy as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.data.size() / 2.0) - 1
	return copy


## 소리 뒤에 빈 시간을 두고 되풀이하는 스트림. 어떤 형식의 파일이든 그대로 쓴다.
func _looped_with_gap(stream: AudioStream, gap: float) -> AudioStream:
	var silence := PackedByteArray()
	silence.resize(int(MIX_RATE * gap) * 2)
	silence.fill(0)
	var list := AudioStreamPlaylist.new()
	list.stream_count = 2
	list.set_list_stream(0, stream)
	list.set_list_stream(1, _make_wav(silence, false, 0, 0))
	list.loop = true
	list.fade_time = PHONE_FADE
	return list


func _play_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	_sfx_player.stream = stream
	_sfx_player.play()


func _load_or_generate(path: String, fallback: AudioStream) -> AudioStream:
	if ResourceLoader.exists(path):
		var stream := ResourceLoader.load(path) as AudioStream
		if stream != null:
			return stream
	return fallback


## 짧은 사인파 블립(UI 효과음 임시 대체).
func _make_blip(frequency: float, duration: float, gain: float) -> AudioStreamWAV:
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var envelope: float = 1.0 - float(i) / float(frames)
		var sample: float = sin(TAU * frequency * t) * envelope * envelope * gain
		_write_sample(data, i, sample)
	return _make_wav(data, false, 0, 0)


## 낮게 깔리는 4초 루프 패드(BGM 임시 대체).
func _make_pad_loop() -> AudioStreamWAV:
	var duration: float = 4.0
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var swell: float = 0.5 + 0.5 * sin(TAU * t / duration)
		var tone: float = sin(TAU * 196.0 * t) + 0.6 * sin(TAU * 293.66 * t) + 0.4 * sin(TAU * 392.0 * t)
		_write_sample(data, i, tone * 0.05 * swell)
	return _make_wav(data, true, 0, frames - 1)


func _write_sample(data: PackedByteArray, index: int, value: float) -> void:
	var clamped: int = int(clampf(value, -1.0, 1.0) * 32767.0)
	data.encode_s16(index * 2, clamped)


## 대사 타이핑음 "토". 둥근 중음에 빠른 감쇠, 앞머리만 살짝 딱딱하게.
func _make_typing_blip() -> AudioStreamWAV:
	var duration: float = 0.045
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var attack: float = clampf(t / 0.002, 0.0, 1.0)
		var envelope: float = attack * exp(-t * 70.0)
		var tone: float = sin(TAU * 520.0 * t) + 0.35 * sin(TAU * 1040.0 * t)
		_write_sample(data, i, tone * envelope * 0.3)
	return _make_wav(data, false, 0, 0)


## 문이 끼익 열리는 소리(에셋이 없을 때만 쓰는 대체음).
func _make_creak() -> AudioStreamWAV:
	var duration: float = 0.9
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var ratio: float = t / duration
		var freq: float = lerpf(180.0, 420.0, ratio)
		var envelope: float = sin(PI * ratio)
		var wobble: float = 0.6 + 0.4 * sin(TAU * 11.0 * t)
		_write_sample(data, i, sin(TAU * freq * t) * envelope * wobble * 0.18)
	return _make_wav(data, false, 0, 0)


## 똑똑. 두 번 두드리는 소리.
func _make_knock() -> AudioStreamWAV:
	var duration: float = 0.7
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var hits: Array[float] = [0.0, 0.26]
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var sample: float = 0.0
		for hit: float in hits:
			var dt: float = t - hit
			if dt < 0.0 or dt > 0.18:
				continue
			var envelope: float = exp(-dt * 38.0)
			sample += (sin(TAU * 140.0 * dt) + 0.5 * sin(TAU * 320.0 * dt)) * envelope * 0.35
		_write_sample(data, i, sample)
	return _make_wav(data, false, 0, 0)


## 병원 내부 알림음.
func _make_chime() -> AudioStreamWAV:
	var duration: float = 1.6
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var notes: Array[float] = [880.0, 1174.66]
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var sample: float = 0.0
		for n: int in notes.size():
			var start: float = n * 0.35
			var dt: float = t - start
			if dt < 0.0:
				continue
			sample += sin(TAU * notes[n] * dt) * exp(-dt * 3.2) * 0.22
		_write_sample(data, i, sample)
	return _make_wav(data, false, 0, 0)


## 해바라기 시간 알림음. 병원 알림음(두 음 띵동)과 달리 네 음이 따스하게 올라가는 차임이다.
## 배음을 섞어 종소리처럼 길게 울린다.
func _make_sunbath_chime() -> AudioStreamWAV:
	var duration: float = 2.6
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	# 도 · 미 · 솔 · (높은) 도
	var notes: Array[float] = [523.25, 659.25, 783.99, 1046.5]
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var sample: float = 0.0
		for n: int in notes.size():
			var dt: float = t - n * 0.22
			if dt < 0.0:
				continue
			var envelope: float = exp(-dt * 1.8) * minf(dt * 60.0, 1.0)
			var f: float = notes[n]
			sample += (sin(TAU * f * dt) + 0.35 * sin(TAU * f * 2.0 * dt) + 0.12 * sin(TAU * f * 3.0 * dt)) * envelope * 0.13
		_write_sample(data, i, sample)
	return _make_wav(data, false, 0, 0)


## 창문이 열리며 스치는 소리.
func _make_whoosh() -> AudioStreamWAV:
	var duration: float = 1.1
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260920
	var smoothed: float = 0.0
	for i: int in frames:
		var ratio: float = float(i) / float(frames)
		var envelope: float = sin(PI * ratio)
		smoothed = lerpf(smoothed, rng.randf_range(-1.0, 1.0), 0.08)
		_write_sample(data, i, smoothed * envelope * 0.25)
	return _make_wav(data, false, 0, 0)


## 미니게임에서 실수했을 때의 낮은 "뿌" 소리.
func _make_buzz() -> AudioStreamWAV:
	var duration: float = 0.22
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var envelope: float = clampf(t / 0.01, 0.0, 1.0) * (1.0 - t / duration)
		# 사각파에 가까운 거친 소리. 두 음을 살짝 어긋나게 겹쳐 떨리게 한다.
		var tone: float = signf(sin(TAU * 150.0 * t)) * 0.6 + signf(sin(TAU * 157.0 * t)) * 0.4
		_write_sample(data, i, tone * envelope * 0.12)
	return _make_wav(data, false, 0, 0)


## 트럭이 다가와 서는 소리. 낮은 엔진 소리가 커지다가 느려지고, 공기 브레이크가 "치익" 한 뒤 시동이 꺼진다.
func _make_truck() -> AudioStreamWAV:
	var duration: float = 2.8
	var brake_at: float = 1.2
	var stop_at: float = 1.95
	var off_at: float = 2.35
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261228
	var phase: float = 0.0
	var engine: float = 0.0
	var road: float = 0.0
	var air: float = 0.0
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var near: float = smoothstep(-0.2, 1.6, t)
		var slowing: float = smoothstep(brake_at, stop_at, t)
		var alive: float = 1.0 - smoothstep(off_at, duration - 0.1, t)
		# 달릴 때 74Hz, 서면 공회전 34Hz, 시동이 꺼지면서 더 떨어진다. 작은 스피커에서도 들리게 배음을 남긴다.
		phase = fposmod(phase + (lerpf(74.0, 34.0, slowing) * lerpf(0.55, 1.0, alive)) / MIX_RATE, 1.0)
		engine = lerpf(engine, phase * 2.0 - 1.0, lerpf(0.05, 0.15, near))
		var noise: float = rng.randf_range(-1.0, 1.0)
		road = lerpf(road, noise, 0.07)
		air = lerpf(air, noise, 0.35)
		var sample: float = engine * near * alive * 0.62 + road * near * (1.0 - slowing) * 0.9
		var hiss_time: float = t - stop_at
		if hiss_time >= 0.0:
			sample += (noise - air) * minf(hiss_time / 0.02, 1.0) * exp(-hiss_time * 7.0) * 0.20
		_write_sample(data, i, sample * 0.8 / (1.0 + absf(sample) * 0.6))
	return _make_wav(data, false, 0, 0)


## 전화벨 "따르릉" 한 번. 높이가 다른 종 두 개를 번갈아 빠르게 치고 여운을 남긴다.
func _make_phone_ring() -> AudioStreamWAV:
	var duration: float = 1.5
	var ring_time: float = 1.0
	var strikes_per_second: float = 22.0
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var fading: float = exp(-1.0 / (0.15 * MIX_RATE))
	var low_gong: float = 0.0
	var high_gong: float = 0.0
	var strikes: int = 0
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		if t < ring_time and t * strikes_per_second >= strikes:
			if strikes % 2 == 0:
				low_gong = 1.0
			else:
				high_gong = 1.0
			strikes += 1
		low_gong *= fading
		high_gong *= fading
		var low: float = TAU * 1244.5 * t
		var high: float = TAU * 1480.0 * t
		var sample: float = (sin(low) + 0.45 * sin(low * 2.71)) * low_gong + (sin(high) + 0.45 * sin(high * 2.71)) * high_gong
		var edge: float = clampf((duration - t) / 0.06, 0.0, 1.0)
		_write_sample(data, i, sample * edge * 0.15)
	return _make_wav(data, false, 0, 0)


## 수화기를 내려놓는 "뚝". 두 번 닿고 안쪽 종이 아주 작게 울린다.
func _make_phone_down() -> AudioStreamWAV:
	return _make_hits(0.5, [
		{"at": 0.0, "gain": 0.55, "tap": 0.6, "tones": [[175.0, 0.55, 30.0], [620.0, 0.30, 55.0], [1480.0, 0.10, 80.0]]},
		{"at": 0.075, "gain": 0.3, "tap": 0.4, "tones": [[150.0, 0.55, 34.0], [540.0, 0.30, 60.0]]},
		{"at": 0.004, "gain": 0.035, "tap": 0.0, "tones": [[1244.5, 1.0, 11.0], [1480.0, 0.8, 11.0]]},
	])


## 유리병이 부딪는 "달그락".
func _make_bottle_clink() -> AudioStreamWAV:
	return _make_hits(0.45, [
		{"at": 0.0, "gain": 0.8, "tap": 0.12, "tones": [[2350.0, 0.30, 26.0], [3870.0, 0.20, 38.0], [5900.0, 0.10, 60.0]]},
		{"at": 0.085, "gain": 0.5, "tap": 0.10, "tones": [[2620.0, 0.30, 28.0], [4310.0, 0.20, 42.0], [6350.0, 0.10, 64.0]]},
		{"at": 0.2, "gain": 0.32, "tap": 0.08, "tones": [[2350.0, 0.30, 24.0], [3990.0, 0.18, 40.0]]},
	])


## 잠금이 풀리는 "철컥". 걸쇠가 딸깍한 뒤 묵직하게 빠진다.
func _make_unlock() -> AudioStreamWAV:
	return _make_hits(0.55, [
		{"at": 0.0, "gain": 0.3, "tap": 0.5, "tones": [[820.0, 0.30, 80.0], [1900.0, 0.22, 110.0]]},
		{"at": 0.15, "gain": 0.5, "tap": 0.5, "tones": [[140.0, 0.55, 26.0], [430.0, 0.30, 42.0], [1130.0, 0.22, 34.0], [2240.0, 0.10, 46.0]]},
		{"at": 0.205, "gain": 0.24, "tap": 0.35, "tones": [[300.0, 0.40, 48.0], [1560.0, 0.22, 52.0]]},
	])


## 번호판을 누르는 짧은 "삑".
func _make_keypad_beep() -> AudioStreamWAV:
	var duration: float = 0.1
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var envelope: float = clampf(t / 0.004, 0.0, 1.0) * clampf((duration - t) / 0.03, 0.0, 1.0)
		_write_sample(data, i, (sin(TAU * 1760.0 * t) + 0.2 * sin(TAU * 3520.0 * t)) * envelope * 0.18)
	return _make_wav(data, false, 0, 0)


## 책장을 넘기는 "사락". 종이가 스치며 밝아지다가 끝에 툭 놓인다.
func _make_paper() -> AudioStreamWAV:
	var duration: float = 0.5
	var swish_time: float = 0.34
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261229
	var low: float = 0.0
	var high: float = 0.0
	var flutter: float = 0.5
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var noise: float = rng.randf_range(-1.0, 1.0)
		low = lerpf(low, noise, lerpf(0.45, 0.80, minf(t / swish_time, 1.0)))
		high = lerpf(high, low, 0.20)
		# 종이가 고르지 않게 떨리는 크기
		flutter = lerpf(flutter, rng.randf(), 0.012)
		var sway: float = clampf(0.8 + (flutter - 0.5) * 16.0, 0.2, 1.5)
		var swish: float = pow(sin(PI * clampf(t / swish_time, 0.0, 1.0)), 1.3) * sway
		var flap: float = exp(-(t - swish_time) * 45.0) if t >= swish_time else 0.0
		_write_sample(data, i, (low - high) * swish * 0.42 + high * flap * 0.7)
	return _make_wav(data, false, 0, 0)


## 부딪는 소리(유리 · 플라스틱 · 쇠)를 겹쳐 만든다.
## hits 의 칸: at(초) · gain(크기) · tap(앞머리 "탁"의 크기) · tones([주파수, 크기, 잦아드는 빠르기] 목록)
func _make_hits(duration: float, hits: Array[Dictionary]) -> AudioStreamWAV:
	var frames: int = int(MIX_RATE * duration)
	var mixed := PackedFloat32Array()
	mixed.resize(frames)
	mixed.fill(0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261230
	for hit: Dictionary in hits:
		var first: int = int(float(hit["at"]) * MIX_RATE)
		var gain: float = hit["gain"]
		for tone: Array in hit["tones"]:
			var frequency: float = tone[0]
			var loud: float = float(tone[1]) * gain
			var decay: float = tone[2]
			# 안 들릴 만큼 작아진 뒤(e^-6)는 더하지 않는다.
			for i: int in range(first, mini(frames, first + int(MIX_RATE * 6.0 / decay))):
				var dt: float = float(i - first) / MIX_RATE
				mixed[i] += sin(TAU * frequency * dt) * exp(-dt * decay) * loud
		var tap: float = float(hit["tap"]) * gain
		for i: int in range(first, mini(frames, first + int(MIX_RATE * 0.006))):
			mixed[i] += rng.randf_range(-1.0, 1.0) * exp(-float(i - first) / MIX_RATE * 900.0) * tap
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		_write_sample(data, i, mixed[i] * clampf(float(frames - i) / (MIX_RATE * 0.03), 0.0, 1.0))
	return _make_wav(data, false, 0, 0)


## 발소리 루프(에셋이 없을 때만 쓰는 대체음).
func _make_steps_loop() -> AudioStreamWAV:
	var duration: float = 1.2
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var steps: Array[float] = [0.0, 0.6]
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		var sample: float = 0.0
		for step: float in steps:
			var dt: float = t - step
			if dt < 0.0 or dt > 0.12:
				continue
			sample += sin(TAU * 95.0 * dt) * exp(-dt * 55.0) * 0.3
		_write_sample(data, i, sample)
	return _make_wav(data, true, 0, frames - 1)


## 식물들이 웅성대는 소리(낮은 잡음 루프).
func _make_murmur_loop() -> AudioStreamWAV:
	var duration: float = 3.0
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 991120
	var smoothed: float = 0.0
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		smoothed = lerpf(smoothed, rng.randf_range(-1.0, 1.0), 0.02)
		var swell: float = 0.6 + 0.4 * sin(TAU * t / duration)
		# 루프 이음매가 튀지 않도록 양 끝을 줄인다.
		var edge: float = clampf(minf(t, duration - t) / 0.3, 0.0, 1.0)
		_write_sample(data, i, smoothed * swell * edge * 0.12)
	return _make_wav(data, true, 0, frames - 1)


## 천으로 잎을 문지르는 "슥슥" 소리 루프. 중간 대역의 잡음에 문지르는 박자(초당 6번)를 얹는다.
## 이음매에서 튀지 않도록 끝부분을 처음에 겹쳐 섞는다.
func _make_rub_loop() -> AudioStreamWAV:
	var duration: float = 1.0
	var frames: int = int(MIX_RATE * duration)
	var fade: int = int(MIX_RATE * 0.08)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261011
	var raw := PackedFloat32Array()
	raw.resize(frames + fade)
	var low: float = 0.0
	var high: float = 0.0
	for i: int in frames + fade:
		var noise: float = rng.randf_range(-1.0, 1.0)
		low = lerpf(low, noise, 0.45)   # 아주 높은 쉿 소리를 깎는다
		high = lerpf(high, low, 0.04)   # 웅 하는 낮은 소리를 뺀다
		var t: float = float(i) / MIX_RATE
		var stroke: float = 0.55 + 0.45 * absf(sin(PI * 6.0 * t))
		raw[i] = (low - high) * stroke
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		var sample: float = raw[i]
		if i < fade:
			var w: float = float(i) / float(fade)
			sample = raw[i] * w + raw[frames + i] * (1.0 - w)
		_write_sample(data, i, sample * 0.55)
	return _make_wav(data, true, 0, frames - 1)


## 아픈 곳에서 나는 "웅-쿵쿵" 소리 루프. 낮게 울리는 웅 소리 위에 두 번 두드리는 박동을 얹는다.
## (1화 환자1: "웅웅 울리기도 하고, 누군가 두들기는 것 같기도 하고")
func _make_throb_loop() -> AudioStreamWAV:
	var duration: float = 0.9
	var frames: int = int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var beats: Array[float] = [0.0, 0.24]
	for i: int in frames:
		var t: float = float(i) / MIX_RATE
		# 루프 길이에 정확히 맞는 주파수만 써서 이음매가 튀지 않게 한다(0.9초 × 주파수 = 정수).
		var hum: float = sin(TAU * 110.0 * t) * 0.35 + sin(TAU * 220.0 * t) * 0.12
		var swell: float = 0.75 + 0.25 * cos(TAU * t / duration)
		var sample: float = hum * swell * 0.25
		for beat: float in beats:
			var dt: float = t - beat
			if dt < 0.0 or dt > 0.22:
				continue
			sample += (sin(TAU * 62.0 * dt) + 0.4 * sin(TAU * 124.0 * dt)) * exp(-dt * 22.0) * 0.55
		_write_sample(data, i, sample)
	return _make_wav(data, true, 0, frames - 1)


func _make_wav(data: PackedByteArray, looped: bool, loop_begin: int, loop_end: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	if looped:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = loop_begin
		wav.loop_end = loop_end
	return wav
