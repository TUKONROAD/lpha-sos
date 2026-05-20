#!/usr/bin/env bash
set -Eeuo pipefail

# build-rootfs.sh — LPHA-SOS rootfs 빌드 스크립트
#
# !! v0.1 scaffold — 완성된 rootfs 빌드가 아닙니다 !!
# !! 이 스크립트는 구조와 계획을 문서화한 것입니다 !!
#
# v0.1에서는 실제 rootfs 빌드를 수행하지 않습니다.
# 향후 버전에서 구현될 예정입니다.
#
# 기본: dry-run
# --apply: 실제 빌드 (미구현 — 경고 출력)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
  esac
done

echo ""
echo "LPHA-SOS rootfs 빌드 [v0.1 scaffold]"
echo "========================================"
echo ""
echo "!! 주의: v0.1에서는 실제 rootfs 빌드가 구현되지 않았습니다 !!"
echo ""

if [[ "${APPLY}" == true ]]; then
  echo "[APPLY 모드] 경고: 실제 빌드 코드가 아직 없습니다."
  echo "             구현 전에 이 메시지가 표시됩니다."
  echo ""
fi

echo "계획된 rootfs 빌드 구조:"
echo ""
echo "  1. 기반 시스템 선택 (Ubuntu Minimal, Debian Minimal 등)"
echo "  2. 불필요한 패키지 제거"
echo "  3. 필수 패키지 설치 (packages/base.packages)"
echo "  4. LPHA-SOS 앱 복사 (lpha-vaultd, Vault Web 등)"
echo "  5. 보안 설정 적용 (AppArmor, nftables)"
echo "  6. 사용자/권한 설정"
echo "  7. initramfs 재생성"
echo ""
echo "필요한 도구 (미구현):"
echo "  - debootstrap (Debian 계열)"
echo "  - mmdebstrap (대안)"
echo "  - systemd-nspawn (컨테이너 빌드)"
echo ""
echo "장기 목표: immutable root + A/B 업데이트"
echo ""
echo "참고 문서: docs/roadmap.md"
