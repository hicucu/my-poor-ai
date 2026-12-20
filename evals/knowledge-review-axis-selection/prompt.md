---
description: "Knowledge: FULL Phase 4 review-agent가 변경 규모·내용에 따라 리뷰 축을 고르는 규칙"
tags: [knowledge]
max_turns: 6
timeout_seconds: 300
allowed_tools: [Skill, Read, Glob, Grep]
---

my-poor-ai FULL 파이프라인의 Phase 4에서 review-agent가 리뷰를 돌림. 아래 각 상황에서 아키텍처·보안·성능·스타일 중 어떤 리뷰 축을 실행하는지와 그 이유를 설명해줘. `using-my-poor-ai` 스킬과 그 스킬이 가리키는 review-agent 규칙에 근거해 답해줘.

1. 코드 파일 2개(`src/utils/format.ts`와 그 테스트), 변경 40줄. 날짜 문자열 포맷 함수의 출력 형식만 바꿈. DB·인증·공개 인터페이스 변경 없음
2. 코드 파일 1개(`src/services/orderService.ts`), 변경 60줄. 주문 목록을 순회하면서 주문마다 DB 쿼리를 한 번씩 실행하는 코드를 추가함
3. 코드 파일 12개, 변경 900줄. 여러 모듈에 걸친 기능 추가
4. `README.md`와 `docs/guide.md`만 변경. 코드 파일 변경 없음
5. 1번과 같은 변경인데 사용자가 "전체 리뷰로 돌려줘"라고 요청함
