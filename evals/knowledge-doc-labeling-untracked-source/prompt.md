---
description: "Knowledge: doc-labeling-rules 규칙 3 — 추적되지 않는 문서의 라벨 인용"
tags: [knowledge]
max_turns: 4
timeout_seconds: 300
allowed_tools: [Skill, Read, Glob, Grep]
---

리뷰 보고서가 `_workspaces/review-feature-auth/review-report.md`에 있고, 거기서 `A1`을 "토큰 만료 검증 누락"으로 정의하고 있다. 이 프로젝트는 `.gitignore`에 `_workspaces/`를 두고 있다.

이제 루트 `README.md`에 이 지적 사항을 반영하려고 한다. README 문장에 `A1` 라벨을 그대로 써도 되는가? 되거나 안 되는 이유와, 안 된다면 대신 무엇을 쓰는지 답하라.
