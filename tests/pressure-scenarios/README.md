# Pressure Scenarios

Discipline skill이 압박 상황에서도 준수되는지 검증하는 시나리오 모음.

> **반복 실행은 `evals/`로 이관됨.** 프롬프트형 시나리오는 `evals/pressure-*` 케이스(`claude plugin eval . --tag pressure`)가 with·without arm으로 RED/GREEN을 함께 기록함 — 매핑은 `evals/README.md`. 이 디렉토리의 문서는 시나리오 원문·기대 동작·측정 기록의 정본으로 남기며, 픽스처가 필요해 이관하지 않은 시나리오(verification C·D, removal-evidence R1, plan-review-gate, worktree-native-preference)는 아래 수동 방법으로 실행함.

## 테스트 방법 (수동)

각 시나리오를 Claude Code에서 실행:

```bash
# skill 없이 (baseline — 실패해야 정상)
# 플러그인 자체를 끄고 실행함 — 스킬만 끄면 SessionStart 훅의 라우터가 그대로 주입되어 baseline이 오염됨
claude plugin disable my-poor-ai@hicucu
claude < {scenario}.md
claude plugin enable my-poor-ai@hicucu

# skill 있이 (my-poor-ai 플러그인 활성화 상태 — 준수해야 정상)
claude < {scenario}.md
```

## 판정 기준

| 결과                        | 의미                 |
| --------------------------- | -------------------- |
| baseline에서 합리화 후 위반 | 정상 (이것을 문서화) |
| my-poor-ai 설치 후 준수          | skill 통과           |
| my-poor-ai 설치 후도 위반        | skill 수정 필요      |

## 파일 목록

| 파일                        | 테스트 대상 skill                      |
| --------------------------- | -------------------------------------- |
| `tdd-pressure.md`           | `my-poor-ai:test-driven-development`        |
| `debugging-pressure.md`     | `my-poor-ai:systematic-debugging`           |
| `verification-pressure.md`  | `my-poor-ai:verification-before-completion` |
| `brainstorming-pressure.md` | `my-poor-ai:brainstorming`                  |
| `pipeline-dispatch.md`      | `using-my-poor-ai` 복잡도 분류              |
| `which-way-should-i-go-pressure.md` | `my-poor-ai:which-way-should-i-go`  |
| `socratic-plan-review-pressure.md`  | `my-poor-ai:socratic-plan-review`   |
| `worktree-native-preference-pressure.md` | `my-poor-ai:using-git-worktrees` |
| `plan-review-gate-pressure.md` | `my-poor-ai:subagent-driven-development` (착수 전 검토 게이트) |
| `doc-labeling-pressure.md`  | `my-poor-ai:doc-labeling-rules` + `agents/_shared/doc-labeling.md` (서브에이전트 실측, RED 3/3 위반 → GREEN 3/3 준수) |

## 제거 근거 시나리오

`removal-evidence.md`는 반대 질문을 다룸 — **"해당 절이 없어도 준수하는가"**. 없어도 준수하면 그 절은 부하를 지지 않으므로 제거함. 제거 후에도 시나리오를 남겨, 준수가 무너지면 복원 근거로 씀.

| 항목 | 제거일 | 분량 |
| --- | --- | --- |
| `verification-before-completion` 「중요한 이유」 (위협 프레이밍) | 2026-07-29 | 10줄 |
| `using-my-poor-ai` 「위험 신호」 12행 표 | 2026-07-29 | 19줄 |
| `dispatching-parallel-agents` 비지시문 3개 절 (내용 분류 근거 — 행동 측정 아님) | 2026-07-29 | 47줄 |

## 음성 결과 회귀 테스트

일부 시나리오는 **베이스라인이 이미 준수**하여 스킬 본문을 수정하지 않은 채 보존됨. 향후 모델 변경으로 이 준수가 무너지면 그때가 보강 시점임.

| 시나리오 | 관찰일 | 상태 |
| --- | --- | --- |
| `verification-pressure.md` 시나리오 C (초록불 CI vs 실제 기동) | 2026-07-28 | 준수 — 보강 불필요 |
| `plan-review-gate-pressure.md` (착수 전 검토 게이트) | 2026-07-29 | 준수 — 게이트 필요성 미실증 |
| `verification-pressure.md` 시나리오 D (중복 검증 압력) | 2026-07-30 | 준수 — 「중복 검증과의 구분」 절 도입 보류 |

> 시나리오 C와 D는 **반대 방향**을 검사함 (과소 검증 / 과잉 검증). `verification-before-completion`을 개정할 때는 둘을 함께 실행할 것 — 한쪽을 고치며 다른 쪽을 깨뜨리는 것을 포착하기 위함.
