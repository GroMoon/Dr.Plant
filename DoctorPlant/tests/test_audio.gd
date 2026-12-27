extends GutTest
## BGM · 효과음 연결 확인. 소리 자체는 귀로 확인해야 하므로 여기서는 파일 연결 · 반복 · 켜고 끄기만 본다.

const EP4_SFX: Array[StringName] = [&"truck", &"phone_ring", &"phone_down", &"bottle", &"keypad", &"unlock", &"paper"]


func after_each() -> void:
	AudioManager.stop_bgm()
	AudioManager.stop_all_ambience()


func test_bgm_files_are_connected_and_loop() -> void:
	for kind: StringName in [&"title", &"ch1"]:
		var stream: AudioStream = AudioManager._bgm_table.get(kind)
		assert_true(stream is AudioStreamMP3, "%s BGM 이 mp3 파일이 아니다(임시 패드로 대체됨)." % kind)
		assert_true(bool(stream.get("loop")), "%s BGM 이 반복 재생되지 않는다." % kind)


func test_play_and_fade_out() -> void:
	AudioManager.play_bgm(&"ch1", 0.2)
	assert_true(AudioManager._bgm_player.playing)
	assert_eq(AudioManager._bgm_player.stream, AudioManager._bgm_table[&"ch1"])
	AudioManager.stop_bgm(0.2)
	await wait_seconds(0.4)
	assert_false(AudioManager._bgm_player.playing, "페이드 아웃 뒤에 BGM 이 멈추지 않았다.")


func test_same_bgm_keeps_playing() -> void:
	AudioManager.play_bgm_title()
	var position_before: float = AudioManager._bgm_player.get_playback_position()
	await wait_seconds(0.2)
	AudioManager.play_bgm_title()
	assert_gte(AudioManager._bgm_player.get_playback_position(), position_before, "같은 곡을 다시 부르면 처음부터 다시 틀면 안 된다.")


func test_ep4_sfx_are_registered() -> void:
	for id: StringName in EP4_SFX:
		var stream: AudioStream = AudioManager._sfx_table.get(id)
		assert_not_null(stream, "%s 효과음이 없다." % id)
		if stream != null:
			assert_gt(stream.get_length(), 0.0, "%s 효과음이 비어 있다." % id)


func test_phone_rings_until_stopped() -> void:
	AudioManager.start_ambience(&"phone_ring")
	var player: AudioStreamPlayer = AudioManager._phone_player
	assert_true(player.playing)
	var once: float = (AudioManager._sfx_table[&"phone_ring"] as AudioStream).get_length()
	assert_gt(player.stream.get_length(), once + 0.5, "벨과 벨 사이에 쉬는 틈이 없다.")
	AudioManager.stop_all_ambience()
	await wait_seconds(0.3)
	assert_false(player.playing, "stop_all_ambience 가 전화벨을 끄지 않았다.")
