extends GutTest
## 인물 그림 연결 확인. 필드 인물이 꽃 도형으로 남아 있거나, 시트 경로가 틀리면 여기서 잡는다.
## 목록: design/requirements/10-character-assets.md

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")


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

