#!/usr/bin/env bash
set -Eeuo pipefail

# obsidian-official-wrapper.sh — 공식 Obsidian 앱 sandbox wrapper
#
# 한계 명시:
# - 완전한 격리를 보장하지 않습니다.
# - 공식 Obsidian 앱의 동작을 제어할 수 없습니다.
# - Obsidian의 커뮤니티 플러그인은 보안 위험 요소입니다.
# - 커뮤니티 플러그인 사용 시 추가적인 위험을 인지하세요.
#
# Obsidian 보안 주의사항:
# - 신뢰할 수 없는 커뮤니티 플러그인을 설치하지 마세요.
# - Obsidian은 인터넷에 연결될 수 있습니다.
# - Vault 전체를 Obsidian Sync 등 클라우드에 자동 동기화하지 않도록 설정하세요.

VAULT_PATH="${HOME}/Vaults/Novel"

# root 실행 거부
if [[ "$(id -u)" -eq 0 ]]; then
  echo "ERROR: Obsidian을 root로 실행하지 마세요." >&2
  exit 1
fi

# Obsidian 실행 파일 탐색
OBSIDIAN_BIN=""
for candidate in obsidian "${HOME}/.local/bin/obsidian.AppImage"; do
  if command -v "${candidate}" >/dev/null 2>&1 || [[ -x "${candidate}" ]]; then
    OBSIDIAN_BIN="${candidate}"
    break
  fi
done

if [[ -z "${OBSIDIAN_BIN}" ]]; then
  echo "ERROR: Obsidian이 설치되어 있지 않습니다." >&2
  echo ""
  echo "설치하려면:"
  echo "  bash apps/obsidian-official-pack/obsidian-official-install.sh"
  exit 1
fi

echo "공식 Obsidian 앱 실행"
echo "  실행 파일: ${OBSIDIAN_BIN}"
echo "  Vault: ${VAULT_PATH}"
echo ""
echo "주의:"
echo "  - 커뮤니티 플러그인은 보안 위험이 있습니다."
echo "  - Obsidian Sync 등 자동 클라우드 동기화를 비활성화하는 것을 권장합니다."
echo ""

exec "${OBSIDIAN_BIN}" "${VAULT_PATH}" "$@"
