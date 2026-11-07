extends EpisodePlayer
## 연출 명령을 실행하지 않고 [이름, 인자...] 만 기록하는 EpisodePlayer. 대본 테스트에서 쓴다.
## EpisodePlayer 를 상속해 같은 시그니처를 그대로 덮어쓰므로, 대본의 인자 개수·타입이 실제 함수와 어긋나면 테스트에서 걸린다.
## 연출 명령을 새로 만들면 여기에도 덮어쓴다.

var calls: Array = []


func calls_named(method_name: String) -> Array:
	var found: Array = []
	for entry: Array in calls:
		if entry[0] == method_name:
			found.append(entry.slice(1))
	return found


func card(label_key: String, title_key: String, sub_key: String, time: float = 2.0) -> void:
	calls.append(["card", label_key, title_key, sub_key, time])


func room(room_id: String) -> void:
	assert(ROOMS.has(room_id), "알 수 없는 방: %s" % room_id)
	calls.append(["room", room_id])


func player_at(at: Vector2) -> void:
	calls.append(["player_at", at])


func player_hide() -> void:
	calls.append(["player_hide"])


func player_sit(on: bool) -> void:
	calls.append(["player_sit", on])


func tint(preset: String, time: float) -> void:
	assert(TINTS.has(preset), "알 수 없는 색조: %s" % preset)
	calls.append(["tint", preset, time])


func npc(id: String, shown: bool) -> void:
	calls.append(["npc", id, shown])


func npc_look(id: String, look: String) -> void:
	assert(LOOKS.has(look), "알 수 없는 모습: %s" % look)
	calls.append(["npc_look", id, look])


func enable(id: String, on: bool) -> void:
	calls.append(["enable", id, on])


func cam_set(at: Vector2, zoom: float) -> void:
	calls.append(["cam_set", at, zoom])


func cam_move(to: Vector2, time: float, zoom: float = 0.0) -> void:
	calls.append(["cam_move", to, time, zoom])


func cam_follow(on: bool, zoom: float = FOLLOW_ZOOM) -> void:
	calls.append(["cam_follow", on, zoom])


func fade_in(time: float) -> void:
	calls.append(["fade_in", time])


func fade_out(time: float) -> void:
	calls.append(["fade_out", time])


func sfx(id: String) -> void:
	calls.append(["sfx", id])


func amb_start(id: String, db: float = -6.0) -> void:
	calls.append(["amb_start", id, db])


func amb_stop(id: String) -> void:
	calls.append(["amb_stop", id])


func bgm(id: String, time: float = 1.5) -> void:
	calls.append(["bgm", id, time])


func bgm_stop(time: float = 1.5) -> void:
	calls.append(["bgm_stop", time])


func minigame(tutorial: bool, game_id: String = "", time_limit: float = 0.0) -> void:
	if not game_id.is_empty():
		assert(not MinigameHost.find_game(game_id).is_empty(), "알 수 없는 미니게임: %s" % game_id)
	calls.append(["minigame", tutorial, game_id, time_limit])


func field(hint_key: String, exit_id: String) -> void:
	calls.append(["field", hint_key, exit_id])


func chatter(on: bool) -> void:
	calls.append(["chatter", on])


func view_open(view_id: String, time: float = 0.8) -> void:
	assert(VIEWS.has(view_id), "알 수 없는 연출: %s" % view_id)
	calls.append(["view_open", view_id, time])


func view_close(time: float = 0.4) -> void:
	calls.append(["view_close", time])


func save(checkpoint: String) -> void:
	calls.append(["save", checkpoint])
