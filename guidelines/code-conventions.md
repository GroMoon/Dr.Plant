# 코드 컨벤션

## GDScript

- 파일명·폴더명: `snake_case` (예: `player_controller.gd`)
- 클래스명·노드명: `PascalCase`
- 변수·함수: `snake_case`, private은 `_` 접두사
- 상수: `UPPER_SNAKE_CASE`
- 시그널: 과거형 동사 (`health_changed`, `plant_watered`)
- 타입 힌트를 명시한다: `var hp: int = 100`, `func heal(amount: int) -> void:`

## 씬

- 씬 파일: `scenes/` 하위, `snake_case.tscn`
- 스크립트: `scripts/` 하위, 대응하는 씬과 같은 이름
- 에셋: `assets/` 하위
  - `characters/sprite/` 필드 스프라이트 시트 (5행. 정식은 칸 128x192 · 6열, 임시 `_tmp`는 칸 64x96 · 8열) · `characters/illustration/` 캐릭터 원화(얼굴창용은 `_portrait`)
  - `backgrounds/` 배경 · `audio/bgm/` · `audio/sfx/` · `fonts/<글꼴명>/` · `icons/`
  - 이름이 정해지지 않은 임시 에셋은 `_tmp` 를 붙인다 (예: `doctor_tmp.png`)
- 대사: `dialogue/ch<번호>/ep<번호>.dialogue` (Dialogue Manager)
- 테스트: `tests/test_<대상>.gd` (GUT)
