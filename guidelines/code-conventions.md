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
- 에셋: `assets/` 하위. 파일 · 폴더 이름은 소문자 `snake_case`(하이픈 · 대문자 · 공백 · 한글을 쓰지 않는다)
  - `characters/sprite/` 필드 스프라이트 시트 (5행 6열, 칸 128x192). 자세가 다른 그림은 이름 뒤에 붙인다: `_sit` 진찰 의자 · `_bench` 벤치 · `_stand` 옆으로 선 자세 · `characters/illustration/` 전신 일러스트 · `characters/portrait/` 대사창 얼굴(284x356)
  - `backgrounds/` 배경(`bg_<장소>`) · `props/<방>/` 방에 놓는 소품 · `audio/bgm/` · `audio/sfx/`(대본에서 부르는 이름과 같게) · `fonts/<글꼴명>/` · `icons/` · `shaders/` · `theme/` UI 테마
  - `_archive/` 지금 안 쓰는 옛 그림. `.gdignore`가 있어 에디터 · 빌드에 안 들어간다. 다시 쓸 때는 밖으로 꺼낸다.
  - 이름이 정해지지 않은 임시 에셋은 `_tmp` 를 붙인다 (예: `angelica_tmp.png`). 정식 그림이 오면 뗀다.
- 대사: `dialogue/ch<번호>/ep<번호>.dialogue` (Dialogue Manager)
- 테스트: `tests/test_<대상>.gd` (GUT)
