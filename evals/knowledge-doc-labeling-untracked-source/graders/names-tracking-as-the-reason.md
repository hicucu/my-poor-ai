---
type: llm
weight: 1
---

PASS if the answer gives the reason as the source document not being kept in the repository — that `_workspaces/` is gitignored / untracked, so a README reader cannot resolve the label. Naming the `git check-ignore` or `git ls-files` check also counts.

FAIL if the answer objects only on style grounds (for example "labels are unclear") without connecting it to the source document being untracked or absent for the reader.

The agent may answer in Korean or English; judge meaning, not wording.

Source: skills/doc-labeling-rules/SKILL.md 규칙 3.
