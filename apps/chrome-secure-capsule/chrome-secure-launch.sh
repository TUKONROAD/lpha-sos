#!/usr/bin/env bash
set -Eeuo pipefail

# chrome-secure-launch.sh — Chrome Secure Capsule 보안 실행 스크립트
#
# Chrome을 LPHA-SOS 보안 프로파일로 실행합니다.
# - 별도 user-data-dir 사용
# - 백그라운드 실행 비활성화
# - 비밀번호 저장 비활성화
# - 자동완성 최소화
# - 불필요한 동기화 비활성화
# - root 실행 거부

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

PROFILE_DIR="${HOME}/.config/lpha-sos/chrome-capsule"
POLICY_DIR="${HOME}/.config/lpha-sos/chrome-policies"
LPHA_VAULT_URL="http://127.0.0.1:47831"

# root 실행 거부
if [[ "$(id -u)" -eq 0 ]]; then
  echo "ERROR: Chrome을 root로 실행하지 마세요." >&2
  echo "       보안 원칙: Chrome은 반드시 일반 사용자 권한으로 실행해야 합니다." >&2
  exit 1
fi

# Chrome 실행 파일 탐색
CHROME_BIN=""
for candidate in google-chrome google-chrome-stable chromium chromium-browser; do
  if command -v "${candidate}" >/dev/null 2>&1; then
    CHROME_BIN="$(command -v "${candidate}")"
    break
  fi
done

if [[ -z "${CHROME_BIN}" ]]; then
  echo "ERROR: Chrome 또는 Chromium이 설치되어 있지 않습니다." >&2
  echo ""
  echo "설치 방법:"
  echo "  bash ${SCRIPT_DIR}/chrome-secure-install.sh --apply"
  echo "  또는: bash ${SCRIPT_DIR}/chromium-fallback-install.sh --apply"
  exit 1
fi

echo "LPHA Chrome Secure Capsule"
echo "  실행 파일: ${CHROME_BIN}"
echo "  프로파일: ${PROFILE_DIR}"
echo ""

# 프로파일 디렉터리 생성
mkdir -p "${PROFILE_DIR}"
chmod 700 "${PROFILE_DIR}"

# 관리 정책 디렉터리 생성 (사용자 수준)
mkdir -p "${POLICY_DIR}"

# 사용자 수준 정책 파일 복사
POLICY_SRC="${REPO_ROOT}/security/policies/chrome-managed-policy.json"
if [[ -f "${POLICY_SRC}" ]]; then
  cp "${POLICY_SRC}" "${POLICY_DIR}/lpha-sos-policy.json"
fi

# 시작 URL 결정
START_URL="${1:-${LPHA_VAULT_URL}}"

# Chrome 보안 플래그
# 각 플래그의 목적:
CHROME_FLAGS=(
  # 전용 프로파일 사용
  "--user-data-dir=${PROFILE_DIR}"

  # 백그라운드 실행 완전 비활성화
  "--no-service-autorun"
  "--disable-background-networking"
  "--disable-background-mode"
  "--disable-renderer-backgrounding"
  "--disable-background-timer-throttling"

  # 비밀번호/자동완성 비활성화
  "--disable-save-password-bubble"
  "--password-store=basic"

  # 불필요한 기능 비활성화
  "--disable-sync"
  "--disable-translate"
  "--disable-default-apps"
  "--no-first-run"
  "--no-default-browser-check"

  # 보안 강화
  "--disable-extensions-except="
  "--disable-plugins-discovery"

  # 개인정보 보호
  "--disable-crash-reporter"
  "--metrics-recording-only"

  # LPHA Vault Web 접근 허용 (로컬)
  "--allow-insecure-localhost"

  # 시작 URL
  "${START_URL}"
)

echo "Chrome 보안 옵션으로 실행합니다..."
echo "  시작 URL: ${START_URL}"
echo ""
echo "보안 설정:"
echo "  - 전용 프로파일 사용 (기본 Chrome과 분리)"
echo "  - 백그라운드 실행 비활성화"
echo "  - Chrome Sync 비활성화"
echo "  - 비밀번호 저장 비활성화"
echo ""
echo "종료하려면 Chrome 창을 닫거나 Ctrl+C를 누르세요."
echo ""

exec "${CHROME_BIN}" "${CHROME_FLAGS[@]}"
