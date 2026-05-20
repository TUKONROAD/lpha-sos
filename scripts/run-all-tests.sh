#!/usr/bin/env bash
set -Eeuo pipefail

# run-all-tests.sh — Scriptor OS / LPHA-SOS 전체 자동 테스트
#
# 안전한 검사만 실행합니다:
#   - 외부 다운로드 없음
#   - sudo 없음
#   - 설치 없음
#   - git push 없음
#   - 실제 archive --apply는 dry-run 전용
#
# 사용법: bash scripts/run-all-tests.sh
# GitHub push 전에 반드시 실행하고 PASS를 확인하세요.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${REPO_ROOT}"

PASS=0
FAIL=0
WARN=0

# ── 색상 ──────────────────────────────────────────────────
if [[ -t 1 ]]; then
  RED='\033[0;31m' GREEN='\033[0;32m' YELLOW='\033[1;33m'
  BLUE='\033[0;34m' BOLD='\033[1m' NC='\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' BOLD='' NC=''
fi

pass() { echo -e "${GREEN}[PASS]${NC}  $*"; PASS=$((PASS+1)); }
fail() { echo -e "${RED}[FAIL]${NC}  $*"; FAIL=$((FAIL+1)); }
warn() { echo -e "${YELLOW}[WARN]${NC}  $*"; WARN=$((WARN+1)); }
info() { echo -e "${BLUE}[INFO]${NC}  $*"; }
section() { echo ""; echo -e "${BOLD}── $* ──${NC}"; }

echo ""
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo -e "${BOLD}  Scriptor OS / LPHA-SOS — 전체 자동 테스트${NC}"
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo ""

# ──────────────────────────────────────────────────────────
section "1. Python 파일 문법 검사"
PYTHON_FILES=(
  "apps/lpha-vaultd/lpha-vaultd.py"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "tools/lpha"
  "ai/lpha-ai"
)
for f in "${PYTHON_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    if python3 -m py_compile "${f}" 2>/dev/null; then
      pass "Python 문법: ${f}"
    else
      fail "Python 문법 오류: ${f}"
    fi
  else
    fail "파일 없음: ${f}"
  fi
done

# ──────────────────────────────────────────────────────────
section "2. Bash 스크립트 문법 검사 (bash -n)"
BASH_SCRIPTS=(
  "install/first-boot-wizard.sh"
  "install/install-to-disk.DANGEROUS.stub.sh"
  "apps/chrome-secure-capsule/chrome-secure-install.sh"
  "apps/chrome-secure-capsule/chrome-secure-launch.sh"
  "apps/chrome-secure-capsule/chromium-fallback-install.sh"
  "apps/obsidian-official-pack/obsidian-official-install.sh"
  "apps/obsidian-official-pack/obsidian-official-launch.sh"
  "build/build-rootfs.sh"
  "build/build-iso.sh"
  "build/verify-build.sh"
  "security/sandbox/chrome-wrapper.sh"
  "security/sandbox/obsidian-official-wrapper.sh"
  "scripts/smoke-test.sh"
  "scripts/lint.sh"
  "scripts/run-all-tests.sh"
  "scripts/create-evidence-pack.sh"
  "scripts/create-source-archive.sh"
  "scripts/create-copyright-export.sh"
  "scripts/create-timestamp-instructions.sh"
  "tests/smoke.sh"
)
for f in "${BASH_SCRIPTS[@]}"; do
  if [[ -f "${f}" ]]; then
    if bash -n "${f}" 2>/dev/null; then
      pass "bash -n: ${f}"
    else
      fail "bash 문법 오류: ${f}"
    fi
  else
    warn "파일 없음 (건너뜀): ${f}"
  fi
done

# ──────────────────────────────────────────────────────────
section "3. shellcheck (설치된 경우)"
if command -v shellcheck >/dev/null 2>&1; then
  SC_FAIL=0
  for f in "${BASH_SCRIPTS[@]}"; do
    if [[ -f "${f}" ]]; then
      if shellcheck -x "${f}" 2>/dev/null; then
        pass "shellcheck: ${f}"
      else
        warn "shellcheck 경고: ${f}"
        SC_FAIL=$((SC_FAIL+1))
      fi
    fi
  done
  if [[ "${SC_FAIL}" -eq 0 ]]; then
    info "shellcheck: 모든 스크립트 통과"
  fi
else
  warn "shellcheck 미설치 — CI에서는 설치됨. 로컬에서 선택 사항."
fi

# ──────────────────────────────────────────────────────────
section "4. 핵심 파일 존재 확인"
REQUIRED_FILES=(
  "README.md" "LICENSE" "SECURITY.md" "CONTRIBUTING.md"
  "OWNERSHIP.md" "COPYRIGHT" "AUTHORS.md" "CLAUDE.md"
  ".gitignore" ".github/workflows/ci.yml"
  "apps/lpha-vaultd/lpha-vaultd.py"
  "apps/lpha-vault-web/index.html"
  "apps/lpha-vault-web/app.js"
  "apps/lpha-vault-web/style.css"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "tools/lpha"
  "install/first-boot-wizard.sh"
  "security/nftables/lpha-base.nft"
  "security/policies/chrome-managed-policy.json"
  "vault-templates/novel/Templates/Character.md"
  "vault-templates/novel/Templates/Scene.md"
  "legal/README.md"
  "legal/release-evidence-checklist.md"
  "legal/copyright-registration-kr.md"
  "evidence/README.md"
  "docs/architecture.md"
  "docs/roadmap.md"
  "docs/testing-and-release-gate.md"
  "tests/manual-test-plan.md"
  "scripts/run-all-tests.sh"
  "scripts/create-evidence-pack.sh"
  "scripts/create-source-archive.sh"
  "scripts/validate-i18n.py"
  "apps/lpha-vault-web/i18n/ko.json"
  "apps/lpha-vault-web/i18n/en.json"
  "apps/lpha-vault-web/i18n/ru.json"
  "apps/lpha-vault-web/i18n/tr.json"
  "apps/lpha-vault-web/i18n/fa.json"
  "apps/lpha-vault-web/i18n/ar.json"
  "apps/lpha-vault-web/i18n/es.json"
  "apps/lpha-vault-web/i18n/zh.json"
)
for f in "${REQUIRED_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    pass "파일 존재: ${f}"
  else
    fail "파일 없음: ${f}"
  fi
done

# ──────────────────────────────────────────────────────────
section "4-b. i18n 검증"
if [[ -f "scripts/validate-i18n.py" ]]; then
  if python3 scripts/validate-i18n.py > /dev/null 2>&1; then
    pass "i18n 검증 통과 (8개 언어, 108개 key, RTL 확인)"
  else
    fail "i18n 검증 실패"
    python3 scripts/validate-i18n.py 2>&1 | grep "\[FAIL\]" | head -10
  fi
else
  fail "validate-i18n.py 없음"
fi

# ──────────────────────────────────────────────────────────
section "5. smoke test"
if [[ -f "tests/smoke.sh" ]]; then
  if bash tests/smoke.sh 2>/dev/null; then
    pass "tests/smoke.sh 통과"
  else
    fail "tests/smoke.sh 실패"
  fi
else
  fail "tests/smoke.sh 없음"
fi

# ──────────────────────────────────────────────────────────
section "6. evidence 스크립트 dry-run"
for script in \
  "scripts/create-evidence-pack.sh" \
  "scripts/create-source-archive.sh" \
  "scripts/create-copyright-export.sh"
do
  if [[ -f "${script}" ]]; then
    if bash "${script}" > /dev/null 2>&1; then
      pass "dry-run: ${script}"
    else
      fail "dry-run 실패: ${script}"
    fi
  else
    fail "스크립트 없음: ${script}"
  fi
done

# ──────────────────────────────────────────────────────────
section "7. .gitignore 민감 패턴 검증"
IGNORE_PATTERNS=(".env" "secrets/" "test.key" "test.pem" "model.gguf" "model.safetensors" "evidence/releases/test.tar.gz")
for pat in "${IGNORE_PATTERNS[@]}"; do
  if git check-ignore "${pat}" > /dev/null 2>&1; then
    pass ".gitignore 제외됨: ${pat}"
  else
    fail ".gitignore 제외 안됨: ${pat}"
  fi
done

# ──────────────────────────────────────────────────────────
section "8. 실제 민감정보 grep 검사"

# API 키 패턴 (스캐너 파일 제외)
FOUND=$(grep -rn \
  -e 'sk-[A-Za-z0-9]\{20,\}' \
  -e 'AKIA[A-Z0-9]\{16\}' \
  -e 'ghp_[A-Za-z0-9]\{36\}' \
  --include="*.py" --include="*.toml" --include="*.sh" --include="*.json" \
  --exclude-dir=.git . 2>/dev/null \
  | grep -v "privacy-router" | grep -v "create-evidence-pack" || true)
if [[ -z "${FOUND}" ]]; then
  pass "실제 API 키 패턴 없음"
else
  fail "API 키 패턴 발견: ${FOUND}"
fi

# 평문 비밀값
FOUND=$(grep -rn \
  -e 'password\s*=\s*"[^"]\{4,\}"' \
  -e 'secret\s*=\s*"[^"]\{8,\}"' \
  --include="*.py" --include="*.toml" \
  --exclude-dir=.git . 2>/dev/null | grep -v "#" | grep -v "privacy-router" || true)
if [[ -z "${FOUND}" ]]; then
  pass "평문 비밀값 패턴 없음"
else
  fail "평문 비밀값 패턴 발견: ${FOUND}"
fi

# PEM 개인키 — 보안 스캐너 내부 패턴 문자열 제외 (정상 예외)
# run-all-tests.sh 자기 자신, privacy-router.py, create-evidence-pack.sh,
# manual-test-plan.md 는 탐지 패턴을 예시로 포함하므로 제외
FOUND=$(grep -rn 'BEGIN.*PRIVATE KEY' \
  --include="*.py" --include="*.toml" --include="*.sh" --include="*.txt" --include="*.md" \
  --exclude-dir=.git . 2>/dev/null \
  | grep -v "privacy-router.py" \
  | grep -v "create-evidence-pack.sh" \
  | grep -v "run-all-tests.sh" \
  | grep -v "manual-test-plan.md" \
  | grep -v "timestamp-notarization.md" \
  || true)
if [[ -z "${FOUND}" ]]; then
  pass "실제 PEM 개인키 헤더 없음 (스캐너 내부 패턴 제외)"
else
  fail "PEM 개인키 발견: ${FOUND}"
fi

# ──────────────────────────────────────────────────────────
section "9. 외부 바이너리 없음 확인"
FOUND=$(find . \( -name "*.deb" -o -name "*.rpm" -o -name "*.AppImage" \
  -o -name "*.exe" -o -name "*.dmg" \) ! -path "./.git/*" 2>/dev/null || true)
if [[ -z "${FOUND}" ]]; then
  pass "외부 바이너리 없음"
else
  fail "외부 바이너리 발견: ${FOUND}"
fi

# ──────────────────────────────────────────────────────────
section "10. AI 모델 파일 없음 확인"
FOUND=$(find . \( -name "*.gguf" -o -name "*.ggml" -o -name "*.safetensors" \
  -o -name "*.pt" -o -name "*.pth" \) ! -path "./.git/*" 2>/dev/null || true)
if [[ -z "${FOUND}" ]]; then
  pass "AI 모델 파일 없음"
else
  fail "AI 모델 파일 발견: ${FOUND}"
fi

# ──────────────────────────────────────────────────────────
section "11. 브랜드 명칭 확인"
if grep -q "Scriptor OS" README.md 2>/dev/null; then
  pass "README에 'Scriptor OS' 명칭 존재"
else
  warn "README에 'Scriptor OS' 명칭 없음"
fi
if grep -q "LPHA-SOS" README.md 2>/dev/null; then
  pass "README에 'LPHA-SOS' 명칭 존재"
else
  warn "README에 'LPHA-SOS' 명칭 없음"
fi

# ──────────────────────────────────────────────────────────
section "12. 저작권/법적 파일 확인"
for d in "legal" "evidence"; do
  if [[ -d "${d}" ]]; then
    pass "디렉터리 존재: ${d}/"
  else
    fail "디렉터리 없음: ${d}/"
  fi
done
for f in "OWNERSHIP.md" "COPYRIGHT" "AUTHORS.md"; do
  if [[ -f "${f}" ]]; then
    pass "법적 파일: ${f}"
  else
    fail "법적 파일 없음: ${f}"
  fi
done
if grep -q "HWAKSUNG OH" OWNERSHIP.md 2>/dev/null; then
  pass "OWNERSHIP.md에 저작자 정보 존재"
else
  warn "OWNERSHIP.md 저작자 정보 확인 필요"
fi

# ──────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo -e "${BOLD}  테스트 결과${NC}"
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}PASS${NC}: ${PASS}"
echo -e "  ${RED}FAIL${NC}: ${FAIL}"
echo -e "  ${YELLOW}WARN${NC}: ${WARN}"
echo ""

if [[ "${FAIL}" -gt 0 ]]; then
  echo -e "${RED}${BOLD}[FAIL] 테스트 실패 — GitHub push 전에 수정 필요${NC}"
  echo ""
  echo "수정 후 재실행: bash scripts/run-all-tests.sh"
  exit 1
else
  echo -e "${GREEN}${BOLD}[PASS] 자동 테스트 통과${NC}"
  echo ""
  echo "다음 단계:"
  echo "  1. 수동 테스트: tests/manual-test-plan.md 확인"
  echo "  2. 증거 생성:   bash scripts/create-evidence-pack.sh --apply"
  echo "  3. 소스 아카이브: bash scripts/create-source-archive.sh --apply --version=scriptor-os-lite-vX.X"
  echo "  4. GitHub push (사용자 직접 실행)"
  if [[ "${WARN}" -gt 0 ]]; then
    echo ""
    echo -e "  ${YELLOW}WARN${NC} ${WARN}개 항목을 검토하세요."
  fi
  exit 0
fi
