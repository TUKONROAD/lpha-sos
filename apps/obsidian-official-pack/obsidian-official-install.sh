#!/usr/bin/env bash
set -Eeuo pipefail

# obsidian-official-install.sh — 공식 Obsidian 앱 선택 설치
#
# Obsidian 바이너리는 저장소에 포함되지 않습니다.
# LPHA Vault Web과는 별개의 앱입니다.
# 같은 ~/Vaults/Novel 경로를 공유할 수 있습니다.
#
# 법적 고지:
# - Obsidian은 독자적인 라이선스를 따릅니다.
# - 상업적 사용 시 Obsidian 공식 라이선스를 확인하세요.
# - LPHA-SOS는 Obsidian 코드, UI, 로고, 브랜드를 복제하지 않습니다.
# - 공식 Obsidian 앱 사용은 사용자의 책임입니다.
#
# 사용법:
#   bash obsidian-official-install.sh [OPTIONS]
#
# 옵션:
#   --local FILE        로컬 Obsidian AppImage/deb 파일 경로
#   --expected-hash HASH  예상 SHA-256 해시
#   --allow-unverified    해시 없이 설치 허용 (비권장)
#   --apply               실제 설치 수행 (기본: dry-run)

APPLY=false
LOCAL_FILE=""
EXPECTED_HASH=""
ALLOW_UNVERIFIED=false
VAULT_PATH="${HOME}/Vaults/Novel"

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --allow-unverified) ALLOW_UNVERIFIED=true ;;
    --local=*) LOCAL_FILE="${arg#--local=}" ;;
    --expected-hash=*) EXPECTED_HASH="${arg#--expected-hash=}" ;;
    --help|-h)
      grep "^#" "$0" | head -30 | sed 's/^# \?//'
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
echo "공식 Obsidian 앱 선택 설치"
echo "=================================="
echo ""
echo "법적 고지:"
echo "  - Obsidian은 독자적인 라이선스를 따릅니다."
echo "  - 개인 사용은 무료이지만, 상업적 사용은 유료 라이선스가 필요할 수 있습니다."
echo "  - 공식 라이선스: https://obsidian.md/license"
echo "  - LPHA-SOS는 Obsidian 코드, UI, 로고, 브랜드를 복제하지 않습니다."
echo ""
echo "Vault 공유 안내:"
echo "  공식 Obsidian 앱과 LPHA Vault Web은 같은 Vault를 공유할 수 있습니다."
echo "  Vault 경로: ${VAULT_PATH}"
echo "  두 앱이 같은 .md 파일에 접근할 수 있습니다."
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드] 실제 설치는 수행하지 않습니다."
  echo ""
fi

# 이미 설치되어 있는지 확인
if command -v obsidian >/dev/null 2>&1; then
  log_ok "Obsidian이 이미 설치되어 있습니다: $(command -v obsidian)"
  echo ""
  echo "Obsidian에서 이 Vault를 열려면:"
  echo "  Obsidian 실행 → Open folder as vault → ${VAULT_PATH}"
  exit 0
fi

# 로컬 파일이 제공된 경우
if [[ -n "${LOCAL_FILE}" ]]; then
  if [[ ! -f "${LOCAL_FILE}" ]]; then
    log_err "로컬 파일을 찾을 수 없습니다: ${LOCAL_FILE}"
    exit 1
  fi

  log_info "로컬 파일 사용: ${LOCAL_FILE}"

  # 해시 검증
  if [[ -n "${EXPECTED_HASH}" ]]; then
    log_info "SHA-256 해시 검증 중..."
    if command -v sha256sum >/dev/null 2>&1; then
      ACTUAL_HASH="$(sha256sum "${LOCAL_FILE}" | awk '{print $1}')"
      if [[ "${ACTUAL_HASH}" == "${EXPECTED_HASH}" ]]; then
        log_ok "해시 검증 성공"
      else
        log_err "해시 불일치!"
        log_err "  예상: ${EXPECTED_HASH}"
        log_err "  실제: ${ACTUAL_HASH}"
        log_err "파일이 손상되었거나 변조되었을 수 있습니다."
        exit 1
      fi
    else
      log_warn "sha256sum이 없습니다. 해시 검증을 건너뜁니다."
    fi
  elif [[ "${ALLOW_UNVERIFIED}" == false ]]; then
    log_err "해시 검증 없이 설치하려면 --allow-unverified 플래그가 필요합니다."
    log_err "  --expected-hash=HASH  을 사용하면 해시 검증 후 설치합니다."
    log_err "  Obsidian 공식 SHA-256 해시는 GitHub Releases 페이지에서 확인하세요."
    exit 1
  else
    log_warn "해시 검증 없이 설치합니다. --allow-unverified 플래그가 사용되었습니다."
  fi

  ext="${LOCAL_FILE##*.}"
  case "${ext}" in
    AppImage)
      if [[ "${APPLY}" == true ]]; then
        install_dir="${HOME}/.local/bin"
        mkdir -p "${install_dir}"
        cp "${LOCAL_FILE}" "${install_dir}/obsidian.AppImage"
        chmod +x "${install_dir}/obsidian.AppImage"
        log_ok "Obsidian AppImage 설치: ${install_dir}/obsidian.AppImage"
        echo ""
        echo "실행: ${install_dir}/obsidian.AppImage"
        echo "Vault: Obsidian → Open folder as vault → ${VAULT_PATH}"
      else
        log_dry "cp ${LOCAL_FILE} ~/.local/bin/obsidian.AppImage"
        log_dry "chmod +x ~/.local/bin/obsidian.AppImage"
      fi
      ;;
    deb)
      if [[ "${APPLY}" == true ]]; then
        log_info "deb 패키지 설치 중..."
        if command -v dpkg >/dev/null 2>&1; then
          dpkg -i "${LOCAL_FILE}" || apt-get install -f -y
          log_ok "Obsidian deb 설치 완료"
        else
          log_err "dpkg를 찾을 수 없습니다."
          exit 1
        fi
      else
        log_dry "dpkg -i ${LOCAL_FILE}"
      fi
      ;;
    *)
      log_warn "알 수 없는 파일 형식: ${ext}"
      echo "AppImage 또는 .deb 파일을 제공하세요."
      exit 1
      ;;
  esac
else
  echo "Obsidian 파일을 제공하는 방법:"
  echo ""
  echo "  1. 공식 다운로드: https://obsidian.md/download"
  echo "     AppImage 또는 .deb 파일을 다운로드하세요."
  echo ""
  echo "  2. 이 스크립트로 설치:"
  echo "     $0 --local=obsidian-X.X.X.AppImage --expected-hash=HASH --apply"
  echo ""
  echo "  3. SHA-256 해시는 Obsidian GitHub Releases 페이지에서 확인하세요:"
  echo "     https://github.com/obsidianmd/obsidian-releases/releases"
  echo ""
  echo "  4. 해시 검증 없이 설치 (비권장):"
  echo "     $0 --local=obsidian-X.X.X.AppImage --allow-unverified --apply"
  echo ""
  echo "또는 lpha 명령 사용:"
  echo "  lpha pack install obsidian-official-pack --apply"
fi

echo ""
echo "설치 후 Vault 공유:"
echo "  Obsidian 실행 → 'Open folder as vault' → ${VAULT_PATH}"
echo "  공식 Obsidian 앱과 LPHA Vault Web이 같은 파일에 접근할 수 있습니다."
