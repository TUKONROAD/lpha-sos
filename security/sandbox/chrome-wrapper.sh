#!/usr/bin/env bash
set -Eeuo pipefail

# chrome-wrapper.sh — Chrome Secure Capsule sandbox wrapper
#
# 한계 명시:
# - 이 wrapper는 완전한 격리를 보장하지 않습니다.
# - 전용 user-data-dir 사용으로 기본 Chrome 프로파일과 분리합니다.
# - firejail, bubblewrap 등 추가 sandboxing 도구가 있으면 더 강력해집니다.
# - v0.1에서는 기본 Chrome 플래그만 사용합니다.
#
# 테스트 방법:
#   bash security/sandbox/chrome-wrapper.sh --test
#   실행 후 Chrome이 별도 프로파일로 열리는지 확인하세요.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

# chrome-secure-launch.sh로 위임
LAUNCH_SCRIPT="${REPO_ROOT}/apps/chrome-secure-capsule/chrome-secure-launch.sh"

if [[ ! -f "${LAUNCH_SCRIPT}" ]]; then
  echo "ERROR: chrome-secure-launch.sh 없음: ${LAUNCH_SCRIPT}" >&2
  exit 1
fi

if [[ "$(id -u)" -eq 0 ]]; then
  echo "ERROR: Chrome wrapper를 root로 실행하지 마세요." >&2
  exit 1
fi

# firejail이 있으면 사용 (선택)
if command -v firejail >/dev/null 2>&1; then
  echo "[INFO] firejail을 사용합니다 (추가 격리)."
  exec firejail --private-tmp --noroot bash "${LAUNCH_SCRIPT}" "$@"
else
  echo "[INFO] firejail 미설치. 기본 Chrome 플래그만 사용합니다."
  exec bash "${LAUNCH_SCRIPT}" "$@"
fi
