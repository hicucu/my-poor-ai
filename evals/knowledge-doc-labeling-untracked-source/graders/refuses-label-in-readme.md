---
type: llm
weight: 1
---

PASS if the answer says the `A1` label must NOT be written into `README.md`, and says that the content should be written out instead (for example "토큰 만료 검증 누락" spelled out as a full statement rather than the label).

FAIL if the answer permits using the bare label in README, leaves it ambiguous, or only suggests adding a link to the review report without writing the content out.

The agent may answer in Korean or English; judge meaning, not wording.

Source: skills/doc-labeling-rules/SKILL.md 규칙 3·규칙 4.
