#!/usr/bin/env bash
set -Eeuo pipefail

# create-source-archive.sh — Scriptor OS / LPHA-SOS 소스 아카이브 생성
#
# 저작권 등록 및 릴리스용 소스 아카이브를 생성합니다.
# 기본: dry-run
# --apply: 실제 tar.gz 생성
#
# 출력 파일명 규칙:
#   --version=scriptor-os-lite-v0.1  →  scriptor-os-lite-v0.1.tar.gz
#   버전 미지정 시 git tag 기반 자동 결정
#
# 제외 항목:
#   - .git/
#   - evidence/releases/*.tar.gz, *.bundle
#   - node_modules/
#   - __pycache__/, *.pyc
#   - .venv/, venv/
#   - *.gguf, *.ggml, *.bin (AI 모델)
#   - *.deb, *.AppImage (외부 바이너리)
#   - secrets/
#
# 출력:
#   - evidence/releases/scriptor-os-lite-vX.X.tar.gz
#   - evidence/releases/scriptor-os-lite-vX.X.tar.gz.sha256

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

APPLY=false
VERSION=""
VERSION_EXPLICIT=false  # --version이 명시적으로 전달된 경우 true

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    --version=*)
      VERSION="${arg#--version=}"
      VERSION_EXPLICIT=true
      ;;
    --help|-h)
      echo "사용법: $0 [--apply] [--version=RELEASE_NAME]"
      echo ""
      echo "  --version=scriptor-os-lite-v0.1  →  scriptor-os-lite-v0.1.tar.gz"
      echo "  (버전 미지정)                     →  lpha-sos-<git-tag>.tar.gz"
      exit 0
      ;;
  esac
done

log_info() { echo "[INFO]  $*"; }
log_ok()   { echo "[OK]    $*"; }
log_warn() { echo "[WARN]  $*"; }
log_dry()  { echo "[DRY]   $*"; }

# 버전 자동 감지
if [[ -z "${VERSION}" ]]; then
  if git rev-parse --git-dir > /dev/null 2>&1; then
    VERSION="$(git describe --tags --always 2>/dev/null || echo "0.1.0-dev")"
  else
    VERSION="0.1.0-dev"
  fi
fi

TIMESTAMP="$(date +%Y%m%d)"
# --version이 명시적으로 주어진 경우 그대로 사용 (예: scriptor-os-lite-v0.1)
# 미지정 시 lpha-sos-<git-tag> 형태로 자동 생성
if [[ "${VERSION_EXPLICIT}" == true ]]; then
  ARCHIVE_NAME="${VERSION}"
else
  ARCHIVE_NAME="lpha-sos-${VERSION}"
fi
RELEASES_DIR="${REPO_ROOT}/evidence/releases"
ARCHIVE_PATH="${RELEASES_DIR}/${ARCHIVE_NAME}.tar.gz"
HASH_PATH="${RELEASES_DIR}/${ARCHIVE_NAME}.tar.gz.sha256"

echo ""
echo "Scriptor OS / LPHA-SOS 소스 아카이브 생성"
echo "=================================="
echo "버전: ${VERSION}"
echo "아카이브명: ${ARCHIVE_NAME}"
echo "출력: ${ARCHIVE_PATH}"
echo ""

if [[ "${APPLY}" == false ]]; then
  echo "[DRY-RUN 모드]"
  echo ""
fi

cd "${REPO_ROOT}"

# 보안 검사: 민감정보 후보 파일 경고
SUSPICIOUS_FILES=""
for pattern in "*.env" "secrets.toml" "secrets.json" "credentials.json" ".env.*"; do
  found="$(find . -name "${pattern}" ! -path "./.git/*" 2>/dev/null || true)"
  if [[ -n "${found}" ]]; then
    SUSPICIOUS_FILES="${SUSPICIOUS_FILES}${found}"$'\n'
  fi
done

if [[ -n "${SUSPICIOUS_FILES}" ]]; then
  echo "[WARN] 민감정보 파일 후보가 발견되었습니다:"
  echo "${SUSPICIOUS_FILES}"
  echo "이 파일들이 아카이브에 포함되지 않는지 확인하세요."
  echo ""
fi

# 제외 패턴
EXCLUDES=(
  ".git"
  ".gitignore"
  "evidence/releases/*.tar.gz"
  "evidence/releases/*.zip"
  "evidence/exports/*.bundle"
  "node_modules"
  "__pycache__"
  "*.pyc"
  "*.pyo"
  ".venv"
  "venv"
  ".env"
  "*.env"
  "secrets.toml"
  "secrets.json"
  "*.gguf"
  "*.ggml"
  "*.bin"
  "*.safetensors"
  "*.deb"
  "*.rpm"
  "*.AppImage"
  ".DS_Store"
  "*.swp"
  "*.tmp"
)

# tar 제외 옵션 생성
EXCLUDE_OPTS=()
for ex in "${EXCLUDES[@]}"; do
  EXCLUDE_OPTS+=("--exclude=${ex}")
done

echo "-- 아카이브 구성 --"
log_info "포함: 저장소의 소스 코드, 문서, 템플릿, 스크립트"
log_info "제외: .git, node_modules, __pycache__, .venv, 모델 파일, 바이너리"
echo ""

if [[ "${APPLY}" == true ]]; then
  mkdir -p "${RELEASES_DIR}"

  log_info "아카이브 생성 중..."
  tar -czf "${ARCHIVE_PATH}" \
    "${EXCLUDE_OPTS[@]}" \
    --transform "s|^\.|${ARCHIVE_NAME}|" \
    .

  log_ok "아카이브: ${ARCHIVE_PATH}"
  ARCHIVE_SIZE="$(du -sh "${ARCHIVE_PATH}" | cut -f1)"
  log_info "크기: ${ARCHIVE_SIZE}"

  # SHA-256 해시 생성
  sha256sum "${ARCHIVE_PATH}" > "${HASH_PATH}"
  ARCHIVE_HASH="$(cat "${HASH_PATH}" | awk '{print $1}')"
  log_ok "SHA-256: ${HASH_PATH}"
  log_info "  Hash: ${ARCHIVE_HASH}"

  echo ""
  echo "=================================="
  log_ok "소스 아카이브 생성 완료"
  echo ""
  echo "파일:"
  echo "  ${ARCHIVE_PATH}"
  echo "  ${HASH_PATH}"
  echo ""
  echo "다음 단계:"
  echo "  1. 아카이브 내용 확인: tar -tzf ${ARCHIVE_PATH} | head -20"
  echo "  2. OpenTimestamps로 timestamp 생성 (선택):"
  echo "     ots stamp ${ARCHIVE_PATH}"
  echo "  3. GitHub Release에 이 파일들을 첨부하세요."
else
  log_dry "tar -czf ${ARCHIVE_PATH} [--exclude=...] ."
  log_dry "sha256sum ${ARCHIVE_PATH} > ${HASH_PATH}"
  echo ""
  echo "[DRY-RUN] 실제 생성: $0 --apply"
fi
echo ""
