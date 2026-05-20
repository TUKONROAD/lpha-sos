# Timestamp / Notarization 증거 구조

## 중요: Timestamp의 역할과 한계

**Timestamp는 저작권 자체를 "부여"하는 것이 아닙니다.**

Timestamp는 "특정 파일이 특정 시점에 존재했음을 제3자가 검증 가능한 방식으로 증명"하는 데 도움을 줍니다.
저작권의 발생과 귀속은 timestamp와 무관하며, 각국의 저작권법에 따릅니다.

---

## OpenTimestamps

OpenTimestamps는 Bitcoin 블록체인을 기반으로 파일의 존재 시점을 증명하는 오픈소스 도구입니다.

### 설치

```bash
# pip으로 설치
pip install opentimestamps-client

# 또는 저장소에서
# https://github.com/opentimestamps/opentimestamps-client
```

### 사용 방법 (실제 실행은 직접 수행하세요)

```bash
# 1. 타임스탬프할 파일 준비
# (소스 아카이브, SHA-256 매니페스트 등)

# 2. Timestamp 생성
ots stamp evidence/releases/lpha-sos-v0.1.0.tar.gz
# → lpha-sos-v0.1.0.tar.gz.ots 파일 생성

ots stamp evidence/manifest/sha256-YYYYMMDD.txt
# → sha256-YYYYMMDD.txt.ots 파일 생성

# 3. Timestamp 검증 (나중에)
ots verify lpha-sos-v0.1.0.tar.gz.ots

# 4. 검증 정보 내보내기
ots info lpha-sos-v0.1.0.tar.gz.ots > evidence/timestamps/ots-info-v0.1.0.txt
```

### 보관 원칙

- `.ots` 파일은 원본 파일과 **반드시 함께** 보관해야 합니다.
- `.ots` 파일만으로는 검증할 수 없습니다. 원본 파일이 필요합니다.
- `evidence/timestamps/` 디렉터리에 보관합니다.

---

## 타임스탬프 대상 파일 목록

다음 파일들에 대해 timestamp를 생성하는 것을 권장합니다:

| 파일 | 우선순위 |
|------|--------|
| `evidence/releases/lpha-sos-vX.X.X.tar.gz` | 최우선 |
| `evidence/releases/lpha-sos-vX.X.X.tar.gz.sha256` | 최우선 |
| `evidence/manifest/sha256-YYYYMMDD.txt` | 권장 |
| `evidence/exports/git-log-fuller.txt` | 선택 |
| `evidence/exports/git-bundle-YYYYMMDD.bundle` | 선택 |

---

## 다른 Timestamp 방법

### RFC 3161 Timestamp Authority (TSA)

- 기업/기관 환경에서 사용하는 표준 timestamp 방식
- 신뢰할 수 있는 TSA 서버 필요 (예: DigiCert, GlobalSign 등)
- openssl로 timestamp 요청 가능

```bash
# RFC 3161 timestamp 예시 (TSA URL은 제공자에 따라 다름)
openssl ts -query -data evidence/releases/lpha-sos-v0.1.0.tar.gz \
  -sha256 -out ts-request.tsq

# TSA 서버에 요청 (실제 TSA URL 필요)
# curl -H "Content-Type: application/timestamp-query" \
#   --data-binary @ts-request.tsq TSA_URL > ts-response.tsr

# 검증
# openssl ts -verify -in ts-response.tsr -data evidence/releases/lpha-sos-v0.1.0.tar.gz
```

### GitHub 자체 timestamp

GitHub commit 기록의 시간은 GitHub 서버가 기록합니다.
`git log`에 표시되는 날짜는 커밋 작성자 로컬 시간이며, GitHub push 시간과 다를 수 있습니다.
GitHub API를 통해 실제 push 시간을 확인할 수 있습니다.

---

## Notarization

**Notarization(공증)은 선택 사항입니다.**

- 공증 방식과 효력은 국가별 법률에 따라 다릅니다.
- 한국에서는 법무사 또는 공증인을 통한 공증이 가능합니다.
- 소프트웨어 저작물 분쟁에서 공증의 실효성은 사안에 따라 다릅니다.
- 공증이 필요한 경우 법률 전문가와 상담하세요.

---

## 권장 Timestamp 워크플로우

```bash
# 릴리스 준비 완료 후:

# 1. 소스 아카이브 생성
bash scripts/create-source-archive.sh --apply

# 2. 증거 패키지 생성
bash scripts/create-evidence-pack.sh --apply

# 3. Timestamp 지시사항 확인
bash scripts/create-timestamp-instructions.sh

# 4. OpenTimestamps 설치 후 stamp 실행 (직접)
# ots stamp evidence/releases/lpha-sos-v0.1.0.tar.gz

# 5. .ots 파일을 evidence/timestamps/ 에 보관
```

---

## 보관 위치

```
evidence/timestamps/
├── README.md                           # 이 디렉터리 설명
├── lpha-sos-v0.1.0.tar.gz.ots         # OpenTimestamps 파일
├── sha256-YYYYMMDD.txt.ots             # 매니페스트 timestamp
└── ots-info-v0.1.0.txt                 # timestamp 검증 정보
```

---

*이 문서는 참고용입니다. Timestamp의 법적 효력은 사안과 관할권에 따라 다를 수 있습니다.*
