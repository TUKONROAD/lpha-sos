# Scriptor OS / LPHA-SOS 법적 증빙 준비 문서

> **이 디렉터리는 법적 조언을 제공하지 않습니다.**
> 모든 법적 결정은 전문가와 함께 진행하세요.

## 브랜드 구조 (법적 문서 작성 시 참고)

- **제품/브랜드명**: Scriptor OS
- **현재 릴리스**: Scriptor OS Lite v0.1
- **내부 기술명**: LPHA-SOS (Local Personal Hybrid AI Secure OS)
- **GitHub 저장소**: lpha-sos

저작권 등록 시 **두 이름 모두** 또는 **제품명 기준**으로 등록 가능한지 전문가와 확인하세요.

## 목적

이 디렉터리는 Scriptor OS / LPHA-SOS 프로젝트의 **저작권·소유권 증거 준비**를 위한 문서와 체크리스트를 포함합니다.

저작권은 창작 시점에 발생할 수 있으나, 분쟁 발생 시 입증 자료의 존재와 품질이 중요합니다.
아이디어 자체보다 실제 코드, 문서, UI, 커밋 기록, 릴리스 기록이 더 강한 증거가 됩니다.

## 문서 목록

| 파일 | 내용 |
|------|------|
| [copyright-registration-kr.md](copyright-registration-kr.md) | 한국저작권위원회 등록 준비 체크리스트 |
| [copyright-registration-form-draft.md](copyright-registration-form-draft.md) | 등록 신청 정보 초안 |
| [github-proof.md](github-proof.md) | GitHub 기반 증거 체계 |
| [timestamp-notarization.md](timestamp-notarization.md) | Timestamp/Notarization 구조 |
| [domain-website-proof.md](domain-website-proof.md) | 도메인·웹사이트 공개 증거 |
| [company-ownership.md](company-ownership.md) | 회사 명의 관리 구조 |
| [release-evidence-checklist.md](release-evidence-checklist.md) | 릴리스 전 증거 체크리스트 |

## 빠른 시작

```bash
# 증거 패키지 생성 (dry-run)
bash scripts/create-evidence-pack.sh

# 실제 생성
bash scripts/create-evidence-pack.sh --apply

# 소스 아카이브 생성
bash scripts/create-source-archive.sh --apply

# 저작권 등록용 문서 export
bash scripts/create-copyright-export.sh --apply
```

## 주요 원칙

1. **민감정보 금지**: API 키, 비밀키, 개인정보, 미공개 계약서는 evidence pack에 포함하지 마세요.
2. **공개 저장소 주의**: GitHub에 올라간 내용은 공개됩니다. 등록 신청 전 공개 범위를 확인하세요.
3. **전문가 검토**: 법적 효력이 필요한 문서는 반드시 법률 전문가와 함께 작성하세요.
4. **지속적 증거 축적**: 단 한 번의 등록보다 지속적인 커밋·릴리스·타임스탬프 기록이 더 강한 증거가 됩니다.
