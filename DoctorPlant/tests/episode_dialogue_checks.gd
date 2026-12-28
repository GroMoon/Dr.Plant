extends GutTest
## 에피소드 대본(.dialogue)과 번역 테이블 · 연출 명령 · 씬이 서로 맞는지 확인하는 공통 검사.
## Dialogue Manager 는 `$> stage.xxx()` 가 실제로 있는지, 번역이 빠졌는지를 컴파일 때 알려주지 않는다.
##
## 화별 테스트(test_ep<N>_dialogue.gd)가 이 스크립트를 상속해 _lines() · _scene_path() 를 정하면
## 아래 test_ 검사가 그 화에 대해 돈다. 파일 이름이 test_ 로 시작하지 않아 이 스크립트 자체는 실행되지 않는다.

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")
const RECORDING_STAGE: Script = preload("res://tests/recording_stage.gd")
const STAGE_CALL_PATTERN: String = "\\$>\\s*stage\\.(\\w+)\\("
const NPC_CALL_PATTERN: String = "\\$>\\s*stage\\.(?:npc|npc_at|npc_look)\\(\"(\\w+)\""
const ENABLE_CALL_PATTERN: String = "\\$>\\s*stage\\.(?:enable|place)\\(\"(\\w+)\""

var _dialogue: DialogueResource = null


## 화별 문자열 테이블(scripts/story/ep<N>_lines.gd).
func _lines() -> Script:
	return null


## 화 씬 경로(scenes/ch1/ep<N>.tscn).
func _scene_path() -> String:
	return ""


func before_all() -> void:
	_dialogue = load(_lines().DIALOGUE_PATH)


func test_dialogue_loads() -> void:
	assert_not_null(_dialogue, "대본을 불러오지 못했다: %s" % _lines().DIALOGUE_PATH)
	assert_true(_dialogue.cues.has("start"), "대본에 ~ start 가 없다.")


func test_every_line_has_english() -> void:
	var english: Dictionary = _lines().DIALOGUE["en"]
	var missing: PackedStringArray = []
	for id: String in _static_ids():
		if not english.has(id):
			missing.append(id)
	assert_eq(missing.size(), 0, "영어 번역이 없는 대사: %s" % ", ".join(missing))


func test_every_speaker_has_english() -> void:
	var english: Dictionary = _lines().DIALOGUE["en"]
	var missing: PackedStringArray = []
	for speaker: String in _dialogue.character_names:
		if not english.has(speaker):
			missing.append(speaker)
	assert_eq(missing.size(), 0, "영어 이름이 없는 화자: %s" % ", ".join(missing))


func test_no_unused_english() -> void:
	var used: PackedStringArray = _static_ids()
	used.append_array(_dialogue.character_names)
	var unused: PackedStringArray = []
	for key: String in _lines().DIALOGUE["en"].keys():
		if not used.has(key):
			unused.append(key)
	assert_eq(unused.size(), 0, "대본에 없는 번역 키: %s" % ", ".join(unused))


## 대사 키는 번역에 쓰이므로 다른 화의 대본과도 겹치면 안 된다.
func test_ids_are_unique_across_episodes() -> void:
	var mine: PackedStringArray = _static_ids()
	var clashes: PackedStringArray = []
	for table: Script in Localization.EPISODE_TABLES:
		var path: String = String(table.get_script_constant_map().get("DIALOGUE_PATH", ""))
		if path.is_empty() or path == _lines().DIALOGUE_PATH:
			continue
		for id: String in _static_ids(load(path)):
			if mine.has(id):
				clashes.append(id)
	assert_eq(clashes.size(), 0, "다른 화 대본과 겹치는 대사 키: %s" % ", ".join(clashes))


func test_stage_calls_exist() -> void:
	var methods: PackedStringArray = []
	for method: Dictionary in EPISODE_PLAYER.get_script_method_list():
		methods.append(String(method["name"]))
	var unknown: PackedStringArray = []
	for method_name: String in _matches(STAGE_CALL_PATTERN):
		if not methods.has(method_name) and not unknown.has(method_name):
			unknown.append(method_name)
	assert_gt(_matches(STAGE_CALL_PATTERN).size(), 0, "대본에서 연출 명령을 하나도 찾지 못했다.")
	assert_eq(unknown.size(), 0, "EpisodePlayer 에 없는 연출 명령: %s" % ", ".join(unknown))


func test_scene_uses_dialogue() -> void:
	var episode: Node = (load(_scene_path()) as PackedScene).instantiate()
	assert_eq(episode.get("dialogue"), _dialogue, "%s 에 대본이 연결되어 있지 않다." % _scene_path())
	assert_eq(episode.get("scene_path"), _scene_path(), "저장할 씬 경로가 씬 파일과 다르다.")
	episode.free()


## npc · npc_look 의 id 가 틀리면 경고만 나고 인물이 안 보일 뿐이므로 여기서 잡는다.
func test_npc_ids_exist_in_rooms() -> void:
	var ids: PackedStringArray = []
	for path: String in EPISODE_PLAYER.ROOMS.values():
		var room: FieldRoom = (load(path) as PackedScene).instantiate()
		for figure: Node2D in room.figures():
			ids.append(String(figure.name))
		room.free()
	var unknown: PackedStringArray = []
	for id: String in _matches(NPC_CALL_PATTERN):
		if not ids.has(id) and not unknown.has(id):
			unknown.append(id)
	assert_eq(unknown.size(), 0, "어느 방에도 없는 NPC: %s" % ", ".join(unknown))


func test_enable_ids_exist_in_rooms() -> void:
	var ids: PackedStringArray = _interactable_ids()
	var unknown: PackedStringArray = []
	for id: String in _matches(ENABLE_CALL_PATTERN):
		if not ids.has(id) and not unknown.has(id):
			unknown.append(id)
	assert_eq(unknown.size(), 0, "어느 방에도 없는 조사 지점: %s" % ", ".join(unknown))


## inspect_<id> 구간 이름이 틀리면 조사해도 대사가 안 나올 뿐 오류가 없으므로 여기서 잡는다.
func test_inspect_cues_match_interactables() -> void:
	var ids: PackedStringArray = _interactable_ids()
	var orphans: PackedStringArray = []
	for cue: String in _dialogue.cues.keys():
		if cue.begins_with(EPISODE_PLAYER.INSPECT_CUE_PREFIX):
			var id: String = cue.trim_prefix(EPISODE_PLAYER.INSPECT_CUE_PREFIX)
			if not ids.has(id) and id != DevSkip.POINT_ID:
				orphans.append(cue)
	assert_eq(orphans.size(), 0, "어느 방에도 없는 조사 지점의 구간: %s" % ", ".join(orphans))


## chatter_<이름> 구간 이름이 틀리면 말풍선이 안 뜰 뿐 오류가 없으므로 여기서 잡는다.
func test_chatter_cues_match_figures() -> void:
	var cues: PackedStringArray = []
	for path: String in EPISODE_PLAYER.ROOMS.values():
		var room: FieldRoom = (load(path) as PackedScene).instantiate()
		for figure: Node2D in room.figures():
			cues.append(EPISODE_PLAYER.chatter_cue(figure))
		room.free()
	var orphans: PackedStringArray = []
	for cue: String in _dialogue.cues.keys():
		if cue.begins_with(EPISODE_PLAYER.CHATTER_CUE_PREFIX) and not cues.has(cue):
			orphans.append(cue)
	assert_eq(orphans.size(), 0, "어느 방에도 없는 인물의 혼잣말 구간: %s" % ", ".join(orphans))


## 조작 구간에서 켜져 있는 조사 지점은 모두 반응해야 한다. 대사(inspect_<id>)도 없고 나가는 지점도 문도 아니면
## 머리 위에 "!"만 뜨고 아무 일도 일어나지 않는다. 걸어서 방을 드나드는 구간은 갈 수 있는 방을 모두 본다.
func test_every_enabled_point_answers() -> void:
	# 선택지는 첫 번째만 고르는 길과, 묻는 곳마다 한 번씩 물러서는 길을 함께 본다.
	for picks: Array[int] in [[] as Array[int], [1] as Array[int], [1, 0, 0, 0, 1] as Array[int]]:
		StoryState.reset()
		var stage := _new_stage()
		await _walk("start", stage, picks)
		assert_gt(stage.sections.size(), 0, "조작 구간이 하나도 없다.")
		for section: Dictionary in stage.sections:
			_restore_flags(section["flags"])
			var dead: PackedStringArray = await _dead_points(section)
			assert_eq(dead.size(), 0, "[%s] 켜져 있는데 반응이 없는 지점: %s" % [section["hint"], ", ".join(dead)])
		stage.free()
	StoryState.reset()


# ── 도우미 ────────────────────────────────────────────────────────────

## 조작 구간에서 켜져 있는데 반응이 없는 지점("방:지점"). 문은 건너편 방까지 따라가 본다.
func _dead_points(section: Dictionary) -> PackedStringArray:
	var flags: Dictionary = StoryState.flags()
	var dead: PackedStringArray = []
	var waiting: Array = [[section["room"], section["points"]]]
	var seen: Array[String] = [section["room"]]
	while not waiting.is_empty():
		var here: Array = waiting.pop_front()
		for id: String in (here[1] as Dictionary).keys():
			if not here[1][id] or id == section["exit"]:
				continue
			var link: Array = EPISODE_PLAYER.DOORS.get(id, []) if section["walks"] else []
			var cue: String = EPISODE_PLAYER.INSPECT_CUE_PREFIX + id
			if not _dialogue.cues.has(cue) and link.is_empty():
				dead.append("%s:%s" % [here[0], id])
			# 도착하면 구간이 끝나는 방에서는 아직 조작하지 않는다.
			if link.is_empty() or seen.has(link[0]) or link[0] == section["until"]:
				continue
			var stage := _new_stage()
			# 대본이 막는 문(block_door) 건너편은 갈 수 없는 방이다.
			if _dialogue.cues.has(cue):
				await _walk(cue, stage)
				_restore_flags(flags)
			if not stage.calls_named("block_door").is_empty():
				stage.free()
				continue
			seen.append(link[0])
			stage.open_room(link[0])
			if _dialogue.cues.has(EPISODE_PLAYER.ENTER_CUE_PREFIX + String(link[0])):
				await _walk(EPISODE_PLAYER.ENTER_CUE_PREFIX + String(link[0]), stage)
			waiting.append([link[0], stage.points.duplicate()])
			stage.free()
			_restore_flags(flags)
	return dead


func _restore_flags(flags: Dictionary) -> void:
	StoryState.reset()
	for flag: String in flags.keys():
		StoryState.set_flag(flag, flags[flag])


func _new_stage() -> RECORDING_STAGE:
	return RECORDING_STAGE.new()


## cue 부터 끝까지 진행하며 나온 대사의 ID 를 순서대로 돌려준다. 대기(wait)는 기다리지 않는다.
## 선택지는 picks 에 적힌 번호를 차례로 고르고, 다 쓰면 첫 번째를 고른다.
## 번호는 화면에 보이는 선택지 기준이다(ChoiceBox 처럼 조건이 맞지 않는 [if ... /] 선택지는 뺀다).
func _walk(cue: String, stage: EpisodePlayer, picks: Array[int] = []) -> PackedStringArray:
	var states: Array = [{"stage": stage}]
	var spoken: PackedStringArray = []
	var remaining: Array[int] = picks.duplicate()
	var behaviour := DMConstants.MutationBehaviour.DoNotWait
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(_dialogue, cue, states, behaviour)
	while line != null:
		spoken.append(line.static_id)
		var next_id: String = line.next_id
		if not line.responses.is_empty():
			var shown: Array = line.responses.filter(func(response: DialogueResponse) -> bool: return response.is_allowed)
			var pick: int = remaining.pop_front() if not remaining.is_empty() else 0
			next_id = (shown[pick] as DialogueResponse).next_id
		line = await DialogueManager.get_next_dialogue_line(_dialogue, next_id, states, behaviour)
	return spoken


## 대본의 대사 키. dialogue 를 비우면 이 화의 대본.
func _static_ids(dialogue: DialogueResource = null) -> PackedStringArray:
	if dialogue == null:
		dialogue = _dialogue
	var ids: PackedStringArray = []
	for line: Dictionary in dialogue.lines.values():
		if line.has("static_id"):
			ids.append(String(line["static_id"]))
	return ids


## 대본 원문에서 정규식 첫 번째 묶음에 걸린 것들.
func _matches(pattern: String) -> PackedStringArray:
	var regex := RegEx.create_from_string(pattern)
	var text: String = FileAccess.get_file_as_string(_lines().DIALOGUE_PATH)
	var found: PackedStringArray = []
	for match_result: RegExMatch in regex.search_all(text):
		found.append(match_result.get_string(1))
	return found


func _interactable_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for path: String in EPISODE_PLAYER.ROOMS.values():
		var room: Node = (load(path) as PackedScene).instantiate()
		for node: Node in room.find_children("*", "Area2D"):
			if node is Interactable:
				ids.append((node as Interactable).id)
		room.free()
	return ids
