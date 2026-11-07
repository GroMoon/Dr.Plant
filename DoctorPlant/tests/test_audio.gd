extends GutTest
## BGM 연결 확인. 소리 자체는 귀로 확인해야 하므로 여기서는 파일 연결 · 반복 · 켜고 끄기만 본다.


func after_each() -> void:
	AudioManager.stop_bgm()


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
