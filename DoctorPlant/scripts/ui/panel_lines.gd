extends RefCounted
## 비밀번호 · 조합 창 · 소지품 줄 · 개발자용 건너뛰기 문구. localization.gd 가 읽어 TranslationServer 에 등록한다.
## 대본(07-ep4-script.md)에 없는 안내 문구라 모두 Claude 가 정했다. 영어는 임시 번역이다.

const STRINGS: Dictionary = {
	"ko": {
		"PANEL_CLOSE": "닫기",

		# ── 비밀번호 (KeypadPanel) ─────────────────────────────────
		"PANEL_KEYPAD_TITLE": "잠긴 문",
		"PANEL_KEYPAD_HINT": "네 자리 비밀번호를 입력한다.",
		"PANEL_KEYPAD_CONTROLS": "숫자 키 · 클릭 · 방향키 + 스페이스(패드 A)   |   백스페이스 지우기   |   ESC · 패드 B 닫기",
		"PANEL_KEYPAD_ERASE": "지우기",
		"PANEL_KEYPAD_ENTER": "확인",
		"PANEL_KEYPAD_SHORT": "네 자리를 모두 눌러야 한다.",
		"PANEL_KEYPAD_WRONG": "비밀번호가 맞지 않는다.",
		"PANEL_KEYPAD_OPEN": "잠금이 풀렸다.",

		# ── 조합 (MixingPanel) ─────────────────────────────────────
		"PANEL_MIX_TITLE": "약 조합",
		"PANEL_MIX_HINT": "약 세 개를 골라 플라스크에 넣는다. 넣은 약을 다시 고르면 빼낸다.",
		"PANEL_MIX_CONTROLS": "클릭 · 방향키 + 스페이스(패드 A)   |   ESC · 패드 B 닫기",
		"PANEL_MIX_BUTTON": "조합한다",
		"PANEL_MIX_FULL": "플라스크에는 세 개까지만 들어간다.",
		"PANEL_MIX_WRONG": "효과가 서로 어긋난다… 다시 골라 보자.",
		"PANEL_MIX_DONE": "세 가지 약이 맑게 어우러진다.",

		# ── 소지품 줄 (InventoryBar) ───────────────────────────────
		"PANEL_INVENTORY": "챙긴 약\n{0} / {1}",

		# ── 개발자용 건너뛰기 (DevSkip, 개발 빌드에서만 보인다) ──────
		"DEV_SKIP": "[개발] 건너뛰기 (F9)",
	},
	"en": {
		"PANEL_CLOSE": "Close",

		"PANEL_KEYPAD_TITLE": "Locked Door",
		"PANEL_KEYPAD_HINT": "Enter the four-digit passcode.",
		"PANEL_KEYPAD_CONTROLS": "Number keys · Click · Arrows + Space (Pad A)   |   Backspace to erase   |   ESC · Pad B to close",
		"PANEL_KEYPAD_ERASE": "Erase",
		"PANEL_KEYPAD_ENTER": "Enter",
		"PANEL_KEYPAD_SHORT": "It needs all four digits.",
		"PANEL_KEYPAD_WRONG": "That isn't the passcode.",
		"PANEL_KEYPAD_OPEN": "The lock clicks open.",

		"PANEL_MIX_TITLE": "Mixing Medicine",
		"PANEL_MIX_HINT": "Pick three medicines for the flask. Pick one again to take it back out.",
		"PANEL_MIX_CONTROLS": "Click · Arrows + Space (Pad A)   |   ESC · Pad B to close",
		"PANEL_MIX_BUTTON": "Mix",
		"PANEL_MIX_FULL": "The flask only holds three.",
		"PANEL_MIX_WRONG": "Their effects work against each other… Try another set.",
		"PANEL_MIX_DONE": "The three medicines blend into something clear.",

		"PANEL_INVENTORY": "Medicine\n{0} / {1}",

		"DEV_SKIP": "[Dev] Skip (F9)",
	},
}
