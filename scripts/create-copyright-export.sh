#!/usr/bin/env bash
set -Eeuo pipefail

# create-copyright-export.sh — 저작권 등록용 문서 export
#
# 저작권 등록 신청 시 제출할 문서들을 한 곳에 모읍니다.
# 기본: dry-run
# --apply: 실제 복사
#
# 포함 항목:
#   - README.md, OWNERSHIP.md, COPYRIGHT, AUTHORS.md, LICENSE
#   - docs/*.md
#   - legal/*.md
#   - SECURITY.md, CONTRIBUTING.md
#
# 출력: evidence/exports/copyright-docs/
#
# PDF 변환:
#   pandoc가 설치된 경우 Markdown → PDF 변환 가능
#   이 스크립트는 pandoc 설치를 가정하지 않으며 변환을 수행하지 않음

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --help|-h)
      echo "사용법: $0 [--apply]"
      exit 0
      ;;
  esac
done

log_info() { echo "[INFO]  $*"; }
log_ok()   { echo "[OK]    $*"; }
log_warn() { echo "[WARN]  $*"; }
log_dry()  { echo "[DRY]   $*"; }

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
EXPORT_BASE="${REPO_ROOT}/evidence/exports/copyright-docs"
EXPORT_DIR="${EXPORT_BASE}"

echo ""
echo "저작권 등록용 문서 export"
echo "=================================="
echo "출력: ${EXPORT_DIR}"
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드]"
  echo ""
fi

cd "${REPO_ROOT}"

# 복사할 루트 파일 목록
ROOT_FILES=(
  "README.md"
  "OWNERSHIP.md"
  "COPYRIGHT"
  "AUTHORS.md"
  "LICENSE"
  "SECURITY.md"
  "CONTRIBUTING.md"
)

# 복사할 디렉터리 목록
COPY_DIRS=(
  "docs"
  "legal"
)

copy_file() {
  local src="$1"
  local dst_dir="$2"
  if [[ -f "${src}" ]]; then
    if [[ "${APPLY}" == true ]]; then
      mkdir -p "${dst_dir}"
      cp "${src}" "${dst_dir}/"
      log_ok "복사: ${src} → ${dst_dir}/"
    else
      log_dry "복사: ${src} → ${dst_dir}/"
    fi
  else
    log_warn "없음: ${src}"
  fi
}

copy_dir() {
  local src="$1"
  local dst="$2"
  if [[ -d "${src}" ]]; then
    if [[ "${APPLY}" == true ]]; then
      mkdir -p "${dst}"
      cp -r "${src}/." "${dst}/"
      local count
      count="$(find "${dst}" -type f | wc -l)"
      log_ok "복사: ${src}/ → ${dst}/ (${count}개 파일)"
    else
      local count
      count="$(find "${src}" -type f 2>/dev/null | wc -l)"
      log_dry "복사: ${src}/ → ${dst}/ (${count}개 파일 예상)"
    fi
  else
    log_warn "없음: ${src}/"
  fi
}

# export 디렉터리 준비
if [[ "${APPLY}" == true ]]; then
  mkdir -p "${EXPORT_DIR}"
  log_ok "출력 디렉터리 준비: ${EXPORT_DIR}"
else
  log_dry "mkdir -p ${EXPORT_DIR}"
fi
echo ""

# 루트 파일 복사
echo "-- 루트 문서 파일 복사 --"
for f in "${ROOT_FILES[@]}"; do
  copy_file "${f}" "${EXPORT_DIR}"
done
echo ""

# 디렉터리 복사
echo "-- 문서 디렉터리 복사 --"
for d in "${COPY_DIRS[@]}"; do
  copy_dir "${d}" "${EXPORT_DIR}/${d}"
done
echo ""

# vault-templates README만 복사 (소스 코드는 제외)
echo "-- Vault 템플릿 README 복사 --"
copy_file "vault-templates/novel/README.md" "${EXPORT_DIR}/vault-templates/novel"
copy_file "vault-templates/pkm/README.md" "${EXPORT_DIR}/vault-templates/pkm"
echo ""

# export 목록 생성
EXPORT_LIST="${EXPORT_DIR}/export-manifest-${TIMESTAMP}.txt"
echo "-- Export 목록 생성 --"
if [[ "${APPLY}" == true ]]; then
  {
    echo "# LPHA-SOS 저작권 등록용 문서 Export 목록"
    echo "# 생성일: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo ""
    find "${EXPORT_DIR}" -type f | sort | while read -r f; do
      echo "${f#${REPO_ROOT}/}"
    done
  } > "${EXPORT_LIST}"
  log_ok "Export 목록: ${EXPORT_LIST}"
else
  log_dry "Export 목록 → ${EXPORT_LIST}"
fi
echo ""

# PDF 변환 안내
echo "-- PDF 변환 안내 --"
if command -v pandoc >/dev/null 2>&1; then
  log_info "pandoc이 설치되어 있습니다. Markdown → PDF 변환 가능:"
  echo ""
  echo "  # 예시 (직접 실행):"
  echo "  pandoc evidence/exports/copyright-docs/README.md \\"
  echo "    -o evidence/exports/copyright-docs/README.pdf"
  echo "  pandoc evidence/exports/copyright-docs/OWNERSHIP.md \\"
  echo "    -o evidence/exports/copyright-docs/OWNERSHIP.pdf"
  echo "  pandoc evidence/exports/copyright-docs/docs/architecture.md \\"
  echo "    -o evidence/exports/copyright-docs/architecture.pdf"
else
  log_warn "pandoc 미설치. Markdown 파일은 PDF로 자동 변환되지 않습니다."
  echo ""
  echo "  pandoc 설치 후 PDF 변환 가능:"
  echo "  Ubuntu/Debian: sudo apt-get install pandoc"
  echo "  macOS: brew install pandoc"
  echo ""
  echo "  변환 예시:"
  echo "  pandoc evidence/exports/copyright-docs/README.md \\"
  echo "    -o evidence/exports/copyright-docs/README.pdf"
fi
echo ""

# 완료
echo "=================================="
if [[ "${APPLY}" == true ]]; then
  log_ok "저작권 등록용 문서 export 완료"
  echo ""
  echo "출력 위치: ${EXPORT_DIR}"
  echo ""
  echo "다음 단계:"
  echo "  1. 파일 내용을 검토하세요."
  echo "  2. 민감정보가 포함되지 않았는지 확인하세요."
  echo "  3. pandoc으로 PDF 변환 (선택)."
  echo "  4. legal/copyright-registration-kr.md 체크리스트 확인."
else
  log_info "dry-run 완료. 실제 export: $0 --apply"
fi
echo ""
