extends GutTest
## 필드 인물 스프라이트 규격(칸 64x96, 8열 5행)과 의사 앉은 자세를 확인한다.

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")
const SHEET_SIZE: Vector2i = Vector2i(512, 480)


func test_room_and_look_sheets_match_layout() -> void:
	var sheets: Dictionary = {}
	for path: String in EPISODE_PLAYER.ROOMS.values():
		var room: FieldRoom = (load(path) as PackedScene).instantiate()
		var figures: Array[Node2D] = room.figures()
		var npcs: Node = room.get_node_or_null("Npcs")
		if npcs != null:
			for child: Node in npcs.get_children():
				figures.append(child as Node2D)
		for figure: Node2D in figures:
			var plant := figure as PlantFigure
			if plant != null and plant.sprite_sheet != null:
				sheets["%s/%s" % [path.get_file(), figure.name]] = plant.sprite_sheet
		room.free()
	for look: String in EPISODE_PLAYER.LOOKS.keys():
		sheets["LOOKS/%s" % look] = load(String(EPISODE_PLAYER.LOOKS[look]))
	assert_gt(sheets.size(), 0)
	for label: String in sheets.keys():
		var sheet: Texture2D = sheets[label]
		assert_eq(Vector2i(sheet.get_size()), SHEET_SIZE, "시트 크기가 규격과 다르다: %s" % label)


## 대기실 행인은 모두 다른 그림이다.
func test_lobby_crowd_has_no_duplicates() -> void:
	var room: FieldRoom = (load("res://scenes/field/room_lobby.tscn") as PackedScene).instantiate()
	var seen: Dictionary = {}
	for figure: Node2D in room.figures():
		var plant := figure as PlantFigure
		if plant == null or plant.sprite_sheet == null:
			continue
		var path: String = plant.sprite_sheet.resource_path
		assert_false(seen.has(path), "대기실에 같은 그림이 있다: %s · %s" % [seen.get(path, ""), figure.name])
		seen[path] = figure.name
	room.free()


func test_player_sits_and_stands_up() -> void:
	var player := (load("res://scenes/field/field_player.tscn") as PackedScene).instantiate() as FieldPlayer
	add_child_autofree(player)
	var sprite := player.get_node("Sprite") as AnimatedSprite2D
	assert_eq(sprite.sprite_frames.get_frame_count(&"sit"), 8)
	player.set_sitting(true)
	assert_true(player.is_sitting())
	assert_eq(sprite.animation, &"sit")
	player.set_sitting(false)
	assert_eq(sprite.animation, &"idle_down")
