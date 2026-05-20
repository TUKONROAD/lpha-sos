# 한국저작권위원회 등록 신청 정보 초안

> **이 문서는 등록 신청 준비용 초안입니다.**
> 실제 신청 전에 한국저작권위원회 공식 양식과 안내를 반드시 확인하세요.
> 항목과 양식은 변경될 수 있습니다.

---

## 기본 정보 초안

| 항목 | 내용 |
|------|------|
| **저작물명** | LPHA-SOS — Local Personal Hybrid AI Secure OS |
| **영문명** | LPHA-SOS — Local Personal Hybrid AI Secure OS |
| **저작물 종류 후보** | 컴퓨터프로그램저작물 (소스코드), 어문저작물 (문서류), 편집저작물 (프로젝트 전체 구조) 가능성 검토 필요 |
| **창작자(저작자)** | HWAKSUNG OH |
| **창작연도** | 2026 |
| **공표 여부** | 공표 (GitHub 공개 저장소를 통한 공표 예정) |
| **공표일** | GitHub 공개 릴리스일 (확인 필요) |
| **국적** | 확인 필요 |
| **라이선스** | Apache License, Version 2.0 |

---

## 저작물 종류 검토

### 컴퓨터프로그램저작물로 등록하는 경우

대상 파일 후보:
- `apps/lpha-vaultd/lpha-vaultd.py` — 로컬 Vault HTTP 서비스
- `ai/privacy-router.py` — 민감정보 검사 모듈
- `ai/model-manager.py` — AI 모델 관리 모듈
- `tools/lpha` — 통합 CLI
- `ai/lpha-ai` — AI 런타임 CLI
- `apps/lpha-vault-web/app.js` — 프론트엔드 JavaScript
- `apps/lpha-vault-web/index.html` — UI HTML
- `apps/lpha-vault-web/style.css` — UI CSS
- 각종 bash 스크립트

### 어문저작물로 등록하는 경우

대상 파일 후보:
- `README.md`
- `docs/architecture.md`
- `docs/threat-model.md`
- `docs/privacy-model.md`
- `docs/writer-workflow.md`
- `vault-templates/` 아래 Markdown 템플릿들
- `legal/` 문서들

### 편집저작물로 등록하는 경우

- 프로젝트 전체 구조 (소스코드 + 문서 + 템플릿 + 설정의 결합)

---

## 주요 기능 설명 (등록 신청 시 활용)

LPHA-SOS는 소설 작가, 개인 지식노동자, 창작자를 위한 Local Personal Hybrid AI Secure OS 프로젝트입니다.

**핵심 구성요소**:

1. **LPHA Vault Web**: 브라우저 기반 로컬 Markdown 편집 환경
   - 외부 프레임워크 없는 순수 HTML/CSS/JavaScript
   - Obsidian-compatible Markdown Vault 구조 지원
   - [[위키링크]], #태그, 백링크 지원

2. **lpha-vaultd**: 로컬 Vault HTTP 서비스
   - Python 표준 라이브러리만 사용
   - Path traversal 방어, symlink escape 차단
   - root 실행 거부, 127.0.0.1 기본 바인딩

3. **Privacy Router**: 외부 전송 전 민감정보 검사
   - 이메일, 전화번호, RRN, API 키, JWT 등 탐지
   - 외부 API 호출 없음
   - 사용자 승인 구조

4. **AI Model Manager**: GGUF 모델 등록/목록/삭제 구조

5. **Chrome Secure Capsule**: 보안 강화 브라우저 실행 구조

6. **소설 Vault 템플릿**: 인물/장면/챕터/세계관/타임라인 등

7. **PKM Vault 템플릿**: 개인 지식관리 노트 구조

---

## 제출 자료 후보

| 자료 | 생성 방법 |
|------|---------|
| 소스 아카이브 (tar.gz) | `bash scripts/create-source-archive.sh --apply` |
| SHA-256 매니페스트 | `bash scripts/create-evidence-pack.sh --apply` |
| README.md | 저장소 직접 제출 |
| architecture.md | 저장소 직접 제출 |
| Git 커밋 이력 | `git log --pretty=fuller --date=iso > evidence/exports/git-log-fuller.txt` |
| 릴리스 태그 정보 | `git show v0.1.0 > evidence/exports/tag-v0.1.0.txt` |
| 스크린샷 | LPHA Vault Web 동작 화면 캡처 |

---

## 향후 처리 계획

- [ ] 저작물 종류 확정 (전문가 상담 후)
- [ ] 한국저작권위원회 공식 양식 확인
- [ ] 제출 자료 최종 준비
- [ ] 회사 명의 등록 여부 결정
- [ ] 실제 신청

---

*이 초안은 등록 준비를 위한 내부 참고 자료입니다. 법적 효력이 없습니다.*
