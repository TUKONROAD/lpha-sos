#!/usr/bin/env bash
set -Eeuo pipefail

# create-release-manifest.sh — 릴리스 매니페스트 생성
#
# 저장소의 파일 목록과 SHA-256 해시를 생성합니다.
# GitHub 릴리스에 첨부할 수 있습니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

OUTPUT="${REPO_ROOT}/MANIFEST.txt"

cd "${REPO_ROOT}"

echo "LPHA-SOS 릴리스 매니페스트 생성..."
echo ""

{
  echo "# LPHA-SOS Release Manifest"
  echo "# 생성일: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "# 저장소 루트 기준 상대 경로"
  echo ""

  find . -type f \
    ! -path "./.git/*" \
    ! -path "./__pycache__/*" \
    ! -path "./*.pyc" \
    ! -name "MANIFEST.txt" \
    | sort \
    | while read -r f; do
      if command -v sha256sum >/dev/null 2>&1; then
        hash=$(sha256sum "${f}" | awk '{print $1}')
      else
        hash="(sha256sum unavailable)"
      fi
      echo "${hash}  ${f}"
    done
} > "${OUTPUT}"

echo "매니페스트 생성: ${OUTPUT}"
wc -l "${OUTPUT}"
