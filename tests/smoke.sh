#!/usr/bin/env bash
set -Eeuo pipefail

# tests/smoke.sh — Scriptor OS / LPHA-SOS CI smoke test (강화 버전)
#
# CI와 로컬에서 실행되는 강화된 smoke test입니다.
# scripts/smoke-test.sh의 기본 검사를 포함하고,
# 브랜드 명칭, 법적 파일, evidence 구조, privacy-router 기능 검사를 추가합니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

PASS=0
FAIL=0

pass() { echo "[PASS]  $*"; PASS=$((PASS+1)); }
fail() { echo "[FAIL]  $*"; FAIL=$((FAIL+1)); }
info() { echo "[INFO]  $*"; }

echo ""
echo "Scriptor OS / LPHA-SOS — Smoke Test"
echo "======================================"
echo "저장소: ${REPO_ROOT}"
echo ""

# ── 1. 핵심 파일 존재 확인 ────────────────────────────────
info "핵심 파일 존재 확인..."
REQUIRED=(
  README.md LICENSE SECURITY.md CONTRIBUTING.md CLAUDE.md
  OWNERSHIP.md COPYRIGHT AUTHORS.md .gitignore
  .github/workflows/ci.yml
  apps/lpha-vaultd/lpha-vaultd.py
  apps/lpha-vault-web/index.html
  apps/lpha-vault-web/app.js
  apps/lpha-vault-web/style.css
  ai/privacy-router.py ai/model-manager.py ai/lpha-ai
  tools/lpha
  install/first-boot-wizard.sh
  security/nftables/lpha-base.nft
  security/policies/chrome-managed-policy.json
  vault-templates/novel/Templates/Character.md
  vault-templates/novel/Templates/Scene.md
  vault-templates/novel/Templates/AI-Prompt.md
  vault-templates/pkm/Templates/Note.md vault-templates/pkm/Templates/Daily.md
  legal/README.md legal/release-evidence-checklist.md legal/copyright-registration-kr.md
  evidence/README.md
  docs/architecture.md docs/roadmap.md docs/testing-and-release-gate.md
  tests/manual-test-plan.md
  scripts/run-all-tests.sh scripts/create-evidence-pack.sh scripts/create-source-archive.sh
)
for f in "${REQUIRED[@]}"; do
  if [[ -f "${f}" ]]; then pass "파일: ${f}"; else fail "없음: ${f}"; fi
done
echo ""

# ── 2. Python 문법 검사 ────────────────────────────────────
info "Python 문법 검사..."
for f in apps/lpha-vaultd/lpha-vaultd.py ai/privacy-router.py ai/model-manager.py tools/lpha ai/lpha-ai; do
  if [[ -f "${f}" ]]; then
    python3 -m py_compile "${f}" 2>/dev/null && pass "py_compile: ${f}" || fail "py_compile 오류: ${f}"
  fi
done
echo ""

# ── 3. bash -n 문법 검사 ─────────────────────────────────
info "bash -n 검사..."
for f in \
  install/first-boot-wizard.sh \
  apps/chrome-secure-capsule/chrome-secure-install.sh \
  apps/chrome-secure-capsule/chrome-secure-launch.sh \
  build/build-rootfs.sh build/build-iso.sh build/verify-build.sh \
  scripts/smoke-test.sh scripts/run-all-tests.sh \
  scripts/create-evidence-pack.sh scripts/create-source-archive.sh \
  scripts/create-copyright-export.sh; do
  if [[ -f "${f}" ]]; then
    bash -n "${f}" 2>/dev/null && pass "bash -n: ${f}" || fail "bash 오류: ${f}"
  fi
done
echo ""

# ── 4. shellcheck ─────────────────────────────────────────
if command -v shellcheck >/dev/null 2>&1; then
  info "shellcheck..."
  for f in scripts/create-evidence-pack.sh scripts/create-source-archive.sh \
            scripts/run-all-tests.sh install/first-boot-wizard.sh; do
    if [[ -f "${f}" ]]; then
      shellcheck -x "${f}" 2>/dev/null && pass "shellcheck: ${f}" || echo "[WARN]  shellcheck: ${f}"
    fi
  done
else
  echo "[SKIP]  shellcheck 미설치"
fi
echo ""

# ── 5. .gitignore 민감 패턴 확인 ─────────────────────────
info ".gitignore 확인..."
for pat in .env secrets/ test.key test.pem model.gguf evidence/releases/test.tar.gz; do
  git check-ignore "${pat}" >/dev/null 2>&1 \
    && pass ".gitignore 제외: ${pat}" \
    || fail ".gitignore 제외 실패: ${pat}"
done
echo ""

# ── 6. 브랜드 명칭 + 법적 파일 확인 ─────────────────────
info "브랜드 명칭 / 저작권 확인..."
grep -q "Scriptor OS" README.md && pass "README: Scriptor OS" || fail "README: Scriptor OS 없음"
grep -q "LPHA-SOS" README.md && pass "README: LPHA-SOS" || fail "README: LPHA-SOS 없음"
grep -q "HWAKSUNG OH" OWNERSHIP.md 2>/dev/null && pass "OWNERSHIP: 저작자 정보" || fail "OWNERSHIP: 저작자 없음"
for d in legal evidence; do
  [[ -d "${d}" ]] && pass "디렉터리: ${d}/" || fail "디렉터리 없음: ${d}/"
done
echo ""

# ── 7. evidence 스크립트 dry-run ──────────────────────────
info "evidence 스크립트 dry-run..."
bash scripts/create-evidence-pack.sh >/dev/null 2>&1 \
  && pass "create-evidence-pack.sh dry-run" || fail "create-evidence-pack.sh 실패"
bash scripts/create-source-archive.sh >/dev/null 2>&1 \
  && pass "create-source-archive.sh dry-run" || fail "create-source-archive.sh 실패"
bash scripts/create-copyright-export.sh >/dev/null 2>&1 \
  && pass "create-copyright-export.sh dry-run" || fail "create-copyright-export.sh 실패"
echo ""

# ── 8. lpha CLI 기본 실행 ─────────────────────────────────
info "lpha CLI..."
python3 tools/lpha doctor >/dev/null 2>&1 && pass "lpha doctor" || fail "lpha doctor 실패"
python3 tools/lpha pack list >/dev/null 2>&1 && pass "lpha pack list" || fail "lpha pack list 실패"
echo ""

# ── 9. privacy-router 기능 확인 ─────────────────────────
info "privacy-router 기능..."
SAFE="안녕하세요. 이것은 소설의 한 장면입니다."
SAFE_OUT=$(echo "${SAFE}" | python3 ai/privacy-router.py --json 2>/dev/null || true)
if echo "${SAFE_OUT}" | python3 -c \
  "import sys,json; d=json.load(sys.stdin); sys.exit(0 if d.get('safe') else 1)" 2>/dev/null; then
  pass "privacy-router: 안전한 텍스트 → safe:true"
else
  fail "privacy-router: 안전 텍스트 오탐"
fi

# privacy-router는 민감정보 탐지 시 exit 1 — 이는 정상 동작
# 출력 JSON을 캡처해 safe:false 여부로 판단
SENS="이메일: test@example.com"
SENS_OUT=$(echo "${SENS}" | python3 ai/privacy-router.py --json 2>/dev/null || true)
if echo "${SENS_OUT}" | python3 -c \
  "import sys,json; d=json.load(sys.stdin); sys.exit(0 if not d.get('safe') else 1)" 2>/dev/null; then
  pass "privacy-router: 민감 텍스트 → 탐지됨 (safe:false)"
else
  fail "privacy-router: 이메일 미탐"
fi
echo ""

# ── 결과 요약 ─────────────────────────────────────────────
echo "======================================"
echo "Smoke Test 결과:  통과 ${PASS}  실패 ${FAIL}"
echo ""
if [[ "${FAIL}" -gt 0 ]]; then
  echo "[FAIL] ${FAIL}개 항목 실패 — GitHub push 전 수정 필요"
  exit 1
else
  echo "[PASS] 모든 smoke test 통과"
  exit 0
fi
