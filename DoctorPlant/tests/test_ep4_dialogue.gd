extends "res://tests/episode_dialogue_checks.gd"
## 4화 대본(ep4.dialogue). 공통 검사는 episode_dialogue_checks.gd, 여기는 4화만의 흐름을 본다.
## 원문: design/requirements/ch1/07-ep4-script.md

const RIGHT_FIVE: Array[String] = ["larimar", "realgar", "unakite", "obsidian", "cinnabar"]


func _lines() -> Script:
	return preload("res://scripts/story/ep4_lines.gd")


func _scene_path() -> String:
	return "res://scenes/ch1/ep4.tscn"


func after_each() -> void:
	StoryState.reset()


func test_scene_is_episode_4_and_last() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("episode"), 4)
	assert_eq(episode.get("next_scene"), "", "4화 다음 화는 아직 없다(끝나면 타이틀).")
	episode.free()


## 대본을 처음부터 끝까지 흘려 본다(선택지는 매번 첫 번째). 방을 돌아다니는 구간의 대사는 아래에서 따로 본다.
func test_full_run_reaches_end() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage)
	assert_eq(spoken[0], "EP4_ANGELICA_01")
	assert_eq(spoken[spoken.size() - 1], "EP4_P6_01")
	assert_eq(spoken.count("EP4_SYS_EXAMINE_Q"), 1)
	assert_eq(spoken.count("EP4_SYS_DOSE_Q"), 1)
	assert_eq(stage.calls_named("roam"), [
		["EP4_HINT_STORAGE", "storage"], ["EP4_HINT_SORT", ""],
		["EP4_HINT_HOME", "home"], ["EP4_HINT_LAB", "lab"], ["EP4_HINT_BOOKS", ""],
		["EP4_HINT_REST", ""], ["EP4_HINT_SPARE", ""],
	])
	assert_eq(stage.calls_named("field"), [["EP4_HINT_WINDOW", "home_window"]])
	# 안젤리카 진찰은 3화 환자5(8초)보다 더 어렵다.
	assert_eq(stage.calls_named("minigame"), [[false, "leaf", 6.0]])
	assert_eq(stage.calls_named("npc_look"), [["Patient", "angelica"]])
	assert_eq(stage.calls_named("view_open"), [["angelica_sick", 0.9], ["sunbathing", 1.2], ["reopening", 0.0]])
	assert_eq(stage.calls_named("view_wait").size(), 1, "재개 영상은 끝까지 보여야 한다.")
	assert_eq(stage.calls_named("save").size(), 10)
	assert_eq(stage.calls_named("card")[0][2], "EP4_EPISODE_LABEL")
	assert_eq(stage.calls_named("card")[-1][1], "EP4_END")
	stage.free()


## 진찰 · 투여에서 "취소"를 고르면 대기실을 걷다가 안젤리카에게 다가가 다시 묻는다.
func test_cancel_asks_again() -> void:
	var stage := _new_stage()
	var spoken: PackedStringArray = await _walk("start", stage, [1, 0, 0, 0, 1, 1, 0])
	assert_eq(spoken.count("EP4_SYS_EXAMINE_Q"), 2, "진찰을 취소한 뒤 다시 묻지 않았다.")
	assert_eq(spoken.count("EP4_SYS_DOSE_Q"), 3, "투여를 취소한 뒤 다시 묻지 않았다.")
	assert_eq(stage.calls_named("field").count(["EP4_HINT_ASK_AGAIN", "angelica"]), 3)
	assert_eq(spoken[spoken.size() - 1], "EP4_P6_01", "취소한 뒤에도 끝까지 가야 한다.")
	stage.free()


# ── 약물 보관실 ───────────────────────────────────────────────────────

func test_pick_up_and_put_back() -> void:
	var stage := _new_stage()
	for id: String in Medicine.ids():
		assert_eq(await _walk("inspect_med_%s" % id, stage, [1]), PackedStringArray(["EP4_MEDICINE"]))
	assert_eq(stage.held_count(), 0, "그냥 두었는데 집었다.")
	for id: String in RIGHT_FIVE:
		await _walk("inspect_med_%s" % id, stage, [0])
	assert_eq(stage.held_count(), 5)
	# 여섯 번째는 집을 수 없다.
	assert_eq(await _walk("inspect_med_mica", stage, [0]), PackedStringArray(["EP4_MEDICINE", "EP4_X_HANDS_FULL"]))
	assert_eq(stage.held_count(), 5)
	assert_eq(await _walk("inspect_med_larimar", stage, [0]), PackedStringArray(["EP4_X_EMPTY_SLOT"]))
	assert_eq(stage.held_count(), 4, "도로 꽂아 둔 약을 아직 들고 있다.")
	stage.free()


## 대사에 약 이름 · 효과 · 도형이 실제로 끼워 넣어진다.
func test_medicine_line_is_filled_in() -> void:
	var stage := _new_stage()
	var previous: String = TranslationServer.get_locale()
	for locale: String in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		for id: String in Medicine.ids():
			var line: DialogueLine = await DialogueManager.get_next_dialogue_line(
				_dialogue, "inspect_med_%s" % id, [{"stage": stage}]
			)
			for part: String in [tr(Medicine.name_key(id)), tr(Medicine.effect_key(id)), Medicine.shapes(id)]:
				assert_string_contains(line.text, part)
			assert_false(line.text.contains("{{"), line.text)
	TranslationServer.set_locale(previous)
	stage.free()


func test_table_accepts_only_the_newest_five() -> void:
	StoryState.set_flag("ep4_phase", "sort")
	var stage := _new_stage()
	assert_eq(await _walk("inspect_storage_table", stage), PackedStringArray(["EP4_X_TABLE_EMPTY"]))
	for id: String in ["larimar", "realgar", "unakite", "obsidian", "spinel"]:
		stage.look_at_medicine(id)
		stage.take()
	assert_eq(await _walk("inspect_storage_table", stage), PackedStringArray(["EP4_X_PLACE_Q", "EP4_X_SORT_WRONG"]))
	assert_eq(stage.held_count(), 0, "틀리면 약이 진열랙으로 돌아가야 한다.")
	assert_eq(await _walk("inspect_storage_exit", stage), PackedStringArray(["EP4_X_NOT_SORTED"]))
	assert_eq(stage.calls_named("roam_end").size(), 0)
	for id: String in RIGHT_FIVE:
		stage.look_at_medicine(id)
		stage.take()
	assert_eq(
		await _walk("inspect_storage_table", stage),
		PackedStringArray(["EP4_X_PLACE_Q", "EP4_X_SORT_RIGHT", "EP4_X_SORT_GLASS"])
	)
	# 정리를 마치고 나서려 하면 트럭 소리가 나고 다음 장면으로 간다.
	assert_eq(await _walk("inspect_storage_exit", stage), PackedStringArray(["EP4_SYS_TRUCK"]))
	assert_eq(stage.calls_named("roam_end").size(), 1)
	assert_has(stage.calls, ["sfx", "truck"])
	stage.free()


## 필기노트의 '피부'를 읽어야 조합할 수 있고, 조합에 성공하면 전화가 울리고, 전화를 받으면 구간이 끝난다.
func test_notes_then_mix_then_phone() -> void:
	StoryState.set_flag("ep4_phase", "lab")
	var stage := _new_stage()
	assert_eq(await _walk("inspect_storage_table", stage), PackedStringArray(["EP4_X_TABLE_WAIT"]))
	# 펼쳐본다 → 1.기관지 → 2.신경계열 → 3.피부
	var read: PackedStringArray = await _walk("inspect_book_notes", stage, [0, 0, 1, 2])
	assert_eq(read[read.size() - 1], "EP4_X_NIGHT")
	assert_eq(StoryState.get_flag("ep4_phase", ""), "mix")
	assert_has(stage.calls, ["tint", "evening", -1.0])
	assert_does_not_have(Array(await _walk("inspect_book_notes", stage, [0, 2])), "EP4_X_RECIPE", "두 번 떠올렸다.")

	stage.panel_answers = [false, true]
	assert_eq(await _walk("inspect_storage_table", stage), PackedStringArray(["EP4_X_MIX_Q"]))
	assert_eq(StoryState.get_flag("ep4_phase", ""), "mix", "조합에 실패하면 그대로여야 한다.")
	assert_eq(await _walk("inspect_storage_table", stage), PackedStringArray(["EP4_X_MIX_Q", "EP4_SYS_DEFINE"]))
	assert_eq(stage.calls_named("minigame"), [[false, "measure", 0.0]])
	assert_has(stage.calls, ["amb_start", "phone_ring", -8.0])
	await _walk("enter_lobby", stage)
	assert_has(stage.calls, ["enable", "phone", true])
	await _walk("inspect_exit_door", stage)
	assert_eq(stage.calls_named("block_door").size(), 1, "전화를 받기 전에는 병원을 나갈 수 없다.")

	var call: PackedStringArray = await _walk("inspect_phone", stage)
	assert_eq(call[0], "EP4_ANGELICA_15")
	assert_eq(call[call.size() - 1], "EP4_ANGELICA_18")
	assert_has(stage.calls, ["amb_stop", "phone_ring"])
	assert_eq(stage.calls_named("roam_end").size(), 1)
	stage.free()


## 자료를 찾은 뒤(mix) · 치료제를 만든 뒤(phone)에도 돌아다니는 방마다 켜진 지점이 모두 반응한다.
func test_every_point_answers_after_the_recipe() -> void:
	for phase: String in ["mix", "phone"]:
		for room_id: String in ["lab", "lobby"]:
			StoryState.set_flag("ep4_phase", phase)
			var stage := _new_stage()
			stage.open_room(room_id)
			await _walk("enter_%s" % room_id, stage) if _dialogue.cues.has("enter_%s" % room_id) else null
			var dead: PackedStringArray = await _dead_points({
				"room": room_id, "points": stage.points, "exit": "", "walks": true, "until": "",
			})
			assert_eq(dead.size(), 0, "[%s] 반응이 없는 지점: %s" % [phase, ", ".join(dead)])
			stage.free()


## 진찰 · 투여를 미루고 걷는 동안에는 안젤리카만, 해바라기 전에는 창만 조사할 수 있다. 끝나면 문이 다시 열린다.
func test_doors_are_closed_while_waiting() -> void:
	var stage := _new_stage()
	await _walk("start", stage, [1, 0])
	var enables: Array = stage.calls_named("enable")
	for door: String in ["exit_door", "home_exit"]:
		assert_gt(enables.find([door, false]), -1, "%s 를 끄지 않았다." % door)
		assert_gt(enables.rfind([door, true]), enables.rfind([door, false]), "%s 를 다시 켜지 않았다." % door)
	stage.free()


# ── 개발자용 건너뛰기(DevSkip) ────────────────────────────────────────

## 약을 고르고 만드는 구간에서만 켜진다.
func test_dev_skip_is_on_only_while_making_medicine() -> void:
	var stage := _new_stage()
	await _walk("start", stage)
	var on: bool = false
	var skippable: PackedStringArray = []
	for entry: Array in stage.calls:
		if entry[0] == "dev_skippable":
			on = entry[1]
		elif entry[0] == "roam" and on:
			skippable.append(entry[1])
			# 자료를 찾는 구간은 치료제를 만들면 대본이 끈다(define_made). 여기서는 돌아다니지 않으므로 직접 끈다.
			on = on and entry[1] != "EP4_HINT_BOOKS"
	assert_eq(skippable, PackedStringArray(["EP4_HINT_SORT", "EP4_HINT_BOOKS", "EP4_HINT_SPARE"]))
	stage.free()


func test_dev_skip_finishes_each_step() -> void:
	StoryState.set_flag("ep4_phase", "sort")
	var stage := _new_stage()
	stage.look_at_medicine("spinel")
	stage.take()
	assert_eq(await _walk("inspect_dev_skip", stage), PackedStringArray(["EP4_SYS_TRUCK"]))
	assert_true(stage.right_keep(), "바른 다섯 병이 테이블에 없다.")
	assert_eq(stage.held_count(), 0, "들고 있던 약이 남았다.")
	assert_eq(stage.calls_named("roam_end").size(), 1)
	stage.free()

	for phase: String in ["lab", "mix"]:
		StoryState.set_flag("ep4_phase", phase)
		stage = _new_stage()
		assert_eq(await _walk("inspect_dev_skip", stage), PackedStringArray(["EP4_SYS_DEFINE"]))
		assert_eq(StoryState.get_flag("ep4_phase", ""), "phone")
		assert_has(stage.calls, ["enter", "lobby", "storage_door"])
		assert_has(stage.calls, ["amb_start", "phone_ring", -8.0])
		assert_eq(stage.calls_named("dev_skippable"), [[false]], "치료제를 만든 뒤에는 건너뛸 것이 없다.")
		assert_eq(stage.calls_named("roam_end").size(), 0, "전화를 받아야 끝난다.")
		stage.free()

	StoryState.set_flag("ep4_phase", "spare")
	stage = _new_stage()
	await _walk("inspect_dev_skip", stage)
	assert_eq(stage.calls_named("roam_end").size(), 1)
	stage.free()


func test_spare_dose_ends_the_section() -> void:
	StoryState.set_flag("ep4_phase", "spare")
	var stage := _new_stage()
	await _walk("inspect_storage_exit", stage)
	assert_eq(stage.calls_named("block_door").size(), 1)
	await _walk("inspect_storage_table", stage)
	assert_eq(stage.calls_named("minigame"), [[false, "measure", 0.0]])
	assert_eq(stage.calls_named("roam_end").size(), 1)
	stage.free()


# ── 집 · 지하 연구실 ──────────────────────────────────────────────────

func test_lab_door_needs_the_code_once() -> void:
	StoryState.set_flag("ep4_phase", "home")
	var stage := _new_stage()
	assert_eq(await _walk("inspect_lab_door", stage), PackedStringArray(["EP4_X_LAB_SUN_FIRST"]))
	assert_eq(stage.calls_named("block_door").size(), 1)
	StoryState.set_flag("ep4_phase", "lab")
	stage.panel_answers = [false, true]
	assert_eq(await _walk("inspect_lab_door", stage), PackedStringArray(["EP4_X_LAB_LOCKED", "EP4_X_LAB_FORGOT"]))
	assert_eq(stage.calls_named("block_door").size(), 2, "번호가 틀리면 들어갈 수 없다.")
	assert_eq(await _walk("inspect_lab_door", stage), PackedStringArray(["EP4_X_LAB_LOCKED", "EP4_X_LAB_UNLOCKED"]))
	assert_eq(await _walk("inspect_lab_door", stage), PackedStringArray(), "한 번 연 문은 그냥 지나가야 한다.")
	assert_eq(stage.calls_named("block_door").size(), 2)
	stage.free()


## 병원 메신저의 내 상태 메시지가 지하 연구실 비밀번호와 같아야 한다.
func test_messenger_shows_the_lab_code() -> void:
	var stage := _new_stage()
	# 원내 메신저 → 내 프로필 → 뒤로 → 닫는다
	assert_has(Array(await _walk("inspect_computer", stage, [1, 0, 3, 3])), "EP4_SYS_STATUS")
	var keypad: Node = (load(EPISODE_PLAYER.PANELS["keypad"]) as PackedScene).instantiate()
	var shown: String = String(_lines().DIALOGUE["en"]["EP4_SYS_STATUS"])
	var digits: String = ""
	for letter: String in shown:
		if letter.is_valid_int():
			digits += letter
	assert_eq(digits, String(keypad.get("code")))
	keypad.free()
	stage.free()


func test_bed_only_after_the_call() -> void:
	StoryState.set_flag("ep4_phase", "lab")
	var stage := _new_stage()
	await _walk("inspect_bed", stage)
	assert_eq(stage.calls_named("roam_end").size(), 0)
	StoryState.set_flag("ep4_phase", "rest")
	await _walk("inspect_bed", stage, [0])
	assert_eq(stage.calls_named("roam_end").size(), 1)
	stage.free()
