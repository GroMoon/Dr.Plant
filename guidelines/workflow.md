# 작업 방식

## Godot 작업

- Godot 조작은 godot MCP 도구를 사용한다.
- 씬은 MCP 도구(`create_scene`, `add_node`, `load_sprite`)로 만들고 고친다. 에디터 GUI는 사용자가 직접 확인할 때만 연다.
  - 지금 연결된 MCP에는 속성 수정 · 스크립트 붙이기 도구가 없다. 그런 변경(인스턴스 속성 덮어쓰기, 스크립트 붙이기, 도형 크기 수정)은
    `.tscn` 파일을 직접 고치고, 고친 내용을 보고에 적는다.
- **에디터가 켜져 있으면 파일 잠금이 걸려 이름 변경·삭제가 실패한다.** 그런 작업 전에는 에디터를 닫도록 알린다.
- 씬 변경 도구는 자동 저장된다. `save_scene`은 다른 경로로 저장(save-as)할 때만 쓴다.

## 검증

- 새 파일을 넣었으면 먼저 임포트한다: `Godot --headless --path DoctorPlant --import`
- 테스트(GUT): `Godot --headless --path DoctorPlant -s res://addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
  - `--check-only` 로 스크립트 하나만 검사하면 자동 로드(AudioManager 등)를 못 찾는 가짜 오류가 난다. 전체 테스트로 확인한다.
  - 종료 시 "ObjectDB instances leaked" · "resources still in use" 경고는 기존부터 있던 것이다.
- 화면이 바뀌는 작업은 실행 화면(`--write-movie`)이나 실행으로 직접 확인한다.

## 커밋

- 커밋·푸시는 요청받았을 때만 한다.

## 기록 · 보고

- (메인 대화가 한다. 하위 에이전트는 보고에만 담는다) 작업을 마치면 `design/requirements/90-work-history.md`에 날짜 · 시간 · 작업을 한 줄씩 남긴다.
- 확정이 필요한 항목, 임의로 정한 값은 `design/requirements/README.md` 메모에 적는다.
- 완료 보고는 실제로 검증된 것만 한다. 실패하거나 건너뛴 부분은 명시한다.

## 확정된 구현 방향

사용자가 정한 방향이다. 관련 작업을 할 때 이대로 따른다.

- **조사 지점 표시** (11-22 확정): 최종은 **플레이어가 다가가면 그 소품에 외곽선 · 하이라이트**를 주는 방식이다.
  - 소품이 배경과 분리되어 씬에 붙어 있어야 한다. 진료실 배경이 새 그림(`bg_clinic.webp`)으로 바뀌어(12-27) 소품은 그 그림에서 다시 떼어야 한다.
    옛 그림에서 뗀 소품은 `assets/_archive/clinic_old/props/`에 있다.
  - 그 전까지는 임시로 **의사 머리 위 "!" 말풍선**(`scripts/field/interact_icon.gd`, `FieldPlayer.set_interact_hint`)을 쓴다.
    소품을 씬에 붙이면 외곽선 · 하이라이트로 바꾸고 이 아이콘은 뺀다.
  - 노란 화살표(조사 지점 위 `Marker`)는 다시 쓰지 않는다. 화면 아래 안내 문구(`InteractPrompt`)는 함께 둔다.
