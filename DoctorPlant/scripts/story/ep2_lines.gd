extends RefCounted
## 챕터 1 / 2화 문자열 테이블. localization.gd 가 읽어 TranslationServer 에 등록한다.
##
## STRINGS  : 화면 문구(타이틀 카드·필드 안내·조사 지점 이름표). 씬·코드에서 tr("EP2_...") 로 쓴다.
##            1화와 같은 문구(장 제목·진료실 안내 등)는 EP1_ 키를 그대로 쓴다.
## DIALOGUE : 대본(DIALOGUE_PATH) 대사의 번역. 키는 대사 줄 끝의 [ID:...], 화자는 대본에 쓴 이름 그대로.
##            한국어는 대본 원문을 그대로 쓰므로 여기에는 다른 언어만 둔다.
##
## 원문: design/requirements/ch1/04-ep2-script.md
## 영어는 임시 번역이다(요구사항 메모 참조).

const DIALOGUE_PATH: String = "res://dialogue/ch1/ep2.dialogue"

const STRINGS: Dictionary = {
	"ko": {
		# ── 타이틀 카드 ────────────────────────────────────────────
		"EP2_EPISODE_LABEL": "EP. 2",
		"EP2_END": "2화 끝",

		# ── 대기실 ─────────────────────────────────────────────────
		"EP2_OBJ_CLINIC_DOOR": "진료실 문",
		"EP2_HINT_LOBBY": "대기실을 둘러보자. 진료실 문으로 다가가면 진료를 시작할지 다시 묻는다.",
	},
	"en": {
		"EP2_EPISODE_LABEL": "EP. 2",
		"EP2_END": "End of Episode 2",

		"EP2_OBJ_CLINIC_DOOR": "Clinic Door",
		"EP2_HINT_LOBBY": "Look around the lobby. Step up to the clinic door when you're ready to open the clinic.",
	},
}

const DIALOGUE: Dictionary = {
	"en": {
		# ── 화자 ───────────────────────────────────────────────────
		"SYSTEM": "SYSTEM",
		"알림": "Announcement",
		"환자3": "Patient 3",
		"환자4": "Patient 4",
		"프리온": "Frion",
		"그리아": "Gria",
		"안젤리카": "Angelica",

		# ── 장면 1 : 병원 내부(오전) ───────────────────────────────
		"EP2_ANGELICA_01": "Good morning, doctor.",
		"EP2_GRIA_01": "Hello! Let's do our best today too!",
		"EP2_SYS_START_Q": "Open the clinic?",
		"EP2_OPT_START": "Open",
		"EP2_OPT_CANCEL": "Not yet",

		# ── 장면 2 : 진료실 / 환자3 ────────────────────────────────
		"EP2_P3_01": "Good morning, doctor.",
		"EP2_P3_02": "It's embarrassing, but... I've had diarrhea for days.",
		"EP2_P3_03": "What could be causing it?",
		"EP2_SYS_NEED_EXAM_1": "An examination is always required before prescribing.",
		"EP2_P3_PRESCRIBE_Q": "Prescribe medication?",
		"EP2_P3_PRESCRIBE_YES": "Prescribe",
		"EP2_P3_PRESCRIBE_NO": "Do not prescribe",
		"EP2_P3_04": "You're really so kind. Thank you.",

		# ── 장면 2 : 진료실 / 환자4 ────────────────────────────────
		"EP2_P4_01": "I feel chilly and drained. Probably just body aches, so a prescription should do.",
		"EP2_P4_02": "I get these aches pretty often.",
		"EP2_SYS_NEED_EXAM_2": "An examination is always required before prescribing.",
		"EP2_P4_PRESCRIBE_Q": "Prescribe medication?",
		"EP2_P4_PRESCRIBE_YES": "Prescribe",
		"EP2_P4_PRESCRIBE_NO": "Do not prescribe",
		"EP2_P4_03": "I just want to get better soon.",

		# ── 장면 2 : 진료실 / 프리온 ───────────────────────────────
		"EP2_FRION_01": "Hello, doctor?",
		"EP2_FRION_02": "Hehe... Oh, I'm here about something different from yesterday.",
		"EP2_FRION_03": "Well... you might think it's nothing, but...",
		"EP2_FRION_04": "My skin stings, and it seems to be turning dark in patches. I'm not feeling great, either...",
		"EP2_FRION_05": "Sorry to bother you when you're busy. I just came in case...",
		"EP2_SYS_NEED_EXAM_3": "An examination is always required before prescribing.",
		"EP2_SYS_UNKNOWN": "These are symptoms you've never seen. You cannot prescribe anything.",
		"EP2_FRION_06": "It's nothing serious, right?",
		"EP2_FRION_REPLY_FINE": "Tell them it will heal soon.",
		"EP2_FRION_REPLY_PROBLEM": "Tell them something went wrong with the exam.",
		"EP2_FRION_07": "Either way, you always take good care of me, doctor, so I'm not scared!",
		"EP2_FRION_08": "Hehe, thank you again today.",

		# ── 장면 2 : 해바라기 ──────────────────────────────────────
		"EP2_NOTICE_SUNBATH": "Ten minutes until Sunbathing.",
		"EP2_SYS_AFTERNOON": "2 PM. The sunlight reaching into the clinic grows stronger. You want to open the window and bask in it.",
		"EP2_SYS_OUTSIDE": "Different plants from yesterday stand facing the sun, all in the same way.",
		"EP2_SYS_SUNBATH": "A warm energy fills you.",

		# ── 장면 3 : 병원 내부(저녁) ───────────────────────────────
		"EP2_GRIA_02": "Haaam~ (yawn) Good work today. I've got plans tonight, so I'm heading straight out~",
		"EP2_ANGELICA_02": "Our clinic scored high on the patient satisfaction survey. I'm so proud.",
		"EP2_ANGELICA_03": "It's all thanks to your hard work, doctor. I... really love this job.",
		"EP2_ANGELICA_04": "Oh, I've talked too long! See you tomorrow, doctor.",
		"EP2_SYS_LESS_TIRED": "Today, you feel maybe a little less tired.",

		# ── 조사 대사 (진료실) ─────────────────────────────────────
		"EP2_SYS_COMPUTER": "The clinic computer. A few items are up on the screen.",
		"EP2_OPT_PATIENT_LIST": "TODAY patient list",
		"EP2_SYS_PATIENT_LIST": "TODAY patient list. Today's appointments are lined up. (details TBD)",
		"EP2_OPT_MESSENGER": "Internal messenger",
		"EP2_SYS_MESSENGER": "Internal messenger. No unread threads. (details TBD)",
		"EP2_OPT_INTERNET": "Internet",
		"EP2_SYS_INTERNET": "The internet. Nothing in particular comes to mind to look up. (details TBD)",
		"EP2_OPT_CLOSE": "Close",
		"EP2_SYS_FRAME_A": "Frame A. A medical license hangs here.",
		"EP2_SYS_FRAME_B": "Frame B. An anatomical chart of plants hangs here.",
		"EP2_SYS_SCHEDULER": "You check today's schedule. Every day at 2 PM it reads 'Sunbathing'.",
		"EP2_SYS_CALL_NEXT": "You call in the next patient.",
	},
}
