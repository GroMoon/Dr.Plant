extends GutTest
## 필드 인물 혼잣말(FieldChatter): 말할 때 의사를 따라 쳐다보지 않는다.

const NEAR: float = 60.0


func _talk(home_facing: String, doctor_side: Vector2) -> PlantFigure:
	var person := PlantFigure.new()
	person.name = "Person"
	person.sprite_sheet = load("res://assets/characters/sprite/npc_fern.png")
	person.facing = home_facing
	person.position = Vector2(400, 400)
	add_child_autofree(person)
	var doctor := Node2D.new()
	doctor.position = person.position + doctor_side * NEAR
	add_child_autofree(doctor)
	var chatter := FieldChatter.new()
	add_child_autofree(chatter)
	chatter.setup(doctor, {person: PackedStringArray(["EP1_CHAT_BENCH_A_01"])})
	chatter.set_listening(true)
	await wait_seconds(FieldChatter.START_DELAY + 0.3)
	return person


func test_people_keep_looking_ahead_or_aside_while_talking() -> void:
	for home: String in ["down", "left", "right"]:
		for side: Vector2 in [Vector2.UP, Vector2.LEFT]:
			var person: PlantFigure = await _talk(home, side)
			assert_eq(person.facing, home, "의사 쪽(%s)으로 돌아봤다." % side)


func test_people_with_their_back_turned_glance_aside() -> void:
	var left: PlantFigure = await _talk("up", Vector2.LEFT)
	assert_eq(left.facing, "left")
	var right: PlantFigure = await _talk("up", Vector2.RIGHT)
	assert_eq(right.facing, "right")
