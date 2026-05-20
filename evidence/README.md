# LPHA-SOS 증거 패키지 디렉터리

> **이 디렉터리는 저작권·소유권 증거 자료를 보관합니다.**

## 구조

```
evidence/
├── manifest/           # SHA-256 해시 매니페스트
├── timestamps/         # Timestamp 파일 (.ots 등)
├── releases/           # 소스 아카이브 및 릴리스 파일
└── exports/            # git log, git bundle, 기타 export
    └── copyright-docs/ # 저작권 등록용 문서 사본
```

## 생성 방법

```bash
# 증거 패키지 전체 생성 (dry-run)
bash scripts/create-evidence-pack.sh

# 실제 생성
bash scripts/create-evidence-pack.sh --apply

# 소스 아카이브만 생성
bash scripts/create-source-archive.sh --apply

# 저작권 등록용 문서만 export
bash scripts/create-copyright-export.sh --apply

# Timestamp 지시사항 확인
bash scripts/create-timestamp-instructions.sh
```

## 보안 주의사항

**이 디렉터리에 절대 포함하지 마세요**:
- API 키, 비밀키, 토큰
- 개인정보 (이메일, 전화번호, 주소)
- 비공개 계약서
- 비밀번호, 인증 정보

이 디렉터리의 내용은 GitHub에 공개될 수 있습니다.
민감정보를 포함한 파일은 `.gitignore`에 추가하거나 이 디렉터리에 넣지 마세요.

## 오프라인 백업

증거 자료는 주기적으로 오프라인 저장소(외부 HDD, 암호화된 USB 등)에도 백업하세요.
GitHub 저장소 단독으로만 보관하면 계정 접근 불가 시 증거 접근이 어려울 수 있습니다.

## 자세한 내용

- [legal/release-evidence-checklist.md](../legal/release-evidence-checklist.md)
- [legal/github-proof.md](../legal/github-proof.md)
- [legal/timestamp-notarization.md](../legal/timestamp-notarization.md)
