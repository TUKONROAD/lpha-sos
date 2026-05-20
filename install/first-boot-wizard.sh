#!/usr/bin/env bash
set -Eeuo pipefail

# first-boot-wizard.sh — LPHA-SOS 첫 부팅 설정 마법사
#
# 기본: dry-run 모드 (실제 변경 없음)
# --apply 플래그가 있을 때만 실제 작업 수행
#
# 사용법:
#   bash install/first-boot-wizard.sh           # dry-run
#   bash install/first-boot-wizard.sh --apply   # 실제 실행

LPHA_VERSION="0.1.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --help|-h)
      echo "사용법: $0 [--apply]"
      echo "  --apply  실제 작업 수행 (기본: dry-run)"
      exit 0
      ;;
  esac
done

# ── 색상 ──────────────────────────────────────────────────
if [[ -t 1 ]]; then
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[1;33m'
  BLUE='\033[0;34m'
  CYAN='\033[0;36m'
  BOLD='\033[1m'
  NC='\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' NC=''
fi

log_info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_skip()  { echo -e "${CYAN}[SKIP]${NC}  $*"; }
log_dry()   { echo -e "${YELLOW}[DRY]${NC}   $*"; }

run_or_dry() {
  local desc="$1"; shift
  if [[ "${APPLY}" == true ]]; then
    log_info "수행: ${desc}"
    if "$@"; then
      log_ok "${desc} 완료"
    else
      log_warn "${desc} 실패 (계속 진행)"
    fi
  else
    log_dry "건너뜀 (dry-run): ${desc}"
  fi
}

# ── 헤더 ──────────────────────────────────────────────────
echo ""
echo -e "${BOLD}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║   LPHA-SOS First Boot Wizard v${LPHA_VERSION}              ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════════════╝${NC}"
echo ""

if [[ "${APPLY}" == false ]]; then
  echo -e "${YELLOW}*** DRY-RUN 모드 — 실제 변경 없음 ***${NC}"
  echo -e "${YELLOW}*** 실제 실행하려면: $0 --apply ***${NC}"
  echo ""
fi

# ── 단계 0: root 확인 ─────────────────────────────────────
echo -e "${BOLD}[0/7] 환경 확인${NC}"
if [[ "$(id -u)" -eq 0 ]]; then
  log_warn "root로 실행 중입니다. 일반 사용자로 실행하는 것을 권장합니다."
  echo "      root 실행은 보안 원칙에 반합니다."
  echo "      계속 진행하려면 Enter를 누르세요. (Ctrl+C로 취소)"
  if [[ "${APPLY}" == true ]]; then
    read -r
  fi
else
  log_ok "사용자: $(id -un) (비root)"
fi
echo ""

# ── 단계 1: Vault 경로 확인 및 생성 ──────────────────────
echo -e "${BOLD}[1/7] Vault 디렉터리 생성${NC}"

NOVEL_VAULT="${HOME}/Vaults/Novel"
PKM_VAULT="${HOME}/Vaults/PKM"

log_info "Novel Vault 경로: ${NOVEL_VAULT}"
log_info "PKM Vault 경로: ${PKM_VAULT}"

if [[ -d "${NOVEL_VAULT}" ]]; then
  log_skip "Novel Vault 이미 존재: ${NOVEL_VAULT}"
else
  run_or_dry "mkdir -p ${NOVEL_VAULT}" mkdir -p "${NOVEL_VAULT}"
fi

if [[ -d "${PKM_VAULT}" ]]; then
  log_skip "PKM Vault 이미 존재: ${PKM_VAULT}"
else
  run_or_dry "mkdir -p ${PKM_VAULT}" mkdir -p "${PKM_VAULT}"
fi

if [[ "${APPLY}" == true ]] && [[ -d "${NOVEL_VAULT}" ]]; then
  chmod 700 "${NOVEL_VAULT}" || log_warn "Vault 권한 설정 실패"
  log_ok "Vault 권한 설정 완료 (chmod 700)"
else
  log_dry "Vault 권한 설정 (chmod 700)"
fi
echo ""

# ── 단계 2: Vault 템플릿 복사 ────────────────────────────
echo -e "${BOLD}[2/7] Vault 템플릿 복사${NC}"

TEMPLATE_NOVEL="${REPO_ROOT}/vault-templates/novel"
TEMPLATE_PKM="${REPO_ROOT}/vault-templates/pkm"

if [[ -d "${TEMPLATE_NOVEL}" ]]; then
  if [[ "${APPLY}" == true ]]; then
    cp -rn "${TEMPLATE_NOVEL}/." "${NOVEL_VAULT}/" 2>/dev/null || true
    log_ok "Novel 템플릿 복사 완료 (기존 파일 덮어쓰지 않음)"
  else
    log_dry "Novel 템플릿 복사: ${TEMPLATE_NOVEL} -> ${NOVEL_VAULT}"
  fi
else
  log_warn "Novel 템플릿 디렉터리 없음: ${TEMPLATE_NOVEL}"
fi

if [[ -d "${TEMPLATE_PKM}" ]]; then
  if [[ "${APPLY}" == true ]]; then
    cp -rn "${TEMPLATE_PKM}/." "${PKM_VAULT}/" 2>/dev/null || true
    log_ok "PKM 템플릿 복사 완료 (기존 파일 덮어쓰지 않음)"
  else
    log_dry "PKM 템플릿 복사: ${TEMPLATE_PKM} -> ${PKM_VAULT}"
  fi
else
  log_warn "PKM 템플릿 디렉터리 없음: ${TEMPLATE_PKM}"
fi
echo ""

# ── 단계 3: Chrome Secure Capsule 설치 안내 ──────────────
echo -e "${BOLD}[3/7] Chrome Secure Capsule 설치 안내${NC}"

CHROME_INSTALL="${REPO_ROOT}/apps/chrome-secure-capsule/chrome-secure-install.sh"

echo "  Chrome Secure Capsule은 Cloud AI, 웹앱, LPHA Vault Web의 기본 브라우저입니다."
echo "  Chrome 바이너리는 저장소에 포함되지 않습니다."
echo "  사용자 동의 후 공식 경로를 통해 설치합니다."
echo ""

if command -v google-chrome >/dev/null 2>&1 || command -v chromium >/dev/null 2>&1; then
  log_ok "Chrome 또는 Chromium이 이미 설치되어 있습니다."
else
  log_info "Chrome이 설치되어 있지 않습니다."
  echo "  설치하려면:"
  echo "    bash ${CHROME_INSTALL} --apply"
  echo "  또는: lpha chrome install --apply"
fi
echo ""

# ── 단계 4: LPHA Vault Web 실행 안내 ─────────────────────
echo -e "${BOLD}[4/7] LPHA Vault Web 실행 안내${NC}"

VAULTD="${REPO_ROOT}/apps/lpha-vaultd/lpha-vaultd.py"

if [[ -f "${VAULTD}" ]]; then
  log_ok "lpha-vaultd.py 존재: ${VAULTD}"
  echo ""
  echo "  LPHA Vault Web을 시작하려면:"
  echo "    python3 ${VAULTD}"
  echo "  또는: lpha vault serve"
  echo ""
  echo "  그다음 브라우저에서 http://127.0.0.1:47831 을 여세요."
else
  log_warn "lpha-vaultd.py 없음: ${VAULTD}"
fi
echo ""

# ── 단계 5: 공식 Obsidian 선택 설치 안내 ─────────────────
echo -e "${BOLD}[5/7] 공식 Obsidian 앱 (선택)${NC}"
echo "  공식 Obsidian 앱은 선택적으로 설치할 수 있습니다."
echo "  LPHA Vault Web과 같은 Vault(${NOVEL_VAULT})를 공유할 수 있습니다."
echo ""
echo "  설치하려면:"
echo "    bash ${REPO_ROOT}/apps/obsidian-official-pack/obsidian-official-install.sh"
echo "  또는: lpha pack install obsidian-official-pack --apply"
echo ""
echo "  주의: Obsidian 앱은 독자적인 라이선스를 따릅니다."
echo "        상업적 사용 시 Obsidian 공식 라이선스를 확인하세요."
echo ""

# ── 단계 6: Syncthing/Tailscale 동기화 안내 ──────────────
echo -e "${BOLD}[6/7] 동기화 설정 안내${NC}"
echo "  기기 간 동기화는 Syncthing over Tailscale을 권장합니다."
echo "  공개 인터넷 노출은 기본 금지입니다."
echo ""
echo "  자세한 설정: docs/sync-over-tailscale.md"
echo ""

# ── 단계 7: AI Pack 안내 ──────────────────────────────────
echo -e "${BOLD}[7/7] AI Pack (선택 — 자동 설치 없음)${NC}"
echo "  로컬 AI는 자동으로 설치하거나 시작하지 않습니다."
echo "  수동으로 설치하려면:"
echo "    lpha pack install ai-pack --apply"
echo ""
echo "  AI 모델은 저장소에 포함되지 않습니다."
echo "  GGUF 형식 모델을 준비한 후:"
echo "    python3 ai/model-manager.py model add /path/to/model.gguf"
echo ""

# ── 완료 ──────────────────────────────────────────────────
echo -e "${BOLD}══════════════════════════════════════════════════${NC}"
if [[ "${APPLY}" == true ]]; then
  log_ok "First Boot Wizard 완료"
  echo ""
  echo "다음 명령으로 시작하세요:"
  echo "  1. lpha vault serve              # LPHA Vault Web 시작"
  echo "  2. 브라우저에서 http://127.0.0.1:47831 열기"
else
  log_info "Dry-run 완료. 실제 실행하려면:"
  echo "  bash $0 --apply"
fi
echo ""
