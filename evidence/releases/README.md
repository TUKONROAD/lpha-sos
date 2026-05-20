# 릴리스 아카이브 보관

이 디렉터리에는 각 릴리스의 소스 아카이브와 SHA-256 해시가 보관됩니다.

> **주의**: `.tar.gz` 파일은 `.gitignore`에 포함되어 Git으로 추적되지 않습니다.
> GitHub Release에 첨부하거나 오프라인으로 별도 보관하세요.

## 파일 명명 규칙

```
# 소스 아카이브 (제품명 기반)
scriptor-os-lite-v0.1.tar.gz          ← Scriptor OS Lite v0.1
scriptor-os-lite-v0.1.tar.gz.sha256   ← SHA-256 해시

# git tag 이름 (기술명 기반)
lpha-sos-v0.1.0                        ← git tag

# GitHub Release 제목
Scriptor OS Lite v0.1
```

## GitHub Release 구성 예시

```
Release 제목: Scriptor OS Lite v0.1
Tag:          v0.1.0
Assets:
  scriptor-os-lite-v0.1.tar.gz         ← 소스 아카이브
  scriptor-os-lite-v0.1.tar.gz.sha256  ← SHA-256 해시
  sha256-YYYYMMDD.txt                   ← 전체 파일 매니페스트
```

## 생성 방법

```bash
bash scripts/create-source-archive.sh --apply
```

## 용도

- 저작권 등록 시 제출 자료
- OpenTimestamps stamp 대상
- GitHub Release 첨부 파일
- 오프라인 백업

## 주의

이 디렉터리의 아카이브 파일은 `.gitignore`에 추가하는 것을 고려하세요.
아카이브 파일은 크기가 크며, GitHub 저장소에 포함하면 용량 문제가 발생할 수 있습니다.
대신 GitHub Release에 첨부하는 방식을 권장합니다.

```bash
# .gitignore에 추가 예시
echo "evidence/releases/*.tar.gz" >> .gitignore
echo "evidence/releases/*.zip" >> .gitignore
# SHA-256 해시 파일은 포함 가능 (텍스트 파일, 작은 크기)
```
