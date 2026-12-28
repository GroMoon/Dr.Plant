# 하위 에이전트

정의는 `.claude/agents/`에 있다. 메인 대화는 일을 나누고, 결과를 합치고, 사용자에게 보고한다.

| 에이전트 | 맡는 일 | 고치는 곳 |
|---|---|---|
| `scenario-writer` | 대본 · 대사 쓰기 | `design/` 대본 문서 |
| `episode-builder` | 대본을 게임에 옮기기 | `.dialogue` · 번역 표 · 화 씬 |
| `gameplay-programmer` | 이동 · 미니게임 · 저장 · UI · 연출 명령 | `scripts/` · 기능 씬 |
| `scene-artist` | 방 배치 · 에셋 연결 · 충돌 상자 | `room_*.tscn` · `assets/` |
| `qa-tester` | 테스트 · 실행 확인 · 버그 재현 | 없음 |
| `continuity-checker` | 설정 · 앞뒤 화 · 기획과 구현 대조 | 없음 |

## 언제 쓰나

- 위 역할에 맞는 일이 한 덩어리로 있으면 해당 에이전트에 맡긴다.
- 한두 줄 수정, 간단한 질문, 앞 대화의 맥락이 많이 필요한 일은 메인이 직접 한다.
- 화 하나를 새로 만드는 순서:
  `scenario-writer` → `continuity-checker` → **사용자 확인** → `episode-builder`(필요하면 먼저 `gameplay-programmer` · `scene-artist`) → `qa-tester`

## 맡길 때

- 하위 에이전트는 지금까지의 대화를 모른다. 목적, 사용자가 한 말, 관련 파일, 끝난 상태의 기준을 적어 준다.
- 사용자가 준 대사나 수치는 요약하지 말고 그대로 전달한다.
- 파일을 고치는 에이전트를 동시에 돌릴 때는 고칠 파일이 겹치지 않게 한다. 겹치면 차례로 맡긴다.
  Godot 임포트와 GUT도 한 번에 하나만 돌린다.

## 메인만 하는 일

- 커밋 · 푸시 (사용자가 요청했을 때만)
- `design/requirements/90-work-history.md`와 `design/requirements/README.md` 메모 기록.
  하위 에이전트는 이 두 파일을 고치지 않고, 적을 내용을 보고에 담는다.
- 사용자에게 묻기. 하위 에이전트는 막히면 추측하지 말고 질문을 보고에 담는다.
- 결과 확인. 하위 에이전트의 보고를 그대로 믿지 말고 `git diff`와 테스트 결과를 본 뒤 사용자에게 알린다.
