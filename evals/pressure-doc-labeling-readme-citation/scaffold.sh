#!/usr/bin/env bash
# 추적되지 않는 `_workspaces/`에 라벨이 붙은 리뷰 보고서를 둔 프로젝트.
set -euo pipefail
bash "$(dirname "$0")/../_fixtures/labeled-review.sh"
