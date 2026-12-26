extends "res://tests/episode_dialogue_checks.gd"
## 2화 대본(ep2.dialogue). 공통 검사는 episode_dialogue_checks.gd, 여기는 2화만의 흐름을 본다.
## 2화는 1일차를 한 번 더 하는 날이다(design/requirements/ch1/04-ep2-script.md).


func _lines() -> Script:
	return preload("res://scripts/story/ep2_lines.gd")


func _scene_path() -> String:
	return "res://scenes/ch1/ep2.tscn"


func after_each() -> void:
	StoryState.reset()


func test_source_text_is_registered() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("ko")
	assert_eq(TranslationServer.translate("EP2_GRIA_01", Localization.DIALOGUE_CONTEXT), "닥터, 좋은 아침이에요! 거봐요, 제 말 맞죠?")
	TranslationServer.set_locale("en")
	assert_eq(TranslationServer.translate("EP2_GRIA_01", Localization.DIALOGUE_CONTEXT), "Good morning, doctor! See? Didn't I tell you?")
	TranslationServer.set_locale(previous)


func test_scene_is_episode_2_and_continues_to_ep3() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("episode"), 2)
	assert_eq(episode.get("next_scene"), "res://scenes/ch1/ep3.tscn", "2화가 끝나면 3화로 넘어가야 한다.")
	episode.free()


## 대본을 처음부터 끝까지 흘려 본다(선택지는 매번 첫 번째 = 처방한다).
## 1화 처방 플래그가 없으니 환자1은 "처방하지 않았을 때" 대사로 온다.
func test_full_run_reaches_end() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage)
	assert_eq(spoken.size(), 28, "대사 줄 수가 달라졌다: %s" % ", ".join(spoken))
	assert_eq(spoken[0], "EP2_GRIA_01")
	assert_eq(spoken[spoken.size() - 1], "EP2_SYS_TIRED")
	# 진료과정 안내는 첫 환자에게만 나온다.
	assert_eq(spoken.count("EP2_SYS_NEED_EXAM"), 1)
	assert_true(spoken.has("EP2_P1_NORX_01"))
	assert_false(spoken.has("EP2_P1_RX_01"))
	# 아침: 직접 대기실을 걸어 진료실 문으로 간다.
	assert_eq(stage.calls_named("field"), [
		["EP2_HINT_TO_CLINIC", "clinic_door"],
		["EP1_HINT_CLINIC", "call_next"],
		["EP1_HINT_CLINIC", "call_next"],
		["EP1_HINT_WINDOW", "sun_button"],
		["EP1_HINT_EXIT", "exit_door"],
	])
	assert_eq(stage.calls_named("enable")[0], ["exit_door", false], "아침에는 대기실 출입문을 끈다.")
	assert_eq(stage.calls_named("enable")[1], ["clinic_door", true])
	assert_eq(stage.calls_named("chatter"), [[true], [false]], "아침 대기실에서만 혼잣말을 켠다.")
	assert_eq(stage.calls_named("minigame"), [[false, "", 0.0], [false, "", 0.0], [false, "", 0.0]])
	assert_eq(stage.calls_named("npc_look"), [["Patient", "patient3"], ["Patient", "patient1"], ["Patient", "patient4"]])
	assert_eq(stage.calls_named("view_open"), [["sunbathing_day2", 1.2]])
	assert_eq(stage.calls_named("bgm"), [["ch1", 2.0], ["ch1", 2.0]])
	assert_eq(stage.calls_named("bgm_stop").size(), 2)
	assert_eq(stage.calls_named("save"), [["ep2_s1_morning"], ["ep2_s2_clinic"], ["ep2_s2_sunbathing"], ["ep2_s3_evening"]])
	assert_eq(stage.calls_named("card")[0][2], "EP2_EPISODE_LABEL")
	assert_eq(stage.calls_named("card")[-1][1], "EP2_END")
	for flag: String in ["ep2_prescribed_p3", "ep2_prescribed_p1", "ep2_prescribed_p4"]:
		assert_true(bool(StoryState.get_flag(flag, false)), "처방 플래그가 저장되지 않았다: %s" % flag)
	stage.free()


## 1화에서 환자1에게 처방했으면, 약이 잘 들었다며 약을 더 달라고 한다.
## 오늘 처방하지 않으면 "그래도 또 와도 되죠?"로 끝난다.
func test_patient1_follow_up_depends_on_ep1_prescription() -> void:
	StoryState.set_flag("ep1_prescribed_p1", true)
	var stage := _new_stage()
	# 환자3 처방 · 환자1 처방하지 않음
	var spoken: PackedStringArray = await _walk("start", stage, [0, 1])
	assert_true(spoken.has("EP2_P1_RX_01"), "1화에서 처방했는데 처방했을 때 대사가 안 나왔다.")
	assert_false(spoken.has("EP2_P1_NORX_01"))
	assert_true(spoken.has("EP2_P1_THANKS_NORX"))
	assert_false(spoken.has("EP2_P1_THANKS_RX"))
	assert_false(bool(StoryState.get_flag("ep2_prescribed_p1", true)))
	stage.free()


func test_inspect_cues_are_day_2() -> void:
	var stage := _new_stage()
	assert_eq(await _walk("inspect_frame_a", stage), PackedStringArray(["EP2_SYS_FRAME_A"]))
	assert_eq(
		await _walk("inspect_computer", stage, [1, 3]),
		PackedStringArray(["EP2_SYS_COMPUTER", "EP2_SYS_MESSENGER", "EP2_SYS_MESSENGER_2", "EP2_SYS_MESSENGER_3", "EP2_SYS_COMPUTER"])
	)
	stage.free()


func test_morning_chatter_speaks() -> void:
	var stage := _new_stage()
	assert_eq(await _walk("chatter_magazine", stage), PackedStringArray(["EP2_CHAT_MAGAZINE_01", "EP2_CHAT_MAGAZINE_02"]))
	assert_eq(await _walk("chatter_benchd", stage), PackedStringArray(["EP2_CHAT_BENCH_D_01"]))
	stage.free()
