# Timestamp 파일 보관

이 디렉터리에는 OpenTimestamps(.ots) 등의 timestamp 파일이 보관됩니다.

## 중요

**.ots 파일은 원본 파일과 반드시 함께 보관해야 합니다.**
.ots 파일만으로는 검증이 불가능합니다. 대응하는 원본 파일이 필요합니다.

## 대응 관계

| .ots 파일 | 원본 파일 위치 |
|----------|-------------|
| `lpha-sos-vX.X.X.tar.gz.ots` | `evidence/releases/lpha-sos-vX.X.X.tar.gz` |
| `sha256-YYYYMMDD.txt.ots` | `evidence/manifest/sha256-YYYYMMDD.txt` |

## 생성 방법

```bash
# OpenTimestamps 설치
pip install opentimestamps-client

# Timestamp 지시사항 확인
bash scripts/create-timestamp-instructions.sh

# Stamp 생성 (직접 실행)
ots stamp evidence/releases/lpha-sos-vX.X.X.tar.gz
mv evidence/releases/lpha-sos-vX.X.X.tar.gz.ots evidence/timestamps/

# 검증
ots verify evidence/timestamps/lpha-sos-vX.X.X.tar.gz.ots \
  -f evidence/releases/lpha-sos-vX.X.X.tar.gz
```

자세한 내용: [legal/timestamp-notarization.md](../../legal/timestamp-notarization.md)
