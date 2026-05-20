#!/usr/bin/env bash
set -Eeuo pipefail

# verify-build.sh — 빌드 결과 검증 스크립트
#
# 생성된 파일 구조와 필수 파일 존재 여부를 검사합니다.
# CI에서 사용됩니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

PASS=0
FAIL=0

pass() { echo "[OK]   $*"; PASS=$((PASS+1)); }
fail() { echo "[FAIL] $*"; FAIL=$((FAIL+1)); }

echo ""
echo "LPHA-SOS 빌드 검증"
echo "=================================="
echo "저장소: ${REPO_ROOT}"
echo ""

cd "${REPO_ROOT}"

# 디렉터리 구조 확인
echo "-- 디렉터리 구조 확인 --"
REQUIRED_DIRS=(
  "apps/lpha-vault-web"
  "apps/lpha-vaultd"
  "apps/chrome-secure-capsule"
  "apps/obsidian-official-pack"
  "ai"
  "build"
  "docs"
  "install"
  "profiles"
  "security/nftables"
  "security/apparmor"
  "security/sandbox"
  "security/policies"
  "tools"
  "vault-templates/novel/Templates"
  "vault-templates/pkm/Templates"
  "tests"
  "scripts"
  ".github/workflows"
)

for d in "${REQUIRED_DIRS[@]}"; do
  if [[ -d "${d}" ]]; then
    pass "디렉터리: ${d}"
  else
    fail "디렉터리 없음: ${d}"
  fi
done

echo ""
echo "-- 핵심 파일 확인 --"
CORE_FILES=(
  "README.md"
  "LICENSE"
  "SECURITY.md"
  "CONTRIBUTING.md"
  ".gitignore"
  ".github/workflows/ci.yml"
  "apps/lpha-vaultd/lpha-vaultd.py"
  "apps/lpha-vault-web/index.html"
  "apps/lpha-vault-web/app.js"
  "apps/lpha-vault-web/style.css"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "ai/lpha-ai"
  "tools/lpha"
  "install/first-boot-wizard.sh"
  "install/install-to-disk.DANGEROUS.stub.sh"
  "security/nftables/lpha-base.nft"
  "security/policies/chrome-managed-policy.json"
)

for f in "${CORE_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    pass "파일: ${f}"
  else
    fail "파일 없음: ${f}"
  fi
done

echo ""
echo "-- Python 문법 확인 --"
PYTHON_FILES=(
  "apps/lpha-vaultd/lpha-vaultd.py"
  "ai/privacy-router.py"
  "ai/model-manager.py"
  "tools/lpha"
)

for f in "${PYTHON_FILES[@]}"; do
  if [[ -f "${f}" ]]; then
    if python3 -m py_compile "${f}" 2>/dev/null; then
      pass "Python 문법: ${f}"
    else
      fail "Python 문법 오류: ${f}"
    fi
  fi
done

echo ""
echo "=================================="
echo "검증 결과: 통과 ${PASS}, 실패 ${FAIL}"

if [[ "${FAIL}" -gt 0 ]]; then
  echo "[FAIL] 빌드 검증 실패"
  exit 1
else
  echo "[OK] 빌드 검증 통과"
fi
