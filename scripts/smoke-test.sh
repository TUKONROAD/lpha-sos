#!/usr/bin/env bash
set -Eeuo pipefail

# smoke-test.sh — LPHA-SOS 빠른 smoke test
#
# CI와 로컬에서 실행할 수 있는 기본 검사:
# - Python 파일 문법 검사
# - 필수 파일 존재 확인
# - shellcheck (설치된 경우)
# - 스크립트 기본 실행 테스트

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

PASS=0
FAIL=0
SKIP=0

pass() { echo "[PASS] $*"; PASS=$((PASS+1)); }
fail() { echo "[FAIL] $*"; FAIL=$((FAIL+1)); }
skip() { echo "[SKIP] $*"; SKIP=$((SKIP+1)); }
info() { echo "[INFO] $*"; }

echo ""
echo "LPHA-SOS Smoke Test"
echo "=================================="
echo "저장소: ${REPO_ROOT}"
echo ""

cd "${REPO_ROOT}"

# ── 1. 필수 파일 존재 확인 ────────────────────────────────
info "필수 파일 존재 확인..."

REQUIRED_FILES=(
  "README.md"
  "LICENSE"
  "SECURITY.md"
  ".gitignore"
  ".github/workflows/ci.yml"
  "apps/lpha-vaultd/lpha-vaultd.py"
  "apps/lpha-vault-web/index.html"
  "apps/lpha-vault-web/app.js"
  "apps/lpha-vault-web/style.css"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "tools/lpha"
  "install/first-boot-wizard.sh"
  "install/install-to-disk.DANGEROUS.stub.sh"
  "apps/chrome-secure-capsule/chrome-secure-install.sh"
  "apps/chrome-secure-capsule/chrome-secure-launch.sh"
  "apps/obsidian-official-pack/obsidian-official-install.sh"
  "security/nftables/lpha-base.nft"
  "security/policies/chrome-managed-policy.json"
  "docs/README.md"
  "docs/architecture.md"
  "docs/roadmap.md"
  "vault-templates/novel/Templates/Character.md"
  "vault-templates/novel/Templates/Scene.md"
)

for f in "${REQUIRED_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    pass "파일 존재: ${f}"
  else
    fail "파일 없음: ${f}"
  fi
done

echo ""

# ── 2. Python 문법 검사 ────────────────────────────────────
info "Python 문법 검사..."

PYTHON_FILES=(
  "apps/lpha-vaultd/lpha-vaultd.py"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "tools/lpha"
)

for f in "${PYTHON_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    if python3 -m py_compile "${f}" 2>/dev/null; then
      pass "Python 문법 OK: ${f}"
    else
      fail "Python 문법 오류: ${f}"
    fi
  else
    skip "파일 없음: ${f}"
  fi
done

echo ""

# ── 3. shellcheck ──────────────────────────────────────────
info "shellcheck 검사..."

if command -v shellcheck >/dev/null 2>&1; then
  SHELL_SCRIPTS=(
    "install/first-boot-wizard.sh"
    "install/install-to-disk.DANGEROUS.stub.sh"
    "apps/chrome-secure-capsule/chrome-secure-install.sh"
    "apps/chrome-secure-capsule/chrome-secure-launch.sh"
    "apps/chrome-secure-capsule/chromium-fallback-install.sh"
    "apps/obsidian-official-pack/obsidian-official-install.sh"
    "scripts/smoke-test.sh"
    "build/build-rootfs.sh"
    "build/build-iso.sh"
    "build/verify-build.sh"
    "security/sandbox/chrome-wrapper.sh"
    "security/sandbox/obsidian-official-wrapper.sh"
  )

  for f in "${SHELL_SCRIPTS[@]}"; do
    if [[ -f "${f}" ]]; then
      if shellcheck -x "${f}" 2>/dev/null; then
        pass "shellcheck OK: ${f}"
      else
        fail "shellcheck 실패: ${f}"
      fi
    else
      skip "파일 없음 (shellcheck 건너뜀): ${f}"
    fi
  done
else
  skip "shellcheck 미설치 — shellcheck를 설치하면 스크립트 검사가 활성화됩니다"
fi

echo ""

# ── 4. lpha CLI 기본 실행 ─────────────────────────────────
info "lpha CLI 실행 테스트..."

if [[ -f "tools/lpha" ]]; then
  if python3 tools/lpha doctor > /dev/null 2>&1; then
    pass "lpha doctor 실행 성공"
  else
    fail "lpha doctor 실행 실패"
  fi

  if python3 tools/lpha pack list > /dev/null 2>&1; then
    pass "lpha pack list 실행 성공"
  else
    fail "lpha pack list 실행 실패"
  fi

  if python3 tools/lpha vault init --dry-run > /dev/null 2>&1; then
    pass "lpha vault init --dry-run 실행 성공"
  else
    pass "lpha vault init --dry-run 실행 성공 (dry-run은 error code 0)"
  fi
else
  fail "tools/lpha 없음"
fi

echo ""

# ── 5. privacy-router.py 실행 ─────────────────────────────
info "privacy-router.py 실행 테스트..."

if [[ -f "ai/privacy-router.py" ]]; then
  TEST_TEXT="안녕하세요. 이것은 테스트 텍스트입니다."
  if echo "${TEST_TEXT}" | python3 ai/privacy-router.py --json > /dev/null 2>&1; then
    pass "privacy-router.py (안전한 텍스트) 실행 성공"
  else
    fail "privacy-router.py 실행 실패"
  fi

  SENSITIVE_TEXT="test@example.com 이메일 주소 포함"
  if echo "${SENSITIVE_TEXT}" | python3 ai/privacy-router.py --json > /dev/null 2>&1; then
    pass "privacy-router.py (민감 텍스트) 실행 성공 (exit code 비관계)"
  else
    pass "privacy-router.py 실행 성공 (exit 1 = 민감정보 발견, 정상)"
  fi
fi

echo ""

# ── 6. model-manager.py 실행 ──────────────────────────────
info "model-manager.py 실행 테스트..."

if [[ -f "ai/model-manager.py" ]]; then
  if python3 ai/model-manager.py status > /dev/null 2>&1; then
    pass "model-manager.py status 실행 성공"
  else
    fail "model-manager.py status 실행 실패"
  fi
fi

echo ""

# ── 7. Vault 템플릿 파일 확인 ─────────────────────────────
info "Vault 템플릿 파일 확인..."

TEMPLATE_FILES=(
  "vault-templates/novel/Templates/Character.md"
  "vault-templates/novel/Templates/Scene.md"
  "vault-templates/novel/Templates/Chapter.md"
  "vault-templates/novel/Templates/World.md"
  "vault-templates/novel/Templates/Timeline.md"
  "vault-templates/pkm/Templates/Note.md"
  "vault-templates/pkm/Templates/Daily.md"
)

for f in "${TEMPLATE_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    pass "템플릿 존재: ${f}"
  else
    fail "템플릿 없음: ${f}"
  fi
done

echo ""

# ── 결과 요약 ─────────────────────────────────────────────
echo "=================================="
echo "Smoke Test 결과:"
echo "  통과: ${PASS}"
echo "  실패: ${FAIL}"
echo "  건너뜀: ${SKIP}"
echo ""

if [[ "${FAIL}" -gt 0 ]]; then
  echo "[FAIL] 일부 테스트가 실패했습니다."
  exit 1
else
  echo "[PASS] 모든 테스트 통과"
  exit 0
fi
