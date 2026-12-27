extends GutTest
## 필드 인물 스프라이트 규격(SpriteSheetFrames)과 의사 앉은 자세를 확인한다.

const EPISODE_PLAYER: Script = preload("res://scripts/story/episode_player.gd")
## 쓰는 시트 크기 → 열 수. 임시 시트(_tmp)는 칸 64x96, 정식 시트는 칸 128x192.
const SHEET_COLUMNS: Dictionary = {Vector2i(512, 480): 8, Vector2i(768, 960): 6}
const SPRITE_DIR: String = "res://assets/characters/sprite/"
## 정식 시트. 아직 게임에 안 나오는 인물도 규격은 맞춰 둔다.
const FINAL_SHEETS: PackedStringArray = [
	"doctor", "frion", "eden", "candle", "clytie", "clytie_red", "moon_priest", "npc_grass_ear", "npc_grass_blade",
	"gria", "angelica_tmp", "npc_fern", "npc_cotton", "npc_dandelion", "npc_hydrangea", "npc_pine", "npc_maple", "npc_bamboo",
	"npc_leek", "npc_ginkgo", "npc_sunflower", "npc_grass_muhly", "npc_grass_long", "npc_grass_bush",
]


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
		var size := Vector2i(sheet.get_size())
		assert_true(SHEET_COLUMNS.has(size), "시트 크기가 규격과 다르다: %s %s" % [label, size])
		assert_eq(SpriteSheetFrames.columns_of(sheet), int(SHEET_COLUMNS.get(size, 0)), "열 수를 잘못 알아냈다: %s" % label)


## 정식 시트는 빈 칸이 없고, 행마다 발끝 높이가 같다(걸을 때 위아래로 튀지 않는다).
func test_final_sheets_have_no_empty_cell_and_level_feet() -> void:
	for sheet_name: String in FINAL_SHEETS:
		var image: Image = (load(SPRITE_DIR + sheet_name + ".png") as Texture2D).get_image()
		assert_eq(image.get_size(), Vector2i(768, 960), sheet_name)
		for row: int in 5:
			var feet: PackedInt32Array = []
			for column: int in 6:
				var cell: Image = image.get_region(Rect2i(column * 128, row * 192, 128, 192))
				var used: Rect2i = cell.get_used_rect()
				assert_gt(used.size.y, 140, "%s %d행 %d열이 비었거나 잘렸다" % [sheet_name, row, column])
				feet.append(used.end.y)
			var sorted: PackedInt32Array = feet.duplicate()
			sorted.sort()
			assert_lte(sorted[5] - sorted[0], 4, "%s %d행 발끝 높이가 고르지 않다: %s" % [sheet_name, row, feet])


## 칸 해상도가 달라도 게임에서는 같은 크기 · 같은 발 위치로 그려진다.
func test_sheet_resolution_does_not_change_drawn_size() -> void:
	var final_sheet: Texture2D = load(SPRITE_DIR + "doctor.png")
	var tmp_sheet: Texture2D = ImageTexture.create_from_image(Image.create(512, 480, false, Image.FORMAT_RGBA8))
	for sheet: Texture2D in [final_sheet, tmp_sheet]:
		assert_eq(SpriteSheetFrames.frame_size_of(sheet) * SpriteSheetFrames.draw_scale_of(sheet), SpriteSheetFrames.CELL)
	assert_eq(SpriteSheetFrames.filter_of(final_sheet), CanvasItem.TEXTURE_FILTER_LINEAR)
	assert_eq(SpriteSheetFrames.filter_of(tmp_sheet), CanvasItem.TEXTURE_FILTER_NEAREST)
	for sheet: Texture2D in [final_sheet, tmp_sheet]:
		var player := (load("res://scenes/field/field_player.tscn") as PackedScene).instantiate() as FieldPlayer
		player.sprite_sheet = sheet
		player.sit_sheet = null
		player.stand_sheet = null
		add_child_autofree(player)
		var sprite := player.get_node("Sprite") as AnimatedSprite2D
		var drawn: Vector2 = sprite.sprite_frames.get_frame_texture(&"idle_down", 0).get_size() * sprite.scale
		assert_eq(drawn, SpriteSheetFrames.CELL)
		assert_almost_eq(sprite.offset.y * sprite.scale.y, -44.0, 0.01)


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
	assert_eq(sprite.sprite_frames.get_frame_count(&"sit"), SpriteSheetFrames.columns_of(player.sit_sheet, 1))
	assert_eq(
		SpriteSheetFrames.frame_size_of(player.sit_sheet, 1), SpriteSheetFrames.frame_size_of(player.sprite_sheet),
		"앉은 자세 시트의 칸 크기가 서 있는 시트와 다르다"
	)
	player.set_sitting(true)
	assert_true(player.is_sitting())
	assert_eq(sprite.animation, &"sit")
	player.set_sitting(false)
	assert_eq(sprite.animation, &"idle_down")


## 진료실에 앉는 인물은 모두 앉은 자세 시트가 있고, 칸 크기가 서 있는 시트와 같다.
func test_every_patient_look_has_a_seated_sheet() -> void:
	for look: String in EPISODE_PLAYER.LOOKS.keys():
		var path: String = EPISODE_PLAYER.LOOKS[look]
		var sit_path: String = EPISODE_PLAYER.sit_sheet_path(path)
		assert_true(ResourceLoader.exists(sit_path), "앉은 자세 시트가 없다: %s" % sit_path)
		if ResourceLoader.exists(sit_path):
			assert_eq(
				SpriteSheetFrames.frame_size_of(load(sit_path), 1), SpriteSheetFrames.frame_size_of(load(path)), sit_path
			)


func test_clinic_patient_is_seated() -> void:
	var room: FieldRoom = (load("res://scenes/field/room_clinic.tscn") as PackedScene).instantiate()
	add_child_autofree(room)
	var patient := room.get_node("Npcs/Patient") as PlantFigure
	assert_true(patient.is_seated())
	patient.sit_sheet = null
	assert_false(patient.is_seated(), "앉은 그림이 없으면 선 채로 그린다")


## 서 있는 자세 시트가 있으면 위 · 왼쪽 · 오른쪽으로 선 모습은 걷기 첫 칸이 아니라 그 그림이다.
func test_player_stands_with_the_stand_sheet() -> void:
	var player := (load("res://scenes/field/field_player.tscn") as PackedScene).instantiate() as FieldPlayer
	add_child_autofree(player)
	var frames: SpriteFrames = (player.get_node("Sprite") as AnimatedSprite2D).sprite_frames
	assert_eq(SpriteSheetFrames.frame_size_of(player.stand_sheet, 3), SpriteSheetFrames.frame_size_of(player.sprite_sheet))
	for side: String in ["up", "left", "right"]:
		var texture := frames.get_frame_texture(StringName("idle_" + side), 0) as AtlasTexture
		assert_eq(texture.atlas, player.stand_sheet, side)
		assert_eq((frames.get_frame_texture(StringName("walk_" + side), 0) as AtlasTexture).atlas, player.sprite_sheet, side)


## 앉으면 그림이 의자 높이로 내려가고, 일어서면 제자리로 돌아온다.
func test_seated_player_is_lowered_onto_the_chair() -> void:
	var player := (load("res://scenes/field/field_player.tscn") as PackedScene).instantiate() as FieldPlayer
	add_child_autofree(player)
	var sprite := player.get_node("Sprite") as AnimatedSprite2D
	player.set_sitting(true)
	assert_eq(sprite.position, player.sit_offset)
	player.set_sitting(false)
	assert_eq(sprite.position, Vector2.ZERO)
