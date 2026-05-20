#!/usr/bin/env bash
set -Eeuo pipefail

# create-evidence-pack.sh — LPHA-SOS 증거 패키지 생성
#
# 저작권·소유권 증거를 위한 자료를 생성합니다.
# 기본: dry-run (출력만 표시)
# --apply: 실제 파일 생성
#
# 포함 내용:
#   - SHA-256 매니페스트 (모든 파일)
#   - git log export (커밋 이력)
#   - git status export
#   - 파일 목록
#   - 소스 아카이브 (create-source-archive.sh 연동)
#   - 증거 패키지 내부 README
#
# 주의:
#   - .git 디렉터리는 매니페스트에서 제외
#   - secrets로 의심되는 파일 패턴 경고
#   - evidence/exports/ 에 생성됨

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --help|-h)
      echo "사용법: $0 [--apply]"
      echo "  --apply  실제 파일 생성 (기본: dry-run)"
      exit 0
      ;;
  esac
done

TIMESTAMP="$(date -u +%Y%m%d-%H%M%S)"
EXPORT_DIR="${REPO_ROOT}/evidence/exports"
MANIFEST_DIR="${REPO_ROOT}/evidence/manifest"

log_info() { echo "[INFO]  $*"; }
log_ok()   { echo "[OK]    $*"; }
log_warn() { echo "[WARN]  $*"; }
log_dry()  { echo "[DRY]   $*"; }

echo ""
echo "LPHA-SOS 증거 패키지 생성"
echo "=================================="
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드] 실제 파일을 생성하지 않습니다."
  echo "실제 생성: $0 --apply"
  echo ""
fi

cd "${REPO_ROOT}"

# ── 민감정보 패턴 경고 ─────────────────────────────────────
echo "-- 민감정보 패턴 검사 (사전 확인) --"
SENSITIVE_PATTERNS=(
  "sk-[A-Za-z0-9]{20,}"
  "API_KEY\s*=\s*\S"
  "PASSWORD\s*=\s*\S"
  "SECRET\s*=\s*\S"
  "-----BEGIN.*PRIVATE KEY-----"
  "AKID[A-Z0-9]{16,}"
)

FOUND_SENSITIVE=false
for pat in "${SENSITIVE_PATTERNS[@]}"; do
  if grep -rE "${pat}" . \
    --include="*.py" --include="*.toml" --include="*.sh" \
    --include="*.json" --include="*.env" \
    --exclude-dir=.git --exclude-dir=evidence \
    -l 2>/dev/null | grep -q .; then
    log_warn "민감정보 패턴 발견 가능: ${pat}"
    FOUND_SENSITIVE=true
  fi
done

if [[ "${FOUND_SENSITIVE}" == false ]]; then
  log_ok "명백한 민감정보 패턴 없음 (완전한 검사가 아님 — 직접 확인 권장)"
fi
echo ""

# ── 디렉터리 생성 ─────────────────────────────────────────
if [[ "${APPLY}" == true ]]; then
  mkdir -p "${EXPORT_DIR}"
  mkdir -p "${MANIFEST_DIR}"
  log_ok "디렉터리 준비: ${EXPORT_DIR}"
else
  log_dry "mkdir -p ${EXPORT_DIR}"
  log_dry "mkdir -p ${MANIFEST_DIR}"
fi
echo ""

# ── SHA-256 매니페스트 생성 ───────────────────────────────
MANIFEST_FILE="${MANIFEST_DIR}/sha256-${TIMESTAMP}.txt"
echo "-- SHA-256 매니페스트 생성 --"
log_info "대상: 저장소의 모든 파일 (.git 제외)"
log_info "출력: ${MANIFEST_FILE}"

if [[ "${APPLY}" == true ]]; then
  {
    echo "# LPHA-SOS SHA-256 매니페스트"
    echo "# 생성일: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "# 저작자: HWAKSUNG OH"
    echo "# 저장소 루트 기준 상대 경로"
    echo ""
    find . -type f \
      ! -path "./.git/*" \
      ! -path "./evidence/releases/*.tar.gz" \
      ! -path "./evidence/releases/*.zip" \
      ! -path "./evidence/exports/*.bundle" \
      ! -name "*.ots" \
      | sort \
      | while read -r f; do
          sha256sum "${f}"
        done
  } > "${MANIFEST_FILE}"
  log_ok "매니페스트 생성: ${MANIFEST_FILE}"
  MANIFEST_LINE_COUNT="$(wc -l < "${MANIFEST_FILE}")"
  log_info "파일 수: $((MANIFEST_LINE_COUNT - 5))개"
else
  log_dry "SHA-256 매니페스트 생성 → ${MANIFEST_FILE}"
fi
echo ""

# ── Git 커밋 이력 내보내기 ────────────────────────────────
GIT_LOG_FULLER="${EXPORT_DIR}/git-log-fuller-${TIMESTAMP}.txt"
GIT_LOG_STAT="${EXPORT_DIR}/git-log-stat-${TIMESTAMP}.txt"
GIT_STATUS="${EXPORT_DIR}/git-status-${TIMESTAMP}.txt"

echo "-- Git 이력 내보내기 --"

if git rev-parse --git-dir > /dev/null 2>&1; then
  if [[ "${APPLY}" == true ]]; then
    git log --pretty=fuller --date=iso > "${GIT_LOG_FULLER}" 2>/dev/null || echo "(git log 없음)" > "${GIT_LOG_FULLER}"
    log_ok "Git log (상세): ${GIT_LOG_FULLER}"

    git log --stat --date=iso > "${GIT_LOG_STAT}" 2>/dev/null || echo "(git log 없음)" > "${GIT_LOG_STAT}"
    log_ok "Git log (통계): ${GIT_LOG_STAT}"

    git status > "${GIT_STATUS}" 2>/dev/null || echo "(git status 없음)" > "${GIT_STATUS}"
    log_ok "Git status: ${GIT_STATUS}"
  else
    log_dry "git log --pretty=fuller → ${GIT_LOG_FULLER}"
    log_dry "git log --stat → ${GIT_LOG_STAT}"
    log_dry "git status → ${GIT_STATUS}"
  fi
else
  log_warn "Git 저장소가 초기화되지 않았습니다. git init 후 실행하세요."
fi
echo ""

# ── 파일 목록 내보내기 ────────────────────────────────────
FILE_LIST="${EXPORT_DIR}/file-list-${TIMESTAMP}.txt"
echo "-- 파일 목록 생성 --"

if [[ "${APPLY}" == true ]]; then
  {
    echo "# LPHA-SOS 파일 목록"
    echo "# 생성일: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo ""
    find . -type f ! -path "./.git/*" | sort
  } > "${FILE_LIST}"
  log_ok "파일 목록: ${FILE_LIST}"
else
  log_dry "파일 목록 → ${FILE_LIST}"
fi
echo ""

# ── 소스 아카이브 연동 ────────────────────────────────────
echo "-- 소스 아카이브 생성 (별도 스크립트) --"
ARCHIVE_SCRIPT="${SCRIPT_DIR}/create-source-archive.sh"

if [[ -f "${ARCHIVE_SCRIPT}" ]]; then
  if [[ "${APPLY}" == true ]]; then
    log_info "소스 아카이브 생성 중..."
    bash "${ARCHIVE_SCRIPT}" --apply || log_warn "소스 아카이브 생성 실패 (계속)"
  else
    log_dry "bash ${ARCHIVE_SCRIPT} --apply"
  fi
else
  log_warn "create-source-archive.sh 없음: ${ARCHIVE_SCRIPT}"
fi
echo ""

# ── 증거 패키지 내부 README 생성 ──────────────────────────
PACK_README="${EXPORT_DIR}/EVIDENCE-PACK-README-${TIMESTAMP}.txt"
echo "-- 증거 패키지 README 생성 --"

if [[ "${APPLY}" == true ]]; then
  cat > "${PACK_README}" << INNEREOF
LPHA-SOS 증거 패키지 README
==============================

생성일: $(date -u +%Y-%m-%dT%H:%M:%SZ)
저작자: HWAKSUNG OH
프로젝트: LPHA-SOS — Local Personal Hybrid AI Secure OS
라이선스: Apache-2.0

포함 파일:
  - sha256-${TIMESTAMP}.txt   : 파일 SHA-256 해시 목록
  - git-log-fuller-${TIMESTAMP}.txt : Git 커밋 이력 (상세)
  - git-log-stat-${TIMESTAMP}.txt   : Git 커밋 이력 (통계)
  - git-status-${TIMESTAMP}.txt     : Git 상태
  - file-list-${TIMESTAMP}.txt      : 파일 목록

중요:
  이 증거 패키지는 특정 시점의 저장소 상태를 기록합니다.
  민감정보(API 키, 비밀번호, 개인정보)가 포함되지 않도록 확인하세요.
  이 패키지 자체는 법적 효력이 있는 문서가 아닙니다.
  저작권 등록이나 법적 절차에 사용하려면 전문가와 상담하세요.

다음 단계:
  1. evidence/releases/ 의 소스 아카이브 확인
  2. OpenTimestamps로 매니페스트 파일에 timestamp 생성 (선택)
  3. GitHub Release에 소스 아카이브와 SHA-256 파일 첨부
  4. Wayback Machine으로 GitHub 저장소 보관 요청
  5. 한국저작권위원회 등록 준비 (legal/copyright-registration-kr.md 참고)
INNEREOF
  log_ok "증거 패키지 README: ${PACK_README}"
else
  log_dry "증거 패키지 README → ${PACK_README}"
fi
echo ""

# ── 완료 ──────────────────────────────────────────────────
echo "=================================="
if [[ "${APPLY}" == true ]]; then
  log_ok "증거 패키지 생성 완료"
  echo ""
  echo "생성된 파일:"
  echo "  ${MANIFEST_FILE}"
  echo "  ${GIT_LOG_FULLER}"
  echo "  ${GIT_LOG_STAT}"
  echo "  ${FILE_LIST}"
  echo "  ${PACK_README}"
  echo ""
  echo "다음 단계:"
  echo "  1. evidence/releases/ 에서 소스 아카이브 확인"
  echo "  2. bash scripts/create-timestamp-instructions.sh  # Timestamp 안내"
  echo "  3. bash scripts/create-copyright-export.sh --apply  # 저작권 문서 export"
  echo "  4. legal/release-evidence-checklist.md 완료"
else
  log_info "dry-run 완료. 실제 생성: $0 --apply"
fi
echo ""
