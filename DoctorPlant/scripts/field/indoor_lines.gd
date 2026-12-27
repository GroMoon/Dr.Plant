extends RefCounted
## 의사의 집 · 지하 연구실 · 약물 보관실의 이름표 문구. localization.gd 가 읽어 TranslationServer 에 등록한다.

const STRINGS: Dictionary = {
	"ko": {
		# 의사의 집
		"HOME_OBJ_EXIT": "현관문",
		"HOME_OBJ_BED": "침대",
		"HOME_OBJ_WINDOW": "창문",
		"HOME_OBJ_TABLE": "식탁",
		"HOME_OBJ_LAB_DOOR": "지하 연구실 문",
		# 지하 연구실. 자료 이름은 4화 대본의 제목 그대로다.
		"LAB_OBJ_EXIT": "올라가는 계단",
		"LAB_OBJ_BOOK_SKIN_RATE": "피부 손상도에 따른 재생률 계산",
		"LAB_OBJ_BOOK_ORGANIC": "유기물의 구성요소",
		"LAB_OBJ_BOOK_PANDEMIC": "팬데믹이 미치는 심리적 타격",
		"LAB_OBJ_BOOK_NOTES": "필기노트",
		"LAB_OBJ_BOOK_DUSTY": "낡은 책",
	},
	"en": {
		"HOME_OBJ_EXIT": "Front Door",
		"HOME_OBJ_BED": "Bed",
		"HOME_OBJ_WINDOW": "Window",
		"HOME_OBJ_TABLE": "Table",
		"HOME_OBJ_LAB_DOOR": "Basement Lab Door",
		"LAB_OBJ_EXIT": "Stairs Up",
		"LAB_OBJ_BOOK_SKIN_RATE": "Calculating Regeneration Rates by Degree of Skin Damage",
		"LAB_OBJ_BOOK_ORGANIC": "The Building Blocks of Organic Matter",
		"LAB_OBJ_BOOK_PANDEMIC": "The Psychological Toll of a Pandemic",
		"LAB_OBJ_BOOK_NOTES": "Handwritten Notes",
		"LAB_OBJ_BOOK_DUSTY": "Old Books",
	},
}
