#!/usr/bin/env bash
set -Eeuo pipefail

# chromium-fallback-install.sh — Chromium Secure Browser fallback 설치
#
# Chrome 설치 실패 또는 Chrome을 원하지 않을 경우 Chromium을 대신 설치합니다.
# Chromium은 오픈소스이며 별도 라이선스를 따릅니다.
#
# 기본: dry-run
# --apply: 실제 설치

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --help|-h)
      echo "사용법: $0 [--apply]"
      exit 0
      ;;
  esac
done

log_info() { echo "[INFO]  $*"; }
log_ok()   { echo "[OK]    $*"; }
log_warn() { echo "[WARN]  $*"; }
log_dry()  { echo "[DRY]   $*"; }
log_err()  { echo "[ERROR] $*" >&2; }

echo ""
echo "Chromium Fallback 설치"
echo "=================================="
echo ""
echo "Chromium은 Google Chrome의 오픈소스 기반 브라우저입니다."
echo "Chrome과 달리 Google의 독점 구성요소를 포함하지 않습니다."
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드] 실제 설치는 수행하지 않습니다."
  echo "실제 설치: $0 --apply"
  echo ""
fi

if command -v chromium >/dev/null 2>&1 || command -v chromium-browser >/dev/null 2>&1; then
  log_ok "Chromium이 이미 설치되어 있습니다."
  exit 0
fi

if [[ ! -f /etc/os-release ]]; then
  log_err "지원되지 않는 운영체제."
  exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-unknown}" in
  ubuntu|debian|linuxmint|pop)
    if [[ "${APPLY}" == true ]]; then
      log_info "chromium-browser 설치 중..."
      if apt-get install -y chromium-browser 2>/dev/null || apt-get install -y chromium 2>/dev/null; then
        log_ok "Chromium 설치 완료"
      else
        log_err "Chromium 설치 실패"
        echo "수동으로 설치하세요: sudo apt-get install chromium-browser"
        exit 1
      fi
    else
      log_dry "apt-get install -y chromium-browser"
    fi
    ;;
  *)
    log_warn "자동 설치를 지원하지 않는 배포판: ${ID:-unknown}"
    echo "배포판 패키지 관리자로 Chromium을 설치하세요."
    ;;
esac

echo ""
echo "Chromium 설치 후:"
echo "  chromium --user-data-dir=~/.config/lpha-sos/chromium-capsule http://127.0.0.1:47831"
