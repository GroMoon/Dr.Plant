extends RefCounted
## 마을(바깥 맵) 이름표. localization.gd 가 읽어 TranslationServer 에 등록한다.
## 집 이름은 맵 그림에서 보이는 대로 임시로 붙였다. 누구 집인지 정해지면 여기만 고친다.

const STRINGS: Dictionary = {
	"ko": {
		"TOWN_OBJ_HOME": "의사의 집",
		"TOWN_OBJ_BARN": "별채",
		"TOWN_OBJ_SHOP": "상점",
		"TOWN_OBJ_CAFE": "이슬 카페",
		"TOWN_OBJ_HOUSE_GARDEN": "꽃밭 집",
		"TOWN_OBJ_HOUSE_BRICK": "벽돌집",
		"TOWN_OBJ_HOUSE_FLAT": "납작 지붕 집",
		"TOWN_OBJ_HOUSE_BY_CAFE": "카페 옆집",
		"TOWN_OBJ_HOUSE_MOSS": "이끼 지붕 집",
		"TOWN_OBJ_HOUSE_RED": "빨간 지붕 집",
		"TOWN_OBJ_HOUSE_NAVY": "남색 지붕 집",
	},
	"en": {
		"TOWN_OBJ_HOME": "Doctor's House",
		"TOWN_OBJ_BARN": "Annex",
		"TOWN_OBJ_SHOP": "Shop",
		"TOWN_OBJ_CAFE": "Dewdrop Café",
		"TOWN_OBJ_HOUSE_GARDEN": "Garden House",
		"TOWN_OBJ_HOUSE_BRICK": "Brick House",
		"TOWN_OBJ_HOUSE_FLAT": "Flat-Roofed House",
		"TOWN_OBJ_HOUSE_BY_CAFE": "House by the Café",
		"TOWN_OBJ_HOUSE_MOSS": "Moss-Roofed House",
		"TOWN_OBJ_HOUSE_RED": "Red-Roofed House",
		"TOWN_OBJ_HOUSE_NAVY": "Navy-Roofed House",
	},
}
