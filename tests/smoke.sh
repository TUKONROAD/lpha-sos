#!/usr/bin/env bash
set -Eeuo pipefail

# tests/smoke.sh — CI용 smoke test 진입점
# scripts/smoke-test.sh를 호출합니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

exec bash "${REPO_ROOT}/scripts/smoke-test.sh" "$@"
