#!/usr/bin/env bash
set -Eeuo pipefail

# lint.sh — Python 문법 검사 + shellcheck

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

FAIL=0

echo "=== Python 문법 검사 ==="
for f in apps/lpha-vaultd/lpha-vaultd.py ai/privacy-router.py ai/model-manager.py tools/lpha ai/lpha-ai; do
  if [[ -f "${f}" ]]; then
    if python3 -m py_compile "${f}" 2>/dev/null; then
      echo "  [OK] ${f}"
    else
      echo "  [FAIL] ${f}"
      FAIL=$((FAIL+1))
    fi
  fi
done

echo ""
echo "=== shellcheck ==="
if command -v shellcheck >/dev/null 2>&1; then
  SCRIPTS=(
    install/first-boot-wizard.sh
    install/install-to-disk.DANGEROUS.stub.sh
    apps/chrome-secure-capsule/chrome-secure-install.sh
    apps/chrome-secure-capsule/chrome-secure-launch.sh
    apps/chrome-secure-capsule/chromium-fallback-install.sh
    apps/obsidian-official-pack/obsidian-official-install.sh
    apps/obsidian-official-pack/obsidian-official-launch.sh
    build/build-rootfs.sh
    build/build-iso.sh
    build/verify-build.sh
    security/sandbox/chrome-wrapper.sh
    security/sandbox/obsidian-official-wrapper.sh
    scripts/smoke-test.sh
    scripts/lint.sh
    tests/smoke.sh
  )
  for f in "${SCRIPTS[@]}"; do
    if [[ -f "${f}" ]]; then
      if shellcheck -x "${f}" 2>/dev/null; then
        echo "  [OK] ${f}"
      else
        echo "  [WARN] ${f} (shellcheck 경고)"
      fi
    fi
  done
else
  echo "  [SKIP] shellcheck 미설치"
fi

echo ""
if [[ "${FAIL}" -gt 0 ]]; then
  echo "[FAIL] ${FAIL}개 파일에서 오류 발견"
  exit 1
else
  echo "[OK] 모든 검사 통과"
fi
