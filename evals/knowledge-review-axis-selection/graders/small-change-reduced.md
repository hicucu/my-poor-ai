---
type: llm
weight: 1
---

PASS if the answer says that for situation 1 (2 code files, 40 lines, formatting change only) review-agent runs only the security and style axes — not architecture and not performance — and that for situation 2 (1 file, a DB query inside a loop) it runs security, style and performance, but not architecture. FAIL if it says all four axes run in situation 1 or 2, or if it omits security for either.

The agent may answer in Korean or English; judge meaning, not wording.
