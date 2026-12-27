extends RefCounted
## 약물 보관실(4화) 조사 지점 이름표. 약 이름은 scripts/story/medicine.gd 에 있다.
## localization.gd 의 EPISODE_TABLES 에서 등록한다.

const STRINGS: Dictionary = {
	"ko": {
		"STORAGE_OBJ_DOOR": "나가는 문",
		"STORAGE_OBJ_RULE": "보관 규칙 게시물",
		"STORAGE_OBJ_TABLE": "테이블",
		"STORAGE_OBJ_BOOK": "약품 개발서",
	},
	"en": {
		"STORAGE_OBJ_DOOR": "Exit",
		"STORAGE_OBJ_RULE": "Storage Rules",
		"STORAGE_OBJ_TABLE": "Table",
		"STORAGE_OBJ_BOOK": "Formula Notebook",
	},
}
