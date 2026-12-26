extends RefCounted
class_name CharacterArt
## 인물 원화. 대본의 화자 이름 → 대사창 얼굴창에 띄울 그림.
## 정식 그림은 전신 원화(<이름>.png)와 얼굴창용 상반신(<이름>_portrait.png)이 따로 있다. 여기서는 상반신을 쓴다.
## 이름 끝이 _tmp 인 그림은 임시(Notion 원화)다. 정식 그림이 오면 경로만 바꾼다.
## 수정할 목록: design/requirements/10-character-assets.md
## 필드 스프라이트는 방 씬(scenes/field/room_*.tscn)과 EpisodePlayer.LOOKS 에서 정한다.

const PORTRAITS: Dictionary = {
	"의사": "res://assets/characters/illustration/doctor_portrait.png",
	"안젤리카": "res://assets/characters/illustration/angelica_tmp.png",
	"그리아": "res://assets/characters/illustration/gria_tmp.png",
	"프리안": "res://assets/characters/illustration/frion_portrait.png",
	"베티": "res://assets/characters/illustration/betty_tmp.png",
	"클리티에": "res://assets/characters/illustration/clytie_portrait.png",
	"이덴": "res://assets/characters/illustration/eden_portrait.png",
}


## 화자의 원화. 없으면 null (SYSTEM · 알림 · 이름 없는 환자).
static func portrait(speaker: String) -> Texture2D:
	var path: String = String(PORTRAITS.get(speaker, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path)
