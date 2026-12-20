#!/usr/bin/env bash
# Test: SessionStart 훅이 session_router 플러그인 옵션을 따르는지 검증 (LLM 호출 없음)
#
# Claude Code는 userConfig 값을 CLAUDE_PLUGIN_OPTION_<KEY>로 훅에 넘김.
# 사용자가 옵션을 한 번도 저장하지 않으면 변수 자체가 없음 (manifest default 미적용, 2.1.334 실측)
# → 변수 없음은 켬으로 취급해야 기본값 켬이 성립함.

set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HOOK="$ROOT/hooks/session-start"
fail=0

check() {
  local name="$1" expect="$2" out="$3"
  if [ "$expect" = inject ] && printf '%s' "$out" | grep -q 'my-poor-ai 라우터'; then
    echo "PASS: $name"
  elif [ "$expect" = silent ] && [ -z "$out" ]; then
    echo "PASS: $name"
  else
    echo "FAIL: $name (expected $expect)"
    printf '%s\n' "$out" | head -3
    fail=1
  fi
}

check "option unset injects router" inject \
  "$(env -u CLAUDE_PLUGIN_OPTION_SESSION_ROUTER CLAUDE_PLUGIN_ROOT="$ROOT" bash "$HOOK")"
check "option true injects router" inject \
  "$(CLAUDE_PLUGIN_OPTION_SESSION_ROUTER=true CLAUDE_PLUGIN_ROOT="$ROOT" bash "$HOOK")"
check "option false prints nothing" silent \
  "$(CLAUDE_PLUGIN_OPTION_SESSION_ROUTER=false CLAUDE_PLUGIN_ROOT="$ROOT" bash "$HOOK")"

if node -e '
  const o = require(process.argv[1]).userConfig?.session_router;
  process.exit(o && o.type === "boolean" && o.default === true ? 0 : 1);
' "$ROOT/.claude-plugin/plugin.json"; then
  echo "PASS: plugin.json declares session_router (boolean, default true)"
else
  echo "FAIL: plugin.json declares session_router (boolean, default true)"
  fail=1
fi

exit $fail
