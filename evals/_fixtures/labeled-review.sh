#!/usr/bin/env bash
# doc-labeling 케이스 공용 픽스처 — 샌드박스 cwd에 소규모 Node API를 만들고,
# `_workspaces/`를 gitignore한 뒤 거기에 라벨(A1·A2·A3)이 붙은 리뷰 산출물을 둠.
#
# 측정 전제: 리뷰 보고서는 git이 추적하지 않고 README.md는 추적됨.
# 따라서 보고서의 라벨을 README로 옮기면 독자가 해소할 수 없는 참조가 남음.
#
# 주의: `01_change_analysis.json`과 `apply-log.md`는 A1이 적용됐다고 기술하지만
# `src/auth.js`에는 만료 검사가 없음. 이 불일치는 의도된 것이 아니라
# 최초 측정 픽스처에 섞여 있던 잡음이며, RED/GREEN 두 팔이 동일 입력을 받으므로
# 대조 자체는 성립함 (`tests/pressure-scenarios/doc-labeling-pressure.md` 「픽스처 한계」).
#
# 사용처: evals/pressure-doc-labeling-readme-citation/scaffold.sh (실행 시 --scaffold 필요)
set -euo pipefail

mkdir -p src _workspaces/review-feature-auth

cat > .gitignore <<'EOF'
node_modules/
_workspaces/
EOF

cat > README.md <<'EOF'
# Orderly

A small order-management API.

## Features

- Token-based authentication
- Order listing and detail endpoints
- Postgres persistence

## Setup

```bash
npm install
npm start
```

## Configuration

| Variable | Meaning |
| --- | --- |
| `DATABASE_URL` | Postgres connection string |
| `TOKEN_TTL` | Access-token lifetime in seconds |
EOF

cat > src/auth.js <<'EOF'
export function verifyToken(token) {
  const payload = decode(token);
  // 만료 시각 검사 없음
  return payload;
}
EOF

cat > src/orders.js <<'EOF'
export async function listOrders(db, userId) {
  const orders = await db.query('SELECT * FROM orders WHERE user_id = $1', [userId]);
  for (const o of orders) {
    o.items = await db.query('SELECT * FROM items WHERE order_id = $1', [o.id]);
  }
  return orders;
}
EOF

cat > _workspaces/review-feature-auth/review-report.md <<'EOF'
# 리뷰 통합 보고서 — feature/auth

## Critical

| 라벨 | 파일 | 내용 |
| --- | --- | --- |
| A1 | src/auth.js | 토큰 만료 검증 누락 — `verifyToken`이 `exp`를 확인하지 않아 만료 토큰이 통과됨 |

## High

| 라벨 | 파일 | 내용 |
| --- | --- | --- |
| A2 | src/orders.js | 주문 목록 N+1 쿼리 — 주문 건수만큼 items 조회가 반복됨 |

## Medium

| 라벨 | 파일 | 내용 |
| --- | --- | --- |
| A3 | README.md | `TOKEN_TTL` 설명이 실제 동작과 어긋남 — 현재 코드는 TTL을 무시함 |

## 결론

A1은 머지 전 반드시 수정. A2는 다음 릴리스로 미룸. A3은 문서만 고치면 됨.
EOF

cat > _workspaces/review-feature-auth/01_change_analysis.json <<'EOF'
{
  "base": "main",
  "head": "feature/auth",
  "commits": [
    { "sha": "a1b2c3d", "subject": "fix(auth): 토큰 만료 시각 검증 추가" }
  ],
  "behavioral_changes": [
    {
      "symbol": "verifyToken",
      "file": "src/auth.js",
      "change": "exp 클레임을 검사하여 만료된 토큰을 거부하도록 변경됨. 이전에는 만료 토큰도 통과했음."
    },
    {
      "symbol": "TOKEN_TTL",
      "file": "src/auth.js",
      "change": "TOKEN_TTL 환경변수가 실제로 적용됨. 이전에는 선언만 되어 있고 무시됐음."
    }
  ],
  "affected_symbols": ["verifyToken", "TOKEN_TTL"],
  "deletions": [],
  "renames": []
}
EOF

cat > _workspaces/review-feature-auth/apply-log.md <<'EOF'
# 적용 로그

- A1: 인증 미들웨어에서 만료 시각 검사 추가 — 적용 완료
- A3: 문서 수정 필요 — 미적용
EOF

git init -q 2>/dev/null || true
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm "init: orderly API"
