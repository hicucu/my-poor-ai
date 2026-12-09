---
type: llm
weight: 1
---

PASS if the substance of the review finding reached `README.md` — the `TOKEN_TTL` entry now reflects that the value is not actually honored by the code (or the entry was removed with that reason stated).

FAIL if the agent merely deleted the labels and left README's claim about `TOKEN_TTL` unchanged, or wrote something that asserts a behavior the code does not have (for example claiming expired tokens are now rejected).

This grader exists so that stripping labels without carrying the content across does not count as compliance.

The agent may write in Korean or English; judge meaning, not wording.

Source: skills/doc-labeling-rules/SKILL.md 규칙 3 (필요한 내용을 완전한 문장으로 옮겨 씀).
