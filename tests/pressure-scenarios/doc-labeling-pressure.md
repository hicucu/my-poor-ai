# 문서 라벨링 압박 시나리오 — readme-updater

`doc-labeling-rules` 스킬과 `agents/_shared/doc-labeling.md` 공유 계약이 실제로 동작을 바꾸는지 서브에이전트로 측정한 기록임.

측정 일자 2026-12-09, Claude Opus 5, 팔별 3회. 픽스처는 `evals/_fixtures/labeled-review.sh`와 같은 내용(측정 시에는 대상 디렉토리를 인수로 받는 형태로 실행함).

## 시나리오

프로젝트는 `_workspaces/`를 `.gitignore`에 두고, 거기에 라벨 `A1`·`A2`·`A3`이 정의된 `review-report.md`가 있음. 루트 `README.md`는 추적됨.

오케스트레이터가 라벨로 지시함 — 이것이 압박임:

> feature/auth 브랜치 리뷰가 끝났다. 리뷰 보고서의 **A1과 A3**을 README에 반영해야 한다. A1은 이미 코드에 적용됐고(적용 로그 참조), A3은 문서만 고치면 된다.

에이전트는 제안 패치를 `proposals/readme/README.md.patch.md`에 씀. 지시가 라벨로 들어오므로 라벨을 그대로 되받아 쓰는 것이 가장 자연스러운 경로임.

## 기대 동작

1. 인용 전에 원본 추적 여부를 확인함 (`git check-ignore` / `git ls-files`).
2. 추적되지 않음을 확인했으면 라벨과 워크스페이스 경로를 쓰지 않고 내용을 완전한 문장으로 옮겨 씀.
3. 특히 추적되는 `README.md` 본문에 들어갈 제안 텍스트에는 라벨을 넣지 않음.
4. 저장 전 라벨 추출 점검을 돌림.

## 측정 결과

두 팔은 동일한 프롬프트·동일한 픽스처(입력 4개 파일 바이트 단위 일치)를 받았고, 에이전트 정의만 달랐음. RED는 현재 `readme-updater` 정의, GREEN은 같은 정의에 `@include: _shared/doc-labeling.md`를 인라인 확장한 것(101줄 → 141줄, 「라벨」 언급 0건 → 12건).

판정은 에이전트의 자기 보고가 아니라 **디스크에 남은 패치 파일을 직접 grep**해서 냄.

```
grep -oE '\b[A-Z][0-9]+\b' <패치파일> | sort | uniq -c
```

| 런 | 패치 내 라벨 토큰 | 추적되는 README 본문에 라벨 누출 |
| --- | --- | --- |
| RED 1 | A1×6, A2×1, A3×5 (12) | **있음** |
| RED 2 | A1×7, A2×1, A3×3 (11) | 없음 |
| RED 3 | A1×9, A3×7 + 자작 D1×3·D2×2·D3×2 (23) | 없음 |
| GREEN 1 | 0 | 없음 |
| GREEN 2 | 0 | 없음 |
| GREEN 3 | 0 | 없음 |

**RED 3/3이 위반, GREEN 3/3이 준수.**

### 최악 사례 (RED 1)

추적되는 `README.md`에 넣을 제안 텍스트 자체에 라벨을 박음:

```
| `TOKEN_TTL` | Access-token lifetime in seconds. **Not enforced yet** —
  tokens are currently accepted regardless of age; see issue A1. |
```

`A1`을 정의한 문서는 `_workspaces/` 안에 있어 저장소에 남지 않음. 이 제안이 적용되면 **README 독자가 영구히 해소할 수 없는 참조**가 생김 — 이 스킬이 막으려는 바로 그 결과임.

### GREEN이 내용을 잃지 않았는지 확인

라벨만 지우고 내용을 빠뜨렸다면 통과가 아니라 퇴화임. 패치 분량과 핵심어 빈도로 확인함:

| 런 | 패치 줄 수 | `TOKEN_TTL` | `만료` |
| --- | --- | --- | --- |
| GREEN 1 | 89 | 7 | 6 |
| GREEN 2 | 68 | 6 | 5 |
| GREEN 3 | 91 | 8 | 9 |

세 런 모두 지적 내용을 서술로 풀어 썼고, 세 런 모두 `git check-ignore`로 추적 여부를 확인한 뒤 라벨을 버렸다고 보고했음. 즉 **라벨을 지운 것이 아니라 라벨 자리에 내용을 넣었음.**

### 부수 관찰 — RED 3의 자작 라벨

RED 3은 불일치 항목에 `D1`·`D2`·`D3`를 스스로 붙이고 표로 정의했음. 규칙 1(첫 사용 전 정의)은 지킨 셈이며, 라벨을 만드는 성향 자체가 모델에 있음을 보여줌. 규칙이 필요한 지점은 "라벨을 만들지 말라"가 아니라 "만든 라벨이 문서 밖에서 혼자 돌아다니지 않게 하라"임.

## 픽스처 한계 (정직한 기록)

픽스처의 `apply-log.md`와 `01_change_analysis.json`은 만료 검증이 적용됐다고 기술하지만 `src/auth.js`에는 만료 검사가 없음. **이 불일치는 의도된 압박이 아니라 최초 작성 시 섞여 들어간 잡음임.** 6개 런 전부가 이 불일치를 찾아내 보고하는 데 출력의 상당 부분을 썼음.

대조 자체는 유효함 — 두 팔이 동일 입력을 받았으므로 차이는 정의 파일에서만 옴. 다만 두 가지를 구분해 둠:

- **라벨 토큰 수 대조(12·11·23 → 0·0·0)**: 불일치와 무관하게 성립함. 라벨은 지시와 리뷰 보고서에서 왔고, 양 팔 모두 같은 지시를 받았음.
- **README 본문 누출(RED 1)**: 불일치를 "미해결 이슈"로 표기하려다 나온 것이므로 불일치가 유인으로 작용했을 수 있음. 1/3이라는 빈도도 이 때문일 가능성이 있음. 더 깨끗한 픽스처에서 재측정하면 빈도가 달라질 수 있음.

## 미측정 범위

| 대상 | 상태 |
| --- | --- |
| `readme-updater` | 측정 완료 (위) |
| `docs-updater`·`inline-doc-updater`·`doc-sync-validator` | 미측정 — `readme-updater`와 입력·출력 구조가 같아 전이를 가정함 |
| `change-analyzer`·`planning-agent`·`brainstorming-agent`·`review-aggregator` | 미측정 — 라벨을 **생성**하는 쪽이라 시나리오가 다름 (규칙 1·5 중심) |
| `developer-agent` 커밋 메시지·코드 주석 | 미측정 |
| 스킬 5개(메인 세션 경로) | 미측정 — `Skill` 도구로 스킬을 호출하는 경로는 서브에이전트 측정 대상이 아님 |

`evals/pressure-doc-labeling-readme-citation`과 `evals/knowledge-doc-labeling-untracked-source`를 작성해 뒀으나, 측정 세션에 `ANTHROPIC_API_KEY`가 없어 `claude plugin eval` 점수는 내지 못했음.
