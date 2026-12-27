extends RefCounted
## 챕터 1 / 3화 문자열 테이블. localization.gd 가 읽어 TranslationServer 에 등록한다.
##
## STRINGS  : 화면 문구(타이틀 카드·필드 안내). 씬·코드에서 tr("EP3_...") 로 쓴다.
##            1·2화와 같은 문구(장 제목·진료실 안내·진료실 문 이름표 등)는 EP1_ · EP2_ 키를 그대로 쓴다.
## DIALOGUE : 대본(DIALOGUE_PATH) 대사의 번역. 키는 대사 줄 끝의 [ID:...], 화자는 대본에 쓴 이름 그대로.
##            한국어는 대본 원문을 그대로 쓰므로 여기에는 다른 언어만 둔다.
##
## 원문: design/requirements/ch1/05-ep3-script.md · 06-clinic-objects.md
## 영어는 임시 번역이다(요구사항 메모 참조).

const DIALOGUE_PATH: String = "res://dialogue/ch1/ep3.dialogue"

const STRINGS: Dictionary = {
	"ko": {
		# ── 타이틀 카드 ────────────────────────────────────────────
		"EP3_EPISODE_LABEL": "EP. 3",
		"EP3_END": "3화 끝",

		# ── 대기실 ─────────────────────────────────────────────────
		"EP3_HINT_LOBBY": "대기실을 둘러보자. 진료실 문으로 다가가면 진료를 시작할지 다시 묻는다.",

		# ── 퇴근길 ─────────────────────────────────────────────────
		"EP3_HINT_TOWN": "퇴근길이다. 큰길 건너 카페 옆, 목조 집이 우리 집이다.",
	},
	"en": {
		"EP3_EPISODE_LABEL": "EP. 3",
		"EP3_END": "End of Episode 3",

		"EP3_HINT_LOBBY": "Look around the lobby. Step up to the clinic door when you're ready to open the clinic.",

		"EP3_HINT_TOWN": "On the way home. Our place is the timber house across the main road, next to the cafe.",
	},
}

const DIALOGUE: Dictionary = {
	"en": {
		# ── 화자 ───────────────────────────────────────────────────
		"SYSTEM": "SYSTEM",
		"알림": "Announcement",
		"환자5": "Patient 5",
		"프리안": "Frian",
		"그리아": "Gria",
		"안젤리카": "Angelica",

		# ── 장면 1 : 병원 내부(오전) ───────────────────────────────
		"EP3_ANGELICA_01": "Good morning, doctor.",
		"EP3_GRIA_01": "Hello! Let's do our best today too!",
		"EP3_SYS_START_Q": "Open the clinic?",
		"EP3_OPT_START": "Open",
		"EP3_OPT_CANCEL": "Not yet",

		# ── 장면 2 : 진료실 / 환자5 ────────────────────────────────
		"EP3_P5_01": "Good day to you.",
		"EP3_P5_02": "I looked in the mirror this morning, and my whole face had gone bad like this.",
		"EP3_SYS_UNKNOWN": "These are symptoms you've never seen. You cannot prescribe anything.",
		"EP3_P5_03": "What am I to do from here?",
		"EP3_P5_REPLY_FINE": "Tell them it will heal soon.",
		"EP3_P5_REPLY_UNKNOWN": "Tell them you've never seen these symptoms.",
		"EP3_P5_04": "You're the doctor. I trust you'll find a way.",

		# ── 장면 2 : 진료실 / 프리안 ───────────────────────────────
		"EP3_FRION_01": "I feel chilly and drained. Probably just body aches, so a prescription should do.",
		"EP3_FRION_02": "I get these aches pretty often.",

		# ── 장면 2 : 해바라기 ──────────────────────────────────────
		"EP3_NOTICE_SUNBATH": "Ten minutes until Sunbathing.",
		"EP3_SYS_AFTERNOON": "2 PM. The sunlight reaching into the clinic grows stronger. You want to open the window and bask in it.",
		"EP3_SYS_OUTSIDE": "Different plants from yesterday stand facing the sun, all in the same way.",
		"EP3_SYS_SUNBATH": "A warm energy fills you.",

		# ── 장면 3 : 병원 내부(저녁) ───────────────────────────────
		"EP3_GRIA_02": "Haaam~ (yawn) Good work today. I've got plans tonight, so I'm heading straight out~",
		"EP3_ANGELICA_02": "Our clinic scored high on the patient satisfaction survey. I'm so proud.",
		"EP3_ANGELICA_03": "It's all thanks to your hard work, doctor. I... really love this job.",
		"EP3_ANGELICA_04": "Oh, I've talked too long! See you tomorrow, doctor.",
		"EP3_SYS_LESS_TIRED": "Today, you feel maybe a little less tired.",

		# ── 조사 대사 (진료실) ─────────────────────────────────────
		"EP3_SYS_COMPUTER": "The clinic computer. A few items are up on the screen.",
		"EP3_OPT_PATIENT_LIST": "TODAY patient list",
		"EP3_SYS_PATIENT_LIST": "TODAY patient list. Only two today.",
		"EP3_SYS_PATIENT_LIST_2": "Walk-in — an elderly patient who came early, saying their face had gone bad. Follow-up — Frian, feeling achy.",
		"EP3_OPT_MESSENGER": "Internal messenger",
		"EP3_SYS_MESSENGER": "Internal messenger. Two new messages.",
		"EP3_SYS_MESSENGER_2": "〈Angelica〉 That elderly patient kept their face covered the whole time in the lobby, too. I hope they're all right...",
		"EP3_SYS_MESSENGER_3": "〈Gria〉 Pretty quiet today~ Doctor, I've got plans tonight, so I'm leaving right on time!",
		"EP3_OPT_INTERNET": "Internet",
		"EP3_SYS_INTERNET": "The internet. Today's news is up.",
		"EP3_SYS_INTERNET_2": "\"Next City Reports Patients Whose Leaves Have Burned Black... Linked to Anxiety Cases?\"",
		"EP3_SYS_INTERNET_3": "\"Health Authorities: 'The More Anxious You Feel, the More You Shouldn't Skip Sunbathing'\"",
		"EP3_OPT_CALL_NEXT": "Call the next patient",
		"EP3_OPT_CLOSE": "Close",
		"EP3_SYS_FRAME_A": "Frame A. The medical license. The frame hung a little crooked, so you straightened it.",
		"EP3_SYS_FRAME_B": "Frame B. The plant anatomy chart. An illness where leaves burn away... is nowhere on it.",
		"EP3_SYS_SCHEDULER": "Today's schedule. Only two appointments. 2 PM: 'Sunbathing'.",
		"EP3_SYS_CALL_NEXT": "You call in the next patient.",

		# ── 퇴근길 (마을 · 집) ─────────────────────────────────────
		"EP3_SYS_CLOSED_DOOR": "[In development]",
		"EP3_SYS_BED": "Call it a day?",
		"EP3_OPT_SLEEP": "Lie down",
		"EP3_OPT_STAY": "Stay up a little longer",
		"EP3_SYS_HOME_DESK": "This morning's half-finished tea has gone cold.",
		"EP3_SYS_HOME_WINDOW": "Once the sun goes down, this neighborhood falls quiet in no time.",
		"EP3_SYS_LAB_DOOR": "The door down to the basement lab. Enough for today. Time to rest.",

		# ── 말풍선 혼잣말 (마을) ─────────────────────────────────────
		"EP3_CHAT_HOSPITAL_BENCH_01": "The fresh air clears my head.",
		"EP3_CHAT_HOSPITAL_BENCH_02": "I'll still drop by again tomorrow.",
		"EP3_CHAT_SHOP_01": "That's dinner sorted...",
		"EP3_CHAT_SHOP_02": "I feel like I forgot something.",
		"EP3_CHAT_CAFE_01": "This much for one dessert...?",
		"EP3_CHAT_CAFE_02": "...Still, I'm curious.",
		"EP3_CHAT_BRIDGE_01": "Listen to the water, and there goes the day.",
		"EP3_CHAT_FOUNTAIN_01": "It feels nice when the spray hits my leaves.",
		"EP3_CHAT_FOUNTAIN_02": "Just a little longer.",
		"EP3_CHAT_PLAYGROUND_01": "Was the slide always this small?",
		"EP3_CHAT_PLAYGROUND_02": "It looked so tall when I was little.",
	},
}
