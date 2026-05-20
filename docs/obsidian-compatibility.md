# Obsidian 호환성 원칙

## 핵심 원칙

**LPHA-SOS Lite는 공식 Obsidian 앱을 브라우저로 복제한 것이 아닙니다.**

**LPHA-SOS Lite는 Obsidian Vault와 호환되는 브라우저 기반 로컬 Markdown 작업 환경을 제공합니다.**

**사용자의 파일은 로컬 Vault에 남으며, 공식 Obsidian 앱과 LPHA Vault Web이 같은 Vault를 공유할 수 있습니다.**

---

## 법적/브랜드 안전 원칙

LPHA-SOS는 다음 사항을 명확히 준수합니다:

1. **코드 복제 금지**: 공식 Obsidian 앱의 코드를 복제하거나 역공학하지 않습니다.
2. **UI 복제 금지**: Obsidian의 UI 디자인, 레이아웃, 아이콘을 복제하지 않습니다.
3. **로고/브랜드 금지**: Obsidian 로고와 브랜드를 사용하지 않습니다.
4. **바이너리 미포함**: GitHub 저장소나 ISO에 Obsidian 바이너리를 포함하지 않습니다.
5. **앱 이름**: 앱 이름은 "LPHA Vault Web"입니다. "Obsidian"이 아닙니다.
6. **설명 표현**: 설명에서만 "Obsidian-compatible Markdown Vault"라고 표현합니다.
7. **선택 설치**: 공식 Obsidian 앱은 선택 설치 대상(obsidian-official-pack)으로만 다룹니다.

---

## LPHA Vault Web이 하는 것

LPHA Vault Web은 **독립적으로 설계된** 브라우저 기반 Markdown 편집 환경입니다:

- `~/Vaults/Novel` 아래의 `.md` 파일을 읽고 씁니다.
- `[[위키링크]]` 문법을 인식합니다.
- `#태그` 문법을 인식합니다.
- 백링크를 계산합니다.
- Markdown 미리보기를 제공합니다.

이 기능들은 Obsidian 고유의 것이 아닙니다. Markdown과 위키링크 문법은 공개 표준이며 다양한 앱에서 지원합니다.

---

## Obsidian-compatible이 의미하는 것

"Obsidian-compatible Markdown Vault"는 다음을 의미합니다:

- 공식 Obsidian 앱이 열 수 있는 표준 Markdown 파일 구조
- `[[위키링크]]` 문법 지원 (Obsidian이 발명한 것이 아닌 Wikipedia 스타일)
- `#태그` 문법
- 파일 기반 Vault 구조 (폴더 = 섹션)

공식 Obsidian 앱과 LPHA Vault Web이 **같은 Vault 폴더**를 공유할 수 있으며, 각자 독립적으로 같은 `.md` 파일에 접근합니다.

---

## 공식 Obsidian 앱과의 관계

| 항목 | LPHA Vault Web | 공식 Obsidian 앱 |
|------|---------------|----------------|
| 유형 | 브라우저 기반 로컬 웹앱 | Electron 데스크톱 앱 |
| 설치 | 저장소에 포함 | 별도 선택 설치 (obsidian-official-pack) |
| Vault | ~/Vaults/Novel 공유 가능 | ~/Vaults/Novel 공유 가능 |
| 플러그인 | 없음 (v0.1) | 커뮤니티 플러그인 지원 |
| 라이선스 | Apache-2.0 | Obsidian 독자 라이선스 |
| 코드 | 독립 구현 | Obsidian 코드 |

---

## 공식 Obsidian 라이선스 주의사항

공식 Obsidian 앱은 LPHA-SOS와 별개의 라이선스를 따릅니다.

- **개인 사용**: 무료
- **상업적 사용**: 유료 라이선스 필요 (확인 필요)
- **라이선스 확인**: https://obsidian.md/license

LPHA-SOS는 Obsidian 앱의 라이선스 조건에 대해 책임지지 않습니다.
공식 Obsidian 앱을 사용하기 전에 Obsidian의 공식 라이선스를 직접 확인하세요.

---

## 관련 문서

- [obsidian-official-install.md](obsidian-official-install.md) — 공식 Obsidian 앱 선택 설치
- [lpha-vault-web.md](lpha-vault-web.md) — LPHA Vault Web 상세
- [github-distribution.md](github-distribution.md) — 외부 바이너리 미포함 원칙
