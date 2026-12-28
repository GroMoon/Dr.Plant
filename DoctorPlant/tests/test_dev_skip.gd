extends GutTest
## 개발자용 건너뛰기(DevSkip): 건너뛸 수 있을 때만 버튼이 보이고, F9 와 버튼이 지금 하는 단계를 끝낸다.
## 단계마다 무엇이 끝나는지는 test_ep4_dialogue.gd · test_panels.gd · test_minigames.gd 가 본다.

const EPISODE_SCENE: PackedScene = preload("res://scenes/ch1/ep4.tscn")

var _episode: EpisodePlayer


func before_each() -> void:
	_episode = EPISODE_SCENE.instantiate()
	# 대본을 처음부터 돌리지 않고 필요한 구간만 만든다.
	_episode.dialogue = null
	add_child_autofree(_episode)
	assert_push_error("실행할 대본이 지정되지 않았다.")
	_episode.dialogue = load("res://dialogue/ch1/ep4.dialogue")


func after_each() -> void:
	StoryState.reset()
	AudioManager.stop_all_ambience()


func _button() -> Button:
	return _episode.get_node("DevSkip/Button")


func _press_f9() -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = DevSkip.KEY
		event.physical_keycode = DevSkip.KEY
		event.pressed = down
		get_viewport().push_input(event)


func test_button_stays_out_of_the_way() -> void:
	await wait_process_frames(2)
	assert_eq(_button().focus_mode, Control.FOCUS_NONE, "스페이스 · 방향키로 눌리면 안 된다.")
	assert_false(_button().is_visible_in_tree(), "건너뛸 것이 없는데 버튼이 보인다.")
	assert_ne(tr("DEV_SKIP"), "DEV_SKIP", "버튼 문구가 없다.")


func test_f9_finishes_the_open_panel() -> void:
	_episode.panel("keypad")
	await wait_seconds(KeypadPanel.FADE_TIME + 0.1)
	assert_true(_button().is_visible_in_tree(), "창이 열렸는데 버튼이 보이지 않는다.")
	_press_f9()
	await wait_seconds(KeypadPanel.OPEN_HOLD + KeypadPanel.FADE_TIME + 0.3)
	assert_true(_episode.solved(), "F9 를 눌러도 비밀번호 창이 풀리지 않는다.")
	assert_false(_button().is_visible_in_tree(), "창이 닫혔는데 버튼이 남았다.")


## 필드 안내 문구는 도중에 언어를 바꿔도 새 언어로 바뀐다.
func test_field_hint_follows_the_language() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("ko")
	_episode.hint("EP4_HINT_SORT")
	TranslationServer.set_locale("en")
	await wait_process_frames(2)
	assert_string_starts_with((_episode.get_node("Ui/FieldHint") as Label).text, tr("EP4_HINT_SORT"))
	TranslationServer.set_locale(previous)


func test_button_finishes_the_field_step() -> void:
	StoryState.set_flag("ep4_phase", "spare")
	await _episode.room("storage")
	watch_signals(_episode)
	_episode.dev_skippable(true)
	_episode.roam("EP4_HINT_SPARE")
	await wait_process_frames(3)
	assert_true(_button().is_visible_in_tree())
	_button().pressed.emit()
	await wait_process_frames(5)
	assert_false(_episode._roaming, "버튼을 눌러도 구간이 끝나지 않는다.")
	assert_false(_button().is_visible_in_tree())


func test_field_step_needs_permission_from_the_script() -> void:
	StoryState.set_flag("ep4_phase", "spare")
	await _episode.room("storage")
	_episode.roam("EP4_HINT_SPARE")
	await wait_process_frames(3)
	assert_false(_button().is_visible_in_tree(), "대본이 켜지 않았는데 버튼이 보인다.")
	_press_f9()
	await wait_process_frames(5)
	assert_true(_episode._roaming)
	_episode.roam_end()
