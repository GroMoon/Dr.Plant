extends GutTest
## 필드 인물(PlantFigure) 스프라이트: 방에 넣은 시트가 규격(칸 64x96, 8열 5행)에 맞고
## 방향별 애니메이션이 만들어지는지 확인한다.

const ROOMS: Array[String] = [
	"res://scenes/field/room_lobby.tscn",
	"res://scenes/field/room_clinic.tscn",
]
const SHEET_SIZE: Vector2i = Vector2i(512, 480)
const ANIMATIONS: Array[StringName] = [
	&"idle_down", &"idle_up", &"idle_left", &"idle_right",
	&"walk_down", &"walk_up", &"walk_left", &"walk_right",
]


func test_room_figures_use_valid_sheets() -> void:
	var checked: int = 0
	for path: String in ROOMS:
		var room := (load(path) as PackedScene).instantiate() as FieldRoom
		add_child_autofree(room)
		for figure: Node2D in room.figures():
			var plant := figure as PlantFigure
			if plant == null or plant.sprite_sheet == null:
				continue
			checked += 1
			var label: String = "%s/%s" % [path.get_file(), figure.name]
			assert_eq(Vector2i(plant.sprite_sheet.get_size()), SHEET_SIZE, "시트 크기가 규격과 다르다: %s" % label)
			var sprite := plant.get_node_or_null("Sprite") as AnimatedSprite2D
			assert_not_null(sprite, "스프라이트가 만들어지지 않았다: %s" % label)
			if sprite == null:
				continue
			for animation: StringName in ANIMATIONS:
				assert_true(sprite.sprite_frames.has_animation(animation), "%s 에 %s 가 없다" % [label, animation])
			assert_eq(sprite.sprite_frames.get_frame_count(&"walk_left"), 8)
			assert_eq(sprite.sprite_frames.get_frame_count(&"idle_down"), 8)
			assert_lt(plant.head_top(), -80.0, "말풍선이 머리에 묻힌다: %s" % label)
	assert_eq(checked, 10, "스프라이트를 쓰는 인물 수가 달라졌다.")


func test_facing_and_walking_switch_animation() -> void:
	var plant := PlantFigure.new()
	plant.sprite_sheet = load("res://assets/characters/sprite/npc_extra_01_tmp.png")
	add_child_autofree(plant)
	var sprite := plant.get_node("Sprite") as AnimatedSprite2D
	assert_eq(sprite.animation, &"idle_down")
	plant.facing = "left"
	assert_eq(sprite.animation, &"idle_left")
	plant.walking = true
	assert_eq(sprite.animation, &"walk_left")


func test_shape_figure_still_draws_without_sheet() -> void:
	var plant := PlantFigure.new()
	plant.figure_scale = 1.6
	add_child_autofree(plant)
	assert_null(plant.get_node_or_null("Sprite"))
	assert_almost_eq(plant.head_top(), -58.0 * 1.6, 0.01)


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
