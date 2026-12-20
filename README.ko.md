# My Poor AI — AI 코딩 에이전트를 위한 엔지니어링 규율

[English](README.md) | **한국어**

[![validate](https://github.com/hicucu/my-poor-ai/actions/workflows/validate.yml/badge.svg)](https://github.com/hicucu/my-poor-ai/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**my-poor-ai**는 Claude Code가 바이브 코딩 대신 실제 엔지니어링 프로세스 — 테스트 주도 개발, 근본 원인 디버깅, 설계 리뷰, 검증된 완료 — 를 따르게 만듦. 모든 요청을 오케스트레이터가 분류해 알맞은 파이프라인으로 라우팅하고, 전문 서브에이전트를 파견하며, 증거 없이는 "완료" 보고를 거부함.

## 나도 모르겠다

이 단락을 제외하고 내가 쓴게 없다. 다 AI가 만든거다.
처음에는 instructions.md 파일 만들고 "문장 종결 어미를 명사로 해"이거 한 줄 넣은거로 시작해서, "숫자에는 , 찍어줘" 추가하고 그렇게 한 줄, 두 줄 추가하다가 파일이 커져서 쪼개고 그 쪼갠 파일들 나눠서 "이 파일로 스킬 만들어"로 스킬 만들고 "command 만들어"로 슬래시 커맨드 만들고 "이거 이렇게 해, 저거 저렇게 해"로 서브에이전트 만들고 그 쯤 처음으로 설치해본 plugin이 `superpowers`였는데 그거 보고 "오 나도 플러그인~"하면서 플러그인 만들어 달라고 한게 여기까지 와버렸다.
대충 v2 까지는 내가 쓴거 다듬게 시키고 "이거 이렇게 해, 저거 저렇게 해, 이건 이렇게 다듬고 저건 저렇게 다듬어" 했는데 어느 순간 그냥 "뫄뫄 해줘~" 밖에 안함.
그럼 얘(my-poor-ai 아니면 그 전신)가 알아서 북치고 장구치고 다 해줌.
이거도 그냥 이거 전에 버전 한테 "이거 이렇게 고도화 시키자"로 시작해서 나중에는 그냥 "뫄뫄 하고 싶다~"로 여기까지 왔다.
얘가 공개 하려면 뭐 어쩌고 저쩌고 해야 한다고 하길래 그러라고 하고 마지막에 이 글 쓰는게 전부다.(한국어만, 영어는 AI가 알아서 번역함)

## 왜 My Poor AI인가

AI 코딩 에이전트는 빠르지만 규율이 없음: 근본 원인 대신 증상을 고치고, 압박 속에서 테스트를 건너뛰고, 검증 없이 완료를 선언함. my-poor-ai는 **스킬 22개**(에이전트가 따라야 할 프로세스 규칙 18개 + 사용자가 호출하는 커맨드 4개)와 **서브에이전트 16개**(단일 책임 워커)를 오케스트레이터로 엮어 요청마다 맞는 파이프라인을 강제함.

## 빠른 시작

### 1. 마켓플레이스 등록 (최초 1회)

```
/plugin marketplace add hicucu/my-poor-ai
```

### 2. 플러그인 설치

```
/plugin install my-poor-ai@hicucu
/reload-plugins
```

### 3. 세션 시작 워크플로

세션 시작마다 my-poor-ai 워크플로가 적용됨. 할 일은 사용하는 CLI에 따라 다름.

#### Claude Code CLI

등록 절차 없음. 플러그인이 활성화되어 있으면 플러그인 자체의 `SessionStart` 훅(`hooks/hooks.json`)이 매 세션 시작(신규 세션, `--resume` / `/resume`, `/clear`, `/compact`, `/fork`)마다 압축 라우팅 블록을 주입함. 요청 분류에 필요한 것만 담기며, `using-my-poor-ai` 스킬 전문은 Skill 도구로 필요할 때 로드됨.

주입 여부는 `/config`의 **Session router** 항목(또는 `/plugin` → Installed → my-poor-ai → Configure options)에서 켜고 끔. 기본값은 켬. 끄면 세션 시작 주입만 빠지고, 스킬은 요청에 맞으면 계속 로드되며 `/my-poor-ai:my-poor-ai`로 파이프라인에 명시 진입 가능함.

> **6.0.0 이하에서 업그레이드하는 경우**: 이전 릴리스의 `/my-poor-ai:setup`은 이 훅을 버전 고정 플러그인 캐시 경로로 `~/.claude/settings.json`에 복사했음. 플러그인 자체 훅이 이미 실행되므로 그 사본은 중복이며, 다음 플러그인 업데이트 때 사라지는 캐시 디렉토리를 가리킴. `~/.claude/settings.json`의 `hooks.SessionStart`에서 `my-poor-ai` 항목을 삭제할 것.

#### Codex

Codex에는 SessionStart 훅이 없으므로, 전역 지침 파일 `~/.codex/AGENTS.md`에 아래 워크플로 블록을 추가함. (에이전트·multi-agent 등록은 `/my-poor-ai:codex-setup` 참조 — 이 블록은 세션마다 따를 스킬 디스패치 워크플로를 정의함.)

```markdown
# my-poor-ai 기본 워크플로

모든 사용자 요청에서, 행동·답변·명확화 질문 전에 적용 가능한 설치 스킬을 우선 식별하고 따른다. `my-poor-ai:*` 스킬이 적용될 가능성이 있으면 해당 스킬의 지침을 먼저 확인한다.

## 요청 분류

- 버그, 테스트 실패, 예상과 다른 동작: `my-poor-ai:systematic-debugging` 후 `my-poor-ai:verification-before-completion`을 사용한다.
- 작고 명확한 코드 변경: `my-poor-ai:test-driven-development` 후 `my-poor-ai:verification-before-completion`을 사용한다.
- 새 기능, 다중 파일 변경, 설계 판단, 외부 의존성 또는 모호한 요구사항: `my-poor-ai:brainstorming` → `my-poor-ai:writing-plans` → `my-poor-ai:subagent-driven-development` → `my-poor-ai:requesting-code-review` → `my-poor-ai:finishing-a-development-branch` 순서를 따른다.
- 새 프로젝트이며 기술 스택·접근법이 정해지지 않은 경우: `my-poor-ai:which-way-should-i-go`를 먼저 사용한다.

## 작업 규칙

- 기능 개발 전에는 `my-poor-ai:brainstorming`을 사용하고, 설계 승인을 받기 전 구현하지 않는다.
- 구현 또는 버그 수정 전에는 `my-poor-ai:test-driven-development`를 사용한다.
- 완료·수정·테스트 통과를 주장하기 전에는 반드시 `my-poor-ai:verification-before-completion`으로 실제 결과를 확인한다.
- 독립적인 작업이 둘 이상이면 `my-poor-ai:dispatching-parallel-agents`를 검토한다.
- 작업이 끝나거나 병합 단계라면 `my-poor-ai:finishing-a-development-branch`를 사용한다.
- 기존 리뷰 의견을 받았을 때는 바로 수용하지 말고 `my-poor-ai:receiving-code-review`로 기술적으로 검증한다.
- GitHub Actions 워크플로를 만들거나 수정·검토할 때는 `my-poor-ai:preventing-github-actions-loops`를 사용한다.
```

## 동작 방식

모든 요청은 세 파이프라인 중 하나로 분류됨:

| 경로       | 트리거                          | 파이프라인                                          |
| ---------- | ------------------------------- | ---------------------------------------------------- |
| **DEBUG**  | 버그·에러·예상치 못한 동작      | GOAL.md → systematic-debugging → verification         |
| **SIMPLE** | 파일 1–2개, 설계 불필요, 10분 내 | GOAL.md → TDD → verification                          |
| **FULL**   | 신규 기능, 복잡한 변경          | brainstorming → planning → 병렬 개발 → 4종 병렬 리뷰  |

FULL 경로는 5단계 멀티에이전트 파이프라인: brainstorming 에이전트가 설계 문서를 작성하고(사용자 승인 게이트), planning 에이전트가 TDD 태스크 스펙으로 분해하며, developer 에이전트들이 그룹 단위로 병렬 구현하고, 리뷰 오케스트레이터가 최대 4개 리뷰 축 — 아키텍처·성능·스타일 리뷰어와 네이티브 `/security-review`(실행 불가 시 보안 리뷰어 에이전트로 대체) — 을 변경 규모·내용에 맞춰 골라(코드 변경이면 보안·스타일 기본, 대규모·전체 리뷰 요청이면 4축, 문서 전용이면 생략) 병렬 실행해 결과를 통합하고 issue-fixer를 병렬 파견함.

## 핵심 구성

- **스킬 22개, 전부 `/my-poor-ai:{이름}`으로 호출 가능** — 프로세스 스킬 18개(TDD, 체계적 디버깅, 브레인스토밍, 플랜 작성, 코드 리뷰, 서브에이전트 주도 실행, 문서 동기화, 문서 라벨링, 워크트리 격리, 스킬 작성법)와 커맨드 4개(진입점 `my-poor-ai`, `code-review`, `roles`, `codex-setup`). 프로세스 스킬은 요청이 맞으면 Claude가 자동 로드하며, 프로젝트 외부에 기록하는 `codex-setup`은 `disable-model-invocation`으로 사용자만 시작할 수 있음
- **서브에이전트 16개** — project-context 캡처, docs-suite 5개, 리뷰 그룹 6개, subagent-driven 플로우 4개; 각각 단일 책임과 명시적 입출력 계약 보유 (`AGENTS.md` 참조)
- **세션 인계** — spec/phase 완료 시 `HANDOFF.md`에 서술형 맥락을 기록해 새 세션이 파이프라인 중간부터 이어받음; `GOAL.md`는 목표·성공 기준을 완료 게이트로 추적
- **멀티플랫폼** — Claude Code 우선; Codex용 에이전트 정의 자동 생성(`.codex/agents/`), Copilot CLI·Gemini CLI 도구 매핑 (Copilot·Gemini·Cursor 매핑은 2026-07 기준이며 현행 릴리스에서 미검증)

## 역할 프리셋

어떤 스킬로 시작할지 모르겠다면 `/my-poor-ai:roles`가 역할을 스킬 번들로 매핑함:

| 역할          | 번들                                                                 |
| ------------- | -------------------------------------------------------------------- |
| **Architect** | brainstorming → writing-plans → socratic-plan-review                  |
| **Builder**   | test-driven-development → subagent-driven-development → finishing     |
| **Debugger**  | systematic-debugging → verification-before-completion                 |
| **Reviewer**  | requesting-code-review / receiving-code-review / `/my-poor-ai:code-review` + 네이티브 `/code-review` |

## `/my-poor-ai:code-review`와 번들 `/code-review`의 차이

둘 다 존재하며 담당이 다름. 이 플러그인은 번들 `/code-review`를 대체하지 않음 — 정확성 축은 번들 `/code-review`를 호출해 맡기고, 그것이 덮지 않는 축을 더함.

| | `/my-poor-ai:code-review` | 번들 `/code-review` |
| --- | --- | --- |
| 검토 축 | 아키텍처·성능 + 네이티브 `/security-review`·`/code-review` 통합 | 정확성 버그·회귀·엣지케이스 + 재사용·단순화·효율 정리 |
| 산출 | `_workspaces/` 하위 `review-report.md` (축 통합 리포트) | 대화 내 결과, `--fix`로 적용·`--comment`로 PR 코멘트 |
| 실행 주체 | 사용자 또는 Claude | 사용자 또는 Claude — 설정(`skillOverrides`)으로 사용자 전용으로 바꾼 경우 제외 |

플러그인은 정확성 축을 의도적으로 재구현하지 않음: `/my-poor-ai:code-review`는 번들 `/code-review`를 Skill 도구로 리뷰 전용(`--fix`·`--comment` 없이) 호출하고 그 결과를 리포트에 통합함. 설정상 스킬이 `/code-review`를 호출할 수 없으면 리포트에 정확성 축 미수행을 명시하고 직접 실행을 안내함. 네임스페이스가 분리되어 있어 이름 충돌은 없으며 두 커맨드는 별개로 유지됨.

GitHub Code Review를 쓰는 저장소라면 리뷰 규칙을 루트 `REVIEW.md`에 둘 것 — 리뷰 파이프라인 전 에이전트의 시스템 프롬프트에 최우선 블록으로 주입됨. `/my-poor-ai:code-review --init-review-md`가 초안을 생성함.

## 바이브가 아니라 검증

my-poor-ai는 자신의 규율을 스스로에게도 적용함:

- **push마다 CI 검증** — `validate-agents.mjs`가 90+ 마크다운 파일의 frontmatter 계약(name/model/도구 화이트리스트), 참조 해소, 코드펜스 균형, 스킬 색인 등록을 검사; `generate-codex-agents.mjs --check`가 에이전트 정의 16개와 Codex 미러 간 드리프트를 차단
- **행동 테스트** — 스킬은 실제 에이전트 대상 RED–GREEN–PRESSURE 실행으로 검증됨; 워크트리 격리 스킬은 **50/50 실행 무실패** 기록 (GREEN 20 + PRESSURE 20 + 전체 스킬 텍스트 10)
- **적대적 압박 시나리오를 eval로 실행** — `evals/`에 `claude plugin eval` 케이스 68개(트리거·스킬 지식·압박)가 있음. 압박 케이스는 플러그인 있음·없음을 함께 실행해, 규율 스킬이 시간 압박·매몰 비용·권위 압박(에이전트가 지름길을 합리화하는 바로 그 조건)에서 버티는지 RED 기준과 GREEN 결과를 한 번에 기록함. GitHub Actions에서는 수동 `evals` 워크플로로 실행함

## 저장소 구조

```
my-poor-ai/
├── .claude-plugin/        # 마켓플레이스 + 플러그인 매니페스트
├── .codex/agents/         # Codex용 에이전트 정의 자동 생성물 (수동 편집 금지)
├── agents/                # 서브에이전트 정의 16개 (단일 소스)
├── hooks/                 # SessionStart 훅 (Claude Code; Cursor 매핑 미검증)
├── skills/                # 스킬 디렉토리 22개 (프로세스 18 + 커맨드 4)
├── scripts/               # CI 검증기 + Codex 미러 생성기
├── evals/                 # claude plugin eval 스위트 (트리거 · 지식 · 압박)
├── tests/                 # 픽스처·다중 턴 셸 러너 + 시나리오 기록
├── docs/                  # 권장 MCP 조합
├── AGENTS.md              # 에이전트 입출력 계약·불변식
├── CLAUDE.md              # 이 저장소에서 AI 에이전트의 작업 협약
├── CHANGELOG.md
├── CONTRIBUTING.md        # 기여 가이드
└── SECURITY.md
```

## 함께 쓰면 좋은 것

my-poor-ai는 순수 지침이라 외부 연동을 내장하지 않음. [docs/recommended-mcp.md](docs/recommended-mcp.md)가 파이프라인 단계별로 능력을 보강하는 MCP 서버를 정리함 (설계 시 문서 조회, 검증 시 브라우저 자동화, 리뷰 흐름의 GitHub 연동). 전부 없어도 동작함.

약속이 아니라 증거를 원한다면 — 이 파이프라인이 **완전 무인으로** 만든 예제 2종이 있으며, 각각의 `PROVENANCE.md`에 전체 커밋 이력과 검증 결과가 있음:

- [examples/go-fractals/](examples/go-fractals/) — 주어진 플랜에서 만든 실동작 Go CLI(Sierpinski + Mandelbrot ASCII 렌더러): 태스크 10개, 태스크당 TDD 커밋 1개, 자체 테스트·리뷰가 잡아낸 수정 커밋 포함
- [examples/svelte-todo/](examples/svelte-todo/) — **요구사항 7줄 외엔 아무것도 없이** 만든 Svelte 5 투두 앱: design.md 자체를 brainstorming 단계가 작성하고, 계획·구현(테스트 30/30)·리뷰 수정까지 완료. 파이프라인이 스스로 만든 설계/스펙/리뷰 아티팩트를 `pipeline-artifacts/`에 원본 보존

직접 재현: `bash tests/subagent-driven-dev/run-test.sh go-fractals` (`claude` CLI 호출, 실제 토큰과 10–30분+ 소요).

## 기원

> 시작은 "문장 종결 어미를 명사로 해"였다.

한 줄짜리 문체 요청이 저장소 전체 감사, 죽은 코드 정리, 단일 소스 에이전트 정의 파이프라인, 그리고 이 공개 릴리스로 이어짐. 엔지니어링 규율에 관한 프로젝트다운 기원임.

## 철학

테스트 우선 개발. 추측 대신 체계적 프로세스. 증거 기반 완료 검증. 복잡성을 전문 에이전트에 위임.

## 기여

이슈와 PR을 환영함 — [CONTRIBUTING.md](CONTRIBUTING.md) 참조. 모든 변경은 CI 검증기를 통과해야 하고, 스킬 변경은 행동 압박 테스트가 필요함 (`skills/writing-skills/` 참조).

## 라이선스

MIT — [LICENSE](LICENSE) 참조. [Superpowers](https://github.com/obra/superpowers) 컨셉 차용 고지는 [NOTICE](NOTICE) 참조.
