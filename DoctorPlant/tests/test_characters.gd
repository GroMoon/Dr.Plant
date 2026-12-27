extends GutTest
## 인물 그림 연결 확인. 필드 인물이 꽃 도형으로 남아 있거나, 원화 경로가 틀리면 여기서 잡는다.
## 목록: design/requirements/10-character-assets.md

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")
## 원화가 없어도 되는 화자. 이름 없는 환자는 "환자"로 시작한다.
const NO_PORTRAIT: PackedStringArray = ["SYSTEM", "알림", "폐기물 수거업체 직원"]


func test_every_room_figure_has_a_sheet() -> void:
	var missing: PackedStringArray = []
	for path: String in EPISODE_PLAYER.ROOMS.values():
		var room: FieldRoom = (load(path) as PackedScene).instantiate()
		var figures: Array[Node2D] = room.figures()
		var npcs: Node = room.get_node_or_null("Npcs")
		if npcs != null:
			for child: Node in npcs.get_children():
				figures.append(child as Node2D)
		for figure: Node2D in figures:
			if figure is PlantFigure and (figure as PlantFigure).sprite_sheet == null:
				missing.append("%s/%s" % [path.get_file(), figure.name])
		room.free()
	assert_eq(missing.size(), 0, "스프라이트 시트 없이 도형으로 그려지는 인물: %s" % ", ".join(missing))


func test_look_sheets_exist() -> void:
	for look: String in EPISODE_PLAYER.LOOKS.keys():
		var path: String = String(EPISODE_PLAYER.LOOKS[look])
		assert_true(ResourceLoader.exists(path), "%s 시트가 없다: %s" % [look, path])


func test_portraits_exist() -> void:
	for speaker: String in CharacterArt.PORTRAITS.keys():
		assert_not_null(CharacterArt.portrait(speaker), "%s 원화가 없다: %s" % [speaker, CharacterArt.PORTRAITS[speaker]])


## 대본에 나오는 이름 있는 화자는 모두 대사창에 원화가 뜬다.
func test_named_speakers_have_portraits() -> void:
	var missing: PackedStringArray = []
	for table: Script in Localization.EPISODE_TABLES:
		var path: String = String(table.get_script_constant_map().get("DIALOGUE_PATH", ""))
		if path.is_empty():
			continue
		var dialogue: DialogueResource = load(path)
		for speaker: String in dialogue.character_names:
			if NO_PORTRAIT.has(speaker) or speaker.begins_with("환자"):
				continue
			if CharacterArt.portrait(speaker) == null and not missing.has(speaker):
				missing.append(speaker)
	assert_eq(missing.size(), 0, "원화가 없는 화자: %s" % ", ".join(missing))


func test_dialogue_box_shows_portrait_only_for_named_speakers() -> void:
	var box: DialogueBox = (load("res://scenes/ui/dialogue_box.tscn") as PackedScene).instantiate()
	add_child_autofree(box)
	var line := DialogueLine.new()
	line.character = "프리안"
	line.text = "안녕하세요"
	box.show_line(line)
	var portrait: Control = box.get_node("Box/Margin/Content/Portrait")
	assert_true(portrait.visible, "이름 있는 화자인데 얼굴창이 안 보인다.")
	line.character = "SYSTEM"
	box.show_line(line)
	assert_false(portrait.visible, "SYSTEM 대사에 얼굴창이 보인다.")
