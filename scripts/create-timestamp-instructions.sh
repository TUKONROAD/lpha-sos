#!/usr/bin/env bash
set -Eeuo pipefail

# create-timestamp-instructions.sh — Timestamp 지시사항 파일 생성
#
# 실제 OpenTimestamps 설치나 네트워크 호출은 하지 않습니다.
# 어떤 파일에 대해 timestamp를 생성해야 하는지 안내 파일을 만듭니다.
# 출력: evidence/exports/timestamp-instructions.txt

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

EXPORT_DIR="${REPO_ROOT}/evidence/exports"
OUTPUT="${EXPORT_DIR}/timestamp-instructions.txt"

echo ""
echo "LPHA-SOS Timestamp 지시사항 생성"
echo "=================================="
echo ""

mkdir -p "${EXPORT_DIR}"
cd "${REPO_ROOT}"

# 현재 버전 감지
if git rev-parse --git-dir > /dev/null 2>&1; then
  VERSION="$(git describe --tags --always 2>/dev/null || echo "0.1.0-dev")"
else
  VERSION="0.1.0-dev"
fi

TIMESTAMP_NOW="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

cat > "${OUTPUT}" << EOF
LPHA-SOS — Timestamp 생성 지시사항
====================================
생성일: ${TIMESTAMP_NOW}
저장소 버전: ${VERSION}
저작자: HWAKSUNG OH

중요:
  Timestamp는 저작권 자체를 "부여"하는 것이 아닙니다.
  "특정 파일이 특정 시점에 존재했음"을 제3자가 검증 가능하게 증명하는 보조 수단입니다.
  저작권의 발생과 귀속은 각국의 저작권법에 따릅니다.

====================================
1. OpenTimestamps 설치
====================================

  pip install opentimestamps-client

  또는 GitHub에서: https://github.com/opentimestamps/opentimestamps-client

====================================
2. Timestamp 대상 파일
====================================

  우선 순위별 목록:

  [최우선] 소스 아카이브 — 릴리스의 핵심 증거
    evidence/releases/lpha-sos-${VERSION}.tar.gz
    evidence/releases/lpha-sos-${VERSION}.tar.gz.sha256

  [권장] SHA-256 매니페스트 — 모든 파일의 해시 목록
    evidence/manifest/sha256-YYYYMMDD-HHMMSS.txt
    (create-evidence-pack.sh --apply 로 생성)

  [선택] Git log export
    evidence/exports/git-log-fuller-YYYYMMDD.txt

====================================
3. Timestamp 생성 명령 (직접 실행하세요)
====================================

  # 소스 아카이브 timestamp
  ots stamp evidence/releases/lpha-sos-${VERSION}.tar.gz
  # → evidence/releases/lpha-sos-${VERSION}.tar.gz.ots 생성

  # SHA-256 매니페스트 timestamp
  ots stamp evidence/manifest/sha256-YYYYMMDD-HHMMSS.txt
  # → evidence/manifest/sha256-YYYYMMDD-HHMMSS.txt.ots 생성

  # .ots 파일을 evidence/timestamps/ 로 이동
  mv evidence/releases/lpha-sos-${VERSION}.tar.gz.ots evidence/timestamps/
  mv evidence/manifest/sha256-*.ots evidence/timestamps/ 2>/dev/null || true

====================================
4. Timestamp 검증 (나중에)
====================================

  # 검증 (Bitcoin 블록체인 확인 후)
  ots verify evidence/timestamps/lpha-sos-${VERSION}.tar.gz.ots \\
    -f evidence/releases/lpha-sos-${VERSION}.tar.gz

  # 검증 정보 저장
  ots info evidence/timestamps/lpha-sos-${VERSION}.tar.gz.ots \\
    > evidence/timestamps/ots-info-${VERSION}.txt

====================================
5. .ots 파일 보관 원칙
====================================

  - .ots 파일은 원본 파일과 반드시 함께 보관하세요.
  - evidence/timestamps/ 디렉터리에 보관합니다.
  - 오프라인 백업을 권장합니다 (외부 HDD, 암호화된 USB).
  - GitHub 저장소에도 포함할 수 있지만 (텍스트 파일은 아님).

====================================
6. 대안: RFC 3161 Timestamp
====================================

  기업/기관 환경에서는 RFC 3161 방식을 고려하세요.
  신뢰할 수 있는 TSA(Timestamp Authority)를 사용합니다.
  법적 효력은 관할권에 따라 다릅니다. 전문가와 상담하세요.

====================================
참고 문서
====================================

  - legal/timestamp-notarization.md
  - legal/release-evidence-checklist.md
  - OpenTimestamps: https://opentimestamps.org

EOF

echo "Timestamp 지시사항 생성: ${OUTPUT}"
echo ""
cat "${OUTPUT}"
