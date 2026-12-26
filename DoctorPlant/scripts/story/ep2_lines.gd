extends RefCounted
## 챕터 1 / 2화 문자열 테이블. localization.gd 가 읽어 TranslationServer 에 등록한다.
##
## STRINGS  : 화면 문구(타이틀 카드·필드 안내·조사 지점 이름표). 씬·코드에서 tr("EP2_...") 로 쓴다.
##            1화와 같은 문구(장 제목·진료실 안내 등)는 EP1_ 키를 그대로 쓴다.
## DIALOGUE : 대본(DIALOGUE_PATH) 대사의 번역. 키는 대사 줄 끝의 [ID:...], 화자는 대본에 쓴 이름 그대로.
##            한국어는 대본 원문을 그대로 쓰므로 여기에는 다른 언어만 둔다.
##
## 원문: design/requirements/ch1/04-ep2-script.md · 06-clinic-objects.md
## 영어는 임시 번역이다(요구사항 메모 참조).

const DIALOGUE_PATH: String = "res://dialogue/ch1/ep2.dialogue"

const STRINGS: Dictionary = {
	"ko": {
		# ── 타이틀 카드 ────────────────────────────────────────────
		"EP2_EPISODE_LABEL": "EP. 2",
		"EP2_END": "2화 끝",

		# ── 대기실 ─────────────────────────────────────────────────
		# 진료실 문 이름표는 room_lobby.tscn 이 쓴다(3화에서도 쓴다).
		"EP2_OBJ_CLINIC_DOOR": "진료실 문",
		"EP2_HINT_TO_CLINIC": "대기실을 지나 진료실 문으로 가자.",
	},
	"en": {
		"EP2_EPISODE_LABEL": "EP. 2",
		"EP2_END": "End of Episode 2",

		"EP2_OBJ_CLINIC_DOOR": "Clinic Door",
		"EP2_HINT_TO_CLINIC": "Walk through the lobby to the clinic door.",
	},
}

const DIALOGUE: Dictionary = {
	"en": {
		# ── 화자 ───────────────────────────────────────────────────
		"SYSTEM": "SYSTEM",
		"알림": "Announcement",
		"환자1": "Patient 1",
		"환자3": "Patient 3",
		"환자4": "Patient 4",
		"그리아": "Gria",
		"안젤리카": "Angelica",

		# ── 장면 1 : 병원 내부(오전) ───────────────────────────────
		"EP2_GRIA_01": "Good morning, doctor! See? Didn't I tell you?",
		"EP2_GRIA_02": "We're booked solid right through the afternoon. You braced yourself yesterday, right?",
		"EP2_ANGELICA_01": "The first patient is already here. Head into the clinic whenever you're ready, doctor.",

		# ── 장면 2 : 진료실 / 환자3 ────────────────────────────────
		"EP2_P3_01": "Good morning, doctor.",
		"EP2_P3_02": "It's embarrassing, but... I've had diarrhea for days.",
		"EP2_P3_03": "What could be causing it?",
		"EP2_SYS_NEED_EXAM": "You can examine the patient before prescribing.",
		"EP2_P3_PRESCRIBE_Q": "Prescribe medication?",
		"EP2_P3_PRESCRIBE_YES": "Prescribe",
		"EP2_P3_PRESCRIBE_NO": "Do not prescribe",
		"EP2_P3_04": "You're really so kind. Thank you.",

		# ── 장면 2 : 진료실 / 환자1 (재진) ─────────────────────────
		"EP2_P1_RX_01": "Doctor! I took the medicine you gave me yesterday, and my headache is completely gone.",
		"EP2_P1_RX_02": "So, about that... just in case, could I get a little more of it?",
		"EP2_P1_NORX_01": "Doctor, honestly, I was a little hurt that you sent me home without medicine yesterday.",
		"EP2_P1_NORX_02": "But after a good night's sleep, the headache vanished like a lie. Still, I came in just in case.",
		"EP2_P1_PRESCRIBE_Q": "Prescribe medication?",
		"EP2_P1_PRESCRIBE_YES": "Prescribe",
		"EP2_P1_PRESCRIBE_NO": "Do not prescribe",
		"EP2_P1_THANKS_RX": "You're the only one for me, doctor. I'll come again!",
		"EP2_P1_THANKS_NORX": "Well, I'm all better, after all. ...But I can still come again, right?",

		# ── 장면 2 : 진료실 / 환자4 ────────────────────────────────
		"EP2_P4_01": "Hello... I just can't sleep these days.",
		"EP2_P4_02": "Sunbathing time didn't feel like enough, so I've been going up to the roof at lunch to soak up more sun.",
		"EP2_P4_03": "But ever since, the tips of my leaves burn, and I feel jittery for no reason.",
		"EP2_P4_PRESCRIBE_Q": "Prescribe medication?",
		"EP2_P4_PRESCRIBE_YES": "Prescribe",
		"EP2_P4_PRESCRIBE_NO": "Do not prescribe",
		"EP2_P4_04": "If I soak up the sun even harder, I'll be fine soon, right? Thank you, doctor.",

		# ── 장면 2 : 해바라기 ──────────────────────────────────────
		"EP2_NOTICE_SUNBATH": "Ten minutes until Sunbathing.",
		"EP2_SYS_AFTERNOON": "2 PM. As always, the sunlight reaches deep into the clinic. You want to open the window.",
		"EP2_SYS_OUTSIDE": "The same plants as yesterday, in the same spots as yesterday, stand facing the sun just as they did yesterday.",
		"EP2_SYS_SUNBATH": "Once again, a warm energy fills you.",

		# ── 장면 3 : 병원 내부(저녁) ───────────────────────────────
		"EP2_GRIA_03": "Ugh, my legs... Today was total chaos, wasn't it?",
		"EP2_GRIA_04": "Still, it's nice being this busy~ Maybe there's a bonus coming?",
		"EP2_ANGELICA_02": "Thank you for all your hard work, doctor.",
		"EP2_ANGELICA_03": "...The news keeps talking about the next city lately. Our city will be fine, won't it?",
		"EP2_ANGELICA_04": "Never mind, I'm worrying over nothing. See you tomorrow.",
		"EP2_SYS_TIRED": "Even more fatigue washes over you than yesterday.",

		# ── 조사 대사 (진료실) ─────────────────────────────────────
		"EP2_SYS_COMPUTER": "The clinic computer. A few items are up on the screen.",
		"EP2_OPT_PATIENT_LIST": "TODAY patient list",
		"EP2_SYS_PATIENT_LIST": "TODAY patient list. Three morning appointments, and the afternoon is booked without a gap.",
		"EP2_SYS_PATIENT_LIST_2": "New — diarrhea for days. Follow-up — yesterday's headache patient. New — sleeplessness, burning leaf tips.",
		"EP2_OPT_MESSENGER": "Internal messenger",
		"EP2_SYS_MESSENGER": "Internal messenger. Two new messages.",
		"EP2_SYS_MESSENGER_2": "〈Gria〉 See, didn't I tell you? Booked through the afternoon! Let's survive on gimbap for lunch~",
		"EP2_SYS_MESSENGER_3": "〈Angelica〉 Frian booked for tomorrow morning. They say they're feeling achy.",
		"EP2_OPT_INTERNET": "Internet",
		"EP2_SYS_INTERNET": "The internet. Today's news is up.",
		"EP2_SYS_INTERNET_2": "\"'Anxiety' Patients Double in a Week in the Next City... Cause Still Unknown\"",
		"EP2_SYS_INTERNET_3": "\"Plant City Sports Day: 'Longest Sunbathing Stand' Again Draws the Most Entrants\"",
		"EP2_OPT_CALL_NEXT": "Call the next patient",
		"EP2_OPT_CLOSE": "Close",
		"EP2_SYS_FRAME_A": "Frame A. The medical license. ...When did I even get this? I can't quite remember.",
		"EP2_SYS_FRAME_B": "Frame B. The plant anatomy chart. Beside the leaf, in small letters: 'where light comes and goes'.",
		"EP2_SYS_SCHEDULER": "Today's schedule. The afternoon is packed. And in the middle of it, as always, 2 PM: 'Sunbathing'.",
		"EP2_SYS_CALL_NEXT": "You call in the next patient.",

		# ── 말풍선 혼잣말 (아침 대기실) ────────────────────────────
		"EP2_CHAT_GRIA_01": "I just bought this hairpin. Pretty, right? It was expensive~",
		"EP2_CHAT_GRIA_02": "A day like this calls for two coffees.",
		"EP2_CHAT_ANGELICA_01": "I'll put the patients' charts up in order.",
		"EP2_CHAT_ANGELICA_02": "Don't forget Sunbathing at 2 today, too.",
		"EP2_CHAT_BENCH_A_01": "I already finished the medicine I got yesterday...",
		"EP2_CHAT_BENCH_A_02": "I need to get more.",
		"EP2_CHAT_RECEPTION_01": "Checking in! I was here yesterday~",
		"EP2_CHAT_RECEPTION_02": "The queasiness is much better. Still need my medicine, though.",
		"EP2_CHAT_MAGAZINE_01": "Same magazines as yesterday.",
		"EP2_CHAT_MAGAZINE_02": "My leaf tips are still curled. Worse than yesterday...",
		"EP2_CHAT_BENCH_B_01": "How many hours until Sunbathing?",
		"EP2_CHAT_BENCH_D_01": "Zzz... zzz...",
		"EP2_CHAT_TABLE_01": "I didn't sleep a wink last night. For no reason at all.",
		"EP2_CHAT_TABLE_02": "Seeing the doctor's face should help a little.",
		"EP2_CHAT_DOOR_WAIT_01": "When's my turn, I wonder.",
		"EP2_CHAT_DOOR_WAIT_02": "Today I double-knotted my shoelaces.",
		"EP2_CHAT_PLANT_01": "The sun is nice. The sun...",
		"EP2_CHAT_PLANT_02": "The sun would be even better up on the roof.",
		"EP2_CHAT_WATER_COOLER_01": "Got to start the morning with a glass of water.",
		"EP2_CHAT_WATER_COOLER_02": "So that fella's the doctor, eh?",
	},
}
