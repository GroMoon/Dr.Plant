extends "res://tests/episode_dialogue_checks.gd"
## 2화 대본(ep2.dialogue). 공통 검사는 episode_dialogue_checks.gd, 여기는 2화만의 흐름을 본다.


func _lines() -> Script:
	return preload("res://scripts/story/ep2_lines.gd")


func _scene_path() -> String:
	return "res://scenes/ch1/ep2.tscn"


func test_source_text_is_registered() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("ko")
	assert_eq(TranslationServer.translate("EP2_FRION_06", Localization.DIALOGUE_CONTEXT), "별 일 아니겠죠?")
	TranslationServer.set_locale("en")
	assert_eq(TranslationServer.translate("EP2_FRION_06", Localization.DIALOGUE_CONTEXT), "It's nothing serious, right?")
	TranslationServer.set_locale(previous)


func test_scene_is_episode_2_and_last() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("episode"), 2)
	assert_eq(episode.get("next_scene"), "", "2화 다음 화는 아직 없다(끝나면 타이틀).")
	episode.free()


## 대본을 처음부터 끝까지 흘려 본다(선택지는 매번 첫 번째: 진료 개시 · 처방 · "금방 나을 것").
func test_full_run_reaches_end() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage)
	assert_eq(spoken.size(), 33, "대사 줄 수가 달라졌다: %s" % ", ".join(spoken))
	assert_eq(spoken[0], "EP2_ANGELICA_01")
	assert_eq(spoken[spoken.size() - 1], "EP2_SYS_LESS_TIRED")
	assert_eq(spoken.count("EP2_SYS_START_Q"), 1)
	assert_eq(stage.calls_named("field"), [
		["EP1_HINT_CLINIC", "door"],
		["EP1_HINT_CLINIC", "door"],
		["EP1_HINT_WINDOW", "sun_button"],
		["EP1_HINT_EXIT", "exit_door"],
	])
	# 프리온 진찰만 제한 시간이 걸린 어려운 진찰이다.
	assert_eq(stage.calls_named("minigame"), [[false, "", 0.0], [false, "", 0.0], [false, "leaf", 8.0]])
	assert_eq(stage.calls_named("npc_look"), [["Patient", "patient3"], ["Patient", "patient4"], ["Patient", "frion"]])
	assert_eq(stage.calls_named("view_open"), [["sunbathing_day2", 1.2]])
	assert_eq(stage.calls_named("card")[0][2], "EP2_EPISODE_LABEL")
	assert_eq(stage.calls_named("card")[-1][1], "EP2_END")
	assert_true(bool(StoryState.get_flag("ep2_prescribed_p3", false)))
	assert_true(bool(StoryState.get_flag("ep2_prescribed_p4", false)))
	assert_eq(StoryState.get_flag("ep2_frion_reply", ""), "fine")
	StoryState.reset()
	stage.free()


## 진료 개시에서 "취소"를 고르면 대기실을 걷다가(진료실 문이 켜진다) 다시 묻는다.
func test_cancel_start_walks_lobby_then_asks_again() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage, [1, 0])
	assert_eq(spoken.count("EP2_SYS_START_Q"), 2, "취소한 뒤 다시 묻지 않았다.")
	assert_eq(stage.calls_named("field")[0], ["EP2_HINT_LOBBY", "clinic_door"])
	assert_eq(stage.calls_named("enable")[0], ["clinic_door", true])
	assert_eq(spoken[spoken.size() - 1], "EP2_SYS_LESS_TIRED", "취소한 뒤에도 끝까지 가야 한다.")
	StoryState.reset()
	stage.free()


func test_frion_reply_choice_is_saved() -> void:
	var stage := _new_stage()
	# 진료 개시 · 환자3 처방 · 환자4 처방 다음 선택지가 프리온에게 하는 대답이다.
	await _walk("start", stage, [0, 0, 0, 1])
	assert_eq(StoryState.get_flag("ep2_frion_reply", ""), "exam_problem")
	StoryState.reset()
	stage.free()
