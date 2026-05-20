# SHA-256 매니페스트

이 디렉터리에는 저장소 파일들의 SHA-256 해시 목록이 보관됩니다.

## 생성 방법

```bash
bash scripts/create-evidence-pack.sh --apply
```

또는 직접:

```bash
find . -type f ! -path "./.git/*" ! -path "./evidence/*" \
  | sort | xargs sha256sum \
  > evidence/manifest/sha256-$(date +%Y%m%d-%H%M%S).txt
```

## 파일 명명 규칙

`sha256-YYYYMMDD-HHMMSS.txt`

## 용도

- 특정 시점의 파일 상태를 검증하는 데 사용합니다.
- OpenTimestamps 등으로 timestamp를 찍는 대상 파일입니다.
- 저작권 등록 시 제출 자료의 무결성 확인에 활용합니다.
