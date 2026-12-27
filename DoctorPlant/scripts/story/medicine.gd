extends RefCounted
class_name Medicine
## 약물 보관실의 약 8종과 치료제 '디파인'의 재료. 원문: design/requirements/ch1/07-ep4-script.md 장면3 · 5.
## 진열랙(필드) · 소지품 줄 · 조합 창이 모두 이 표를 본다.

## 제조 연도는 도형으로 적혀 있다. 1 = △ · 2 = ○ · 3 = □. 숫자가 클수록 최근에 만든 약이다.
const SHAPES: Dictionary = {"1": "△", "2": "○", "3": "□"}
const ITEMS: Dictionary = {
	"dendritic": {"year": "21", "color": Color(0.78, 0.83, 0.80)},
	"obsidian": {"year": "31", "color": Color(0.25, 0.22, 0.32)},
	"unakite": {"year": "32", "color": Color(0.56, 0.70, 0.46)},
	"larimar": {"year": "111", "color": Color(0.47, 0.76, 0.88)},
	"cinnabar": {"year": "23", "color": Color(0.80, 0.24, 0.22)},
	"mica": {"year": "22", "color": Color(0.72, 0.68, 0.81)},
	"realgar": {"year": "33", "color": Color(0.94, 0.46, 0.22)},
	"spinel": {"year": "11", "color": Color(0.87, 0.34, 0.55)},
}
## 폐기물 수거 전에 남겨 둘 개수.
const KEEP_COUNT: int = 5
## 맨드레이크 치료제 '디파인'의 재료.
const DEFINE_RECIPE: Array[String] = ["realgar", "larimar", "unakite"]

const STRINGS: Dictionary = {
	"ko": {
		"MED_DENDRITIC": "덴드리틱", "MED_DENDRITIC_EFFECT": "흥분 진정",
		"MED_OBSIDIAN": "옵시디언", "MED_OBSIDIAN_EFFECT": "기력 회복",
		"MED_UNAKITE": "유나카이트", "MED_UNAKITE_EFFECT": "외부 자극 차단",
		"MED_LARIMAR": "라리마", "MED_LARIMAR_EFFECT": "열감 감소",
		"MED_CINNABAR": "시나바", "MED_CINNABAR_EFFECT": "특정 부위 마취",
		"MED_MICA": "마이카", "MED_MICA_EFFECT": "저림, 마비 제거",
		"MED_REALGAR": "리얼가로스", "MED_REALGAR_EFFECT": "세포증식을 멈추는 냉각효과",
		"MED_SPINEL": "스피넬", "MED_SPINEL_EFFECT": "우울감 감소",
	},
	"en": {
		"MED_DENDRITIC": "Dendritic", "MED_DENDRITIC_EFFECT": "calms agitation",
		"MED_OBSIDIAN": "Obsidian", "MED_OBSIDIAN_EFFECT": "restores energy",
		"MED_UNAKITE": "Unakite", "MED_UNAKITE_EFFECT": "blocks outside irritation",
		"MED_LARIMAR": "Larimar", "MED_LARIMAR_EFFECT": "eases heat",
		"MED_CINNABAR": "Cinnabar", "MED_CINNABAR_EFFECT": "numbs a chosen spot",
		"MED_MICA": "Mica", "MED_MICA_EFFECT": "clears numbness and paralysis",
		"MED_REALGAR": "Realgaros", "MED_REALGAR_EFFECT": "a cooling effect that halts cell growth",
		"MED_SPINEL": "Spinel", "MED_SPINEL_EFFECT": "lifts a low mood",
	},
}


static func ids() -> Array[String]:
	var found: Array[String] = []
	found.assign(ITEMS.keys())
	return found


static func name_key(id: String) -> String:
	return "MED_%s" % id.to_upper()


static func effect_key(id: String) -> String:
	return "MED_%s_EFFECT" % id.to_upper()


static func color_of(id: String) -> Color:
	return ITEMS[id]["color"]


## 병에 적힌 제조 연도(도형). 예: larimar → "△△△"
static func shapes(id: String) -> String:
	var text: String = ""
	for digit: String in String(ITEMS[id]["year"]):
		text += String(SHAPES[digit])
	return text


## 가장 최근에 만든 약 count 개.
static func newest(count: int) -> Array[String]:
	var sorted: Array[String] = ids()
	sorted.sort_custom(func(a: String, b: String) -> bool: return int(ITEMS[a]["year"]) > int(ITEMS[b]["year"]))
	return sorted.slice(0, count)


## 남길 약을 바르게 골랐는지(오래된 약이 섞이지 않았는지).
static func is_right_keep(picked: Array[String]) -> bool:
	return _same(picked, newest(KEEP_COUNT))


static func is_define(picked: Array[String]) -> bool:
	return _same(picked, DEFINE_RECIPE)


static func _same(a: Array[String], b: Array[String]) -> bool:
	var left: Array[String] = a.duplicate()
	var right: Array[String] = b.duplicate()
	left.sort()
	right.sort()
	return left == right
