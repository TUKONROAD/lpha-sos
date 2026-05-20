#!/usr/bin/env bash
set -Eeuo pipefail

# build-iso.sh — LPHA-SOS ISO 빌드 스크립트
#
# !! v0.1 scaffold — dry-run 중심 !!
# !! 실제 ISO 생성을 강행하지 않습니다 !!
# !! CI에서 강제 실행하지 않습니다 !!
#
# 기본: dry-run (출력만 표시)
# --apply: 실제 빌드 시도 (루트 권한 필요, 미구현)

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
  esac
done

echo ""
echo "LPHA-SOS ISO 빌드 [v0.1 scaffold]"
echo "========================================"
echo ""
echo "[DRY-RUN] ISO 빌드 계획 출력"
echo ""
echo "ISO 빌드 순서 (계획):"
echo "  1. rootfs 빌드 완료 확인 (build-rootfs.sh)"
echo "  2. /boot/efi, /boot, / 파티션 구조 설정"
echo "  3. GRUB2/systemd-boot 부트로더 설정"
echo "  4. squashfs 압축 (루트 파일시스템)"
echo "  5. ISO 이미지 생성 (xorriso/genisoimage)"
echo "  6. SHA-256 해시 생성 및 서명"
echo "  7. verify-build.sh로 검증"
echo ""
echo "필요한 도구: xorriso, squashfs-tools, grub-efi-amd64"
echo ""
echo "ISO 빌드는 v0.2 이후에 구현될 예정입니다."
echo "자세한 내용: docs/roadmap.md"
echo ""

if [[ "${APPLY}" == true ]]; then
  echo "[APPLY] 실제 빌드를 시도하겠습니다..."
  echo "       하지만 v0.1에서는 구현되지 않았습니다."
  echo "       이 메시지가 보이면 미구현 상태입니다."
fi
