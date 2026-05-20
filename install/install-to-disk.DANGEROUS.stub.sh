#!/usr/bin/env bash
set -Eeuo pipefail

# install-to-disk.DANGEROUS.stub.sh
#
# !! 경고: 이 파일은 위험한 디스크 설치 스크립트의 STUB입니다 !!
# !! 현재 이 스크립트는 아무것도 하지 않으며, 실행하면 경고만 출력합니다 !!
#
# 원칙:
# - destructive disk install script는 dry-run 기본값과
#   명시적 위험 승인 플래그 없이는 절대 실행되지 않습니다.
# - 디스크 파티션/포맷 스크립트는 --i-understand-this-will-destroy-data 플래그가 없으면
#   실행되지 않습니다.
#
# v0.1에서는 실제 디스크 파티셔닝/포맷 코드를 포함하지 않습니다.
# 이 스크립트는 미래 구현을 위한 플레이스홀더입니다.
#
# 향후 구현 시 필요한 안전 조건 (체크리스트):
#   [ ] 대상 디스크를 명시적으로 지정해야 함 (/dev/sdX 형식)
#   [ ] 대상 디스크에 현재 마운트된 파티션이 없어야 함
#   [ ] 루트 파티션이 대상 디스크가 아니어야 함
#   [ ] --i-understand-this-will-destroy-data 플래그 필수
#   [ ] 디스크 이름/크기를 사용자에게 표시하고 10초 대기
#   [ ] Ctrl+C로 취소 가능한 대기 시간
#   [ ] 파티션 계획을 dry-run으로 먼저 표시
#   [ ] 포맷 전 최종 확인 (타이핑으로 승인)
#   [ ] 오류 발생 시 즉시 중단 (set -e)
#   [ ] 모든 작업 로그 기록
#   [ ] 롤백 불가능함을 명시
#   [ ] 전체 디스크 암호화 (LUKS) 설정 포함
#   [ ] A/B 파티션 구조 설계
#   [ ] /boot, /boot/efi, /, /home 파티션 계획
#
# 이 스크립트를 실제로 구현하기 전에:
# 1. 충분한 테스트를 가상 환경에서 수행하세요.
# 2. 독립적인 보안 검토를 받으세요.
# 3. 사용자 문서를 충분히 작성하세요.

echo ""
echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
echo "!!                                                 !!"
echo "!!   STUB 파일 — 아무것도 실행하지 않습니다       !!"
echo "!!                                                 !!"
echo "!!   이 스크립트는 위험한 디스크 설치 작업을      !!"
echo "!!   위한 플레이스홀더입니다.                      !!"
echo "!!                                                 !!"
echo "!!   v0.1에서는 실제 디스크 파티셔닝/포맷         !!"
echo "!!   코드가 구현되지 않았습니다.                   !!"
echo "!!                                                 !!"
echo "!!   LPHA-SOS v0.1은 기존 Linux 시스템 위에서     !!"
echo "!!   실행되는 MVP scaffold입니다.                  !!"
echo "!!                                                 !!"
echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
echo ""
echo "이 스크립트를 실제 구현하려면:"
echo "  1. 위의 체크리스트를 완료하세요."
echo "  2. 가상 환경에서 충분히 테스트하세요."
echo "  3. 독립적인 보안 검토를 받으세요."
echo ""
echo "현재는 아무것도 하지 않고 종료합니다."
echo ""

exit 0

# ── 미래 구현을 위한 참고 코드 (주석 처리됨) ──────────────
#
# 실제 구현 시 아래와 같은 구조를 따르세요:
#
# DANGER_FLAG=false
# TARGET_DISK=""
#
# for arg in "$@"; do
#   case "$arg" in
#     --i-understand-this-will-destroy-data) DANGER_FLAG=true ;;
#     --disk=*) TARGET_DISK="${arg#--disk=}" ;;
#   esac
# done
#
# if [[ "${DANGER_FLAG}" != true ]]; then
#   echo "오류: --i-understand-this-will-destroy-data 플래그가 필요합니다."
#   exit 1
# fi
#
# if [[ -z "${TARGET_DISK}" ]]; then
#   echo "오류: --disk=/dev/sdX 형식으로 대상 디스크를 지정하세요."
#   exit 1
# fi
#
# # 안전 검사
# if mount | grep -q "${TARGET_DISK}"; then
#   echo "오류: 대상 디스크가 현재 마운트되어 있습니다."
#   exit 1
# fi
#
# echo "대상 디스크: ${TARGET_DISK}"
# echo "10초 후 포맷이 시작됩니다. Ctrl+C로 취소하세요."
# sleep 10
# ...
