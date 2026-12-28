extends "res://tests/episode_dialogue_checks.gd"
## 3화 대본(ep3.dialogue). 공통 검사는 episode_dialogue_checks.gd, 여기는 3화만의 흐름을 본다.
## 원래 2화였던 대본을 3일차로 옮기고 사용자 수정본을 반영했다(design/requirements/ch1/05-ep3-script.md).


func _lines() -> Script:
	return preload("res://scripts/story/ep3_lines.gd")


func _scene_path() -> String:
	return "res://scenes/ch1/ep3.tscn"


func after_each() -> void:
	StoryState.reset()


func test_source_text_is_registered() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("ko")
	assert_eq(TranslationServer.translate("EP3_P5_03", Localization.DIALOGUE_CONTEXT), "앞으로 어찌 하면 되겠소?")
	TranslationServer.set_locale("en")
	assert_eq(TranslationServer.translate("EP3_P5_03", Localization.DIALOGUE_CONTEXT), "What am I to do from here?")
	TranslationServer.set_locale(previous)


func test_scene_is_episode_3() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("episode"), 3)
	assert_eq(episode.get("next_scene"), "res://scenes/ch1/ep4.tscn", "3화가 끝나면 4화로 넘어가야 한다.")
	episode.free()


## 대본을 처음부터 끝까지 흘려 본다(선택지는 매번 첫 번째: 진료 개시 · "금방 나을 것").
func test_full_run_reaches_end() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage)
	assert_eq(spoken.size(), 19, "대사 줄 수가 달라졌다: %s" % ", ".join(spoken))
	assert_eq(spoken[0], "EP3_ANGELICA_01")
	assert_eq(spoken[spoken.size() - 1], "EP3_SYS_LESS_TIRED")
	assert_eq(spoken.count("EP3_SYS_START_Q"), 1)
	# 프리안 진찰 뒤에는 대본대로 처방 선택 없이 바로 해바라기 알림으로 넘어간다.
	assert_eq(spoken[spoken.find("EP3_FRION_02") + 1], "EP3_NOTICE_SUNBATH")
	assert_eq(stage.calls_named("field"), [
		["EP1_HINT_CLINIC", "call_next"],
		["EP1_HINT_WINDOW", "sun_button"],
		["EP1_HINT_EXIT", "exit_door"],
	])
	# 환자5 진찰만 제한 시간이 걸린 어려운 진찰이다.
	assert_eq(stage.calls_named("minigame"), [[false, "leaf", 8.0], [false, "", 0.0]])
	assert_eq(stage.calls_named("npc_look"), [["Patient", "patient5"], ["Patient", "frion"]])
	assert_eq(stage.calls_named("view_open"), [["sunbathing_day3", 1.2]])
	assert_eq(stage.calls_named("save"), [
		["ep3_s1_morning"], ["ep3_s2_clinic"], ["ep3_s2_sunbathing"], ["ep3_s3_evening"], ["ep3_s4_way_home"],
	])
	# 퇴근하면 병원 문 앞에 서고, 집에서 누울 때까지(roam_end) 마을을 돌아다닌다.
	assert_eq(stage.calls_named("enter"), [["town", "hospital_door"]])
	assert_eq(stage.calls_named("roam"), [["EP3_HINT_TOWN", ""]])
	assert_eq(stage.calls_named("card")[0][2], "EP3_EPISODE_LABEL")
	assert_eq(stage.calls_named("card")[-1][1], "EP3_END")
	assert_eq(StoryState.get_flag("ep3_p5_reply", ""), "fine")
	stage.free()


## 진료 개시에서 "취소"를 고르면 대기실을 걷다가(진료실 문이 켜진다) 다시 묻는다.
func test_cancel_start_walks_lobby_then_asks_again() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage, [1, 0])
	assert_eq(spoken.count("EP3_SYS_START_Q"), 2, "취소한 뒤 다시 묻지 않았다.")
	assert_eq(stage.calls_named("field")[0], ["EP3_HINT_LOBBY", "clinic_door"])
	assert_eq(stage.calls_named("enable")[0], ["exit_door", false], "아침에는 대기실 출입문을 끈다.")
	assert_eq(stage.calls_named("enable")[1], ["clinic_door", true])
	assert_eq(spoken[spoken.size() - 1], "EP3_SYS_LESS_TIRED", "취소한 뒤에도 끝까지 가야 한다.")
	stage.free()


func test_patient5_reply_choice_is_saved() -> void:
	var stage := _new_stage()
	# 진료 개시 다음 선택지가 환자5에게 하는 대답이다.
	await _walk("start", stage, [0, 1])
	assert_eq(StoryState.get_flag("ep3_p5_reply", ""), "unknown")
	stage.free()


func test_inspect_cues_are_day_3() -> void:
	var stage := _new_stage()
	assert_eq(await _walk("inspect_frame_b", stage), PackedStringArray(["EP3_SYS_FRAME_B"]))
	assert_eq(
		await _walk("inspect_computer", stage, [0, 3]),
		PackedStringArray(["EP3_SYS_COMPUTER", "EP3_SYS_PATIENT_LIST", "EP3_SYS_PATIENT_LIST_2", "EP3_SYS_COMPUTER"])
	)
	stage.free()


## 퇴근길: 다른 집은 [개발 중], 지하 연구실은 막혀 있고, 침대에 누우면 하루가 끝난다.
func test_way_home() -> void:
	var stage := _new_stage()
	assert_eq(await _walk("inspect_closed_door", stage), PackedStringArray(["EP3_SYS_CLOSED_DOOR"]))
	await _walk("inspect_lab_door", stage)
	assert_eq(stage.calls_named("block_door").size(), 1, "3화에서는 지하 연구실에 들어갈 수 없다.")
	await _walk("inspect_bed", stage, [1])
	assert_eq(stage.calls_named("roam_end").size(), 0, "더 있겠다고 했는데 하루가 끝났다.")
	await _walk("inspect_bed", stage, [0])
	assert_eq(stage.calls_named("roam_end").size(), 1)
	await _walk("enter_lobby", stage)
	assert_eq(stage.calls_named("crowd"), [[false]], "퇴근한 뒤 병원에는 환자가 없어야 한다.")
	stage.free()


## 대괄호는 Dialogue Manager 가 명령으로 읽을 수 있으므로, 화면에 그대로 나오는지 본다.
func test_in_development_notice_keeps_brackets() -> void:
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(_dialogue, "inspect_closed_door", [{"stage": null}])
	assert_eq(line.text, tr("EP3_SYS_CLOSED_DOOR", Localization.DIALOGUE_CONTEXT))
	assert_string_starts_with(line.text, "[")
