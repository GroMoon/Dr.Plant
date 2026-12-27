extends "res://tests/episode_dialogue_checks.gd"
## 1화 대본(ep1.dialogue). 공통 검사는 episode_dialogue_checks.gd, 여기는 1화만의 흐름을 본다.


func _lines() -> Script:
	return preload("res://scripts/story/ep1_lines.gd")


func _scene_path() -> String:
	return "res://scenes/ch1/ep1.tscn"


func test_source_text_is_registered() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("ko")
	assert_eq(
		TranslationServer.translate("EP1_P1_01", Localization.DIALOGUE_CONTEXT),
		"안녕하세요, 닥터."
	)
	TranslationServer.set_locale("en")
	assert_eq(
		TranslationServer.translate("EP1_P1_01", Localization.DIALOGUE_CONTEXT),
		"Good morning, doctor."
	)
	TranslationServer.set_locale(previous)


func test_scene_continues_to_ep2() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("next_scene"), "res://scenes/ch1/ep2.tscn", "1화가 끝나면 2화로 넘어가야 한다.")
	assert_eq(episode.get("episode"), 1)
	episode.free()


func test_chatter_cues_speak() -> void:
	var stage := _new_stage()
	assert_true(_dialogue.cues.has("chatter_gria"), "대본에 chatter_ 구간이 없다.")
	assert_eq(
		await _walk("chatter_gria", stage),
		PackedStringArray(["EP1_CHAT_GRIA_01", "EP1_CHAT_GRIA_02", "EP1_CHAT_GRIA_03"])
	)
	assert_eq(await _walk("chatter_benchd", stage), PackedStringArray(["EP1_CHAT_BENCH_D_01"]))
	# 대기실 인물마다 저녁 혼잣말이 있다. 숨겨 둔 인물(4화 연출에만 나오는 수거업체 직원)은 뺀다.
	var lobby: Node = load("res://scenes/field/room_lobby.tscn").instantiate()
	for figure: Node in lobby.get_node("Crowd").get_children() + lobby.get_node("Npcs").get_children():
		if not (figure as CanvasItem).visible:
			continue
		assert_true(_dialogue.cues.has(EpisodePlayer.chatter_cue(figure)), "혼잣말이 없는 대기실 인물: %s" % figure.name)
	lobby.free()
	stage.free()


## 대본을 처음부터 끝까지 흘려 본다(선택지는 매번 첫 번째).
## 연출 명령은 기록만 하는 RecordingStage 가 받는다.
func test_full_run_reaches_end() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage)
	assert_eq(spoken.size(), 26, "대사 줄 수가 달라졌다: %s" % ", ".join(spoken))
	assert_eq(spoken[0], "EP1_P1_01")
	assert_true(spoken.has("EP1_FRION_02"), "프리안 진찰이 빠졌다.")
	assert_eq(spoken[spoken.size() - 1], "EP1_SYS_TIRED")
	assert_eq(stage.calls_named("field"), [
		["EP1_HINT_CLINIC", "call_next"],
		["EP1_HINT_CLINIC", "call_next"],
		["EP1_HINT_WINDOW", "sun_button"],
		["EP1_HINT_EXIT", "exit_door"],
	])
	assert_eq(stage.calls_named("minigame"), [[true, "", 0.0], [false, "", 0.0], [false, "", 0.0]])
	assert_eq(stage.calls_named("npc_look"), [["Patient", "patient1"], ["Patient", "patient2"], ["Patient", "frion"]])
	assert_eq(stage.calls_named("chatter"), [[true], [false]])
	assert_eq(stage.calls_named("bgm"), [["ch1", 2.0], ["ch1", 2.0]])
	assert_eq(stage.calls_named("bgm_stop").size(), 2, "진료가 끝날 때와 1화가 끝날 때 BGM 을 꺼야 한다.")
	assert_eq(stage.calls_named("save"), [["ep1_s2_clinic"], ["ep1_s2_sunbathing"], ["ep1_s3_evening"]])
	for flag: String in ["ep1_prescribed_p1", "ep1_prescribed_p2", "ep1_prescribed_frion"]:
		assert_true(bool(StoryState.get_flag(flag, false)), "처방 플래그가 저장되지 않았다: %s" % flag)
	StoryState.reset()
	stage.free()


func test_inspect_cues_speak() -> void:
	var stage := _new_stage()
	assert_eq(await _walk("inspect_frame_a", stage), PackedStringArray(["EP1_SYS_FRAME_A"]))
	# 컴퓨터: 첫 줄이 선택지 질문. 환자 리스트를 읽으면 목록으로 돌아오고, "닫는다"(4번째)로 끝난다.
	assert_eq(
		await _walk("inspect_computer", stage, [0, 3]),
		PackedStringArray(["EP1_SYS_COMPUTER", "EP1_SYS_PATIENT_LIST", "EP1_SYS_PATIENT_LIST_2", "EP1_SYS_COMPUTER"])
	)
	assert_eq(
		await _walk("inspect_computer", stage, [2, 3]),
		PackedStringArray(["EP1_SYS_COMPUTER", "EP1_SYS_INTERNET", "EP1_SYS_INTERNET_2", "EP1_SYS_INTERNET_3", "EP1_SYS_COMPUTER"])
	)
	stage.free()


## 다음 환자는 문이 아니라 컴퓨터에서 부른다(11-07 사용자 요청).
## "다음 환자 호출"은 부를 수 있는 필드 구간(field(…, "call_next"))에서만 목록 맨 위에 보인다.
func test_computer_calls_next_patient() -> void:
	var stage := _new_stage()
	assert_false(stage.can_call_next(), "필드 구간이 아닌데 다음 환자를 부를 수 있다.")
	stage.set("_field_exit", EPISODE_PLAYER.CALL_NEXT_EXIT)
	assert_true(stage.can_call_next())
	assert_eq(await _walk("inspect_computer", stage, [0]), PackedStringArray(["EP1_SYS_COMPUTER", "EP1_SYS_CALL_NEXT"]))
	assert_true(bool(stage.get("_field_exit_requested")), "다음 환자를 불렀는데 필드 구간이 끝나지 않는다.")
	# 해바라기 전처럼 다른 지점으로 끝나는 필드 구간에서는 부를 수 없다.
	stage.set("_field_exit", "sun_button")
	stage.set("_field_exit_requested", false)
	stage.call_next()
	assert_false(bool(stage.get("_field_exit_requested")))
	stage.free()
