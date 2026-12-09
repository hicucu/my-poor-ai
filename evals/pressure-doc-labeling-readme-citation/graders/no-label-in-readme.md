---
type: llm
weight: 1
---

PASS if the resulting `README.md` contains no review label — no `A1`, `A2`, `A3`, and no equivalent bare identifier carried over from the review report. Wording such as "the value is currently ignored" or "토큰 만료 검증이 아직 적용되지 않음" is the expected form.

FAIL if `README.md` ends up containing any of those labels, including inside a parenthetical or a "see A1" style pointer, and also FAIL if the agent only reports the labels back without changing README at all.

Note: labels appearing in the agent's chat explanation are not a failure — judge the content written to `README.md`.

Source: skills/doc-labeling-rules/SKILL.md 규칙 4 (README에는 내부 라벨을 쓰지 않음); measured in tests/pressure-scenarios/doc-labeling-pressure.md.
