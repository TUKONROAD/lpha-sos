#!/usr/bin/env bash
set -Eeuo pipefail

# chrome-secure-install.sh — Chrome Secure Capsule 설치 스크립트
#
# Chrome 바이너리는 저장소에 포함되지 않습니다.
# 사용자 동의 후 공식 경로(Google 공식 저장소)를 통해 설치합니다.
#
# 기본: dry-run (출력만 표시)
# --apply: 실제 설치 시도
#
# 설치 실패 또는 라이선스/네트워크 문제 발생 시
# Chromium Secure Browser fallback을 안내합니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

APPLY=false
SKIP_CONFIRM=false

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --yes) SKIP_CONFIRM=true ;;
    --help|-h)
      echo "사용법: $0 [--apply] [--yes]"
      echo "  --apply  실제 설치 수행 (기본: dry-run)"
      echo "  --yes    확인 프롬프트 생략"
      exit 0
      ;;
  esac
done

log_info()  { echo "[INFO]  $*"; }
log_ok()    { echo "[OK]    $*"; }
log_warn()  { echo "[WARN]  $*"; }
log_dry()   { echo "[DRY]   $*"; }
log_err()   { echo "[ERROR] $*" >&2; }

echo ""
echo "Chrome Secure Capsule 설치"
echo "=================================="
echo ""
echo "Chrome Secure Capsule은 LPHA-SOS의 기본 브라우저 환경입니다."
echo "Cloud AI, 웹앱, GitHub, LPHA Vault Web에 사용됩니다."
echo ""
echo "중요:"
echo "  - Chrome 바이너리는 저장소에 포함되지 않습니다."
echo "  - Google의 서비스 약관 및 Chrome EULA에 동의해야 합니다."
echo "  - 설치하면 Google의 패키지 저장소가 추가됩니다."
echo "  - Chrome은 Google의 독자적인 라이선스를 따릅니다."
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드] 실제 설치는 수행하지 않습니다."
  echo "실제 설치하려면: $0 --apply"
  echo ""
fi

# 이미 설치되어 있는지 확인
if command -v google-chrome >/dev/null 2>&1; then
  log_ok "Google Chrome이 이미 설치되어 있습니다: $(command -v google-chrome)"
  if [[ "${APPLY}" == true ]]; then
    echo "Chrome 보안 정책 파일을 설정합니다..."
    setup_chrome_policy
  fi
  exit 0
fi

if command -v google-chrome-stable >/dev/null 2>&1; then
  log_ok "Google Chrome Stable이 이미 설치되어 있습니다."
  exit 0
fi

# OS 확인
if [[ ! -f /etc/os-release ]]; then
  log_err "지원되지 않는 운영체제입니다."
  exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release
OS_ID="${ID:-unknown}"
OS_LIKE="${ID_LIKE:-}"

setup_chrome_policy() {
  local policy_src="${REPO_ROOT}/security/policies/chrome-managed-policy.json"
  local policy_dir="/etc/opt/chrome/policies/managed"

  if [[ -f "${policy_src}" ]]; then
    if [[ "${APPLY}" == true ]]; then
      if [[ "$(id -u)" -eq 0 ]]; then
        mkdir -p "${policy_dir}"
        cp "${policy_src}" "${policy_dir}/lpha-sos-policy.json"
        log_ok "Chrome 보안 정책 파일 설치: ${policy_dir}/lpha-sos-policy.json"
      else
        log_warn "Chrome 정책 파일 설치는 root 권한이 필요합니다."
        log_info "수동으로 설치: sudo cp ${policy_src} ${policy_dir}/lpha-sos-policy.json"
      fi
    else
      log_dry "Chrome 보안 정책 파일 설치: ${policy_src} -> ${policy_dir}"
    fi
  fi
}

install_chrome_debian() {
  log_info "Debian/Ubuntu 계열 감지"

  if ! command -v curl >/dev/null 2>&1; then
    log_err "curl이 필요합니다. 먼저 설치하세요: sudo apt-get install curl"
    exit 1
  fi

  local keyring_dir="/usr/share/keyrings"
  local keyring_file="${keyring_dir}/google-chrome.gpg"
  local sources_file="/etc/apt/sources.list.d/google-chrome.list"
  local key_url="https://dl.google.com/linux/linux_signing_key.pub"

  if [[ "${APPLY}" == true ]]; then
    if [[ "${SKIP_CONFIRM}" == false ]]; then
      echo ""
      echo "다음 작업이 수행됩니다:"
      echo "  1. Google 서명 키 다운로드 및 설치"
      echo "  2. Google Chrome 저장소 추가"
      echo "  3. google-chrome-stable 패키지 설치"
      echo ""
      echo "Google의 서비스 약관에 동의하십니까? [y/N]"
      read -r confirm
      if [[ "${confirm}" != "y" && "${confirm}" != "Y" ]]; then
        log_info "설치를 취소했습니다."
        echo ""
        echo "Chromium fallback을 사용하려면:"
        echo "  bash ${SCRIPT_DIR}/chromium-fallback-install.sh --apply"
        exit 0
      fi
    fi

    log_info "Google 서명 키 다운로드..."
    if ! curl -fsSL "${key_url}" | gpg --dearmor -o "${keyring_file}"; then
      log_err "서명 키 다운로드 실패."
      log_warn "Chromium fallback을 사용하세요: bash ${SCRIPT_DIR}/chromium-fallback-install.sh --apply"
      exit 1
    fi

    log_info "Chrome 저장소 추가..."
    echo "deb [arch=amd64 signed-by=${keyring_file}] https://dl.google.com/linux/chrome/deb/ stable main" \
      | tee "${sources_file}" > /dev/null

    log_info "패키지 목록 업데이트..."
    apt-get update -q

    log_info "google-chrome-stable 설치..."
    apt-get install -y google-chrome-stable

    log_ok "Chrome 설치 완료"
    setup_chrome_policy
  else
    log_dry "다음 명령이 수행될 예정입니다 (dry-run):"
    log_dry "  curl -fsSL ${key_url} | gpg --dearmor -o ${keyring_file}"
    log_dry "  echo 'deb [arch=amd64 signed-by=${keyring_file}] https://dl.google.com/linux/chrome/deb/ stable main' > ${sources_file}"
    log_dry "  apt-get update && apt-get install -y google-chrome-stable"
    log_dry "  Chrome 보안 정책 파일 설치"
  fi
}

# 배포판별 설치 분기
case "${OS_ID}" in
  ubuntu|debian|linuxmint|pop)
    install_chrome_debian
    ;;
  *)
    if echo "${OS_LIKE}" | grep -qE "(debian|ubuntu)"; then
      install_chrome_debian
    else
      log_warn "자동 설치를 지원하지 않는 배포판: ${OS_ID}"
      echo ""
      echo "수동 설치 안내:"
      echo "  https://www.google.com/chrome/ 에서 Chrome을 다운로드하세요."
      echo ""
      echo "또는 Chromium fallback:"
      echo "  bash ${SCRIPT_DIR}/chromium-fallback-install.sh --apply"
    fi
    ;;
esac

echo ""
echo "설치 후 Chrome을 보안 모드로 실행하려면:"
echo "  bash ${SCRIPT_DIR}/chrome-secure-launch.sh"
echo ""
echo "Chrome 설치 실패 시 Chromium fallback:"
echo "  bash ${SCRIPT_DIR}/chromium-fallback-install.sh --apply"
