# 한국저작권위원회 등록 준비 체크리스트

> **이 문서는 법적 조언이 아닙니다.**
> 실제 신청 전에 한국저작권위원회 공식 안내(www.cros.or.kr)를 확인하고,
> 필요한 경우 법적 전문가의 검토를 받으세요.

---

## 개요

저작권은 창작과 동시에 발생하지만, 분쟁 시 입증 자료가 없으면 불리합니다.
한국저작권위원회 등록은 **선행 개발 및 창작 사실을 공적으로 기록**하는 데 도움이 됩니다.

---

## 등록 대상 후보

다음 저작물이 등록 대상이 될 수 있습니다. 종류에 따라 절차가 다를 수 있습니다.

| 등록 후보 | 저작물 종류 (추정) | 비고 |
|---------|-----------------|------|
| 소스 코드 전체 | 컴퓨터프로그램저작물 | lpha-vaultd, privacy-router 등 |
| 설계 문서 / 아키텍처 문서 | 어문저작물 또는 도형저작물 | docs/architecture.md 등 |
| README 및 사용자 문서 | 어문저작물 | README.md, docs/*.md |
| UI 설계 구조 | 미술저작물 또는 컴퓨터프로그램저작물 가능성 | LPHA Vault Web 레이아웃 |
| Vault 템플릿 | 어문저작물 또는 편집저작물 | vault-templates/ |
| 프로젝트 전체 | 편집저작물 가능성 | 결합 구조 |

> **주의**: 저작물 종류 분류는 실제 신청 전에 전문가와 함께 확인하세요.

---

## 준비 자료 체크리스트

### 필수 자료

- [ ] **소스 아카이브** (`create-source-archive.sh --apply`로 생성)
  - `.git` 디렉터리 미포함
  - `node_modules`, `__pycache__` 미포함
  - SHA-256 해시 함께 보관

- [ ] **README.md** (프로젝트 설명)

- [ ] **저작자 정보**: HWAKSUNG OH, 2026

- [ ] **OWNERSHIP.md** (소유권 선언)

- [ ] **COPYRIGHT** (저작권 표시)

- [ ] **LICENSE** (Apache-2.0)

### 권장 추가 자료

- [ ] **architecture.md** (설계 문서)

- [ ] **릴리스 매니페스트** (`create-evidence-pack.sh --apply`로 생성)
  - 모든 파일의 SHA-256 해시 목록
  - 생성 날짜 포함

- [ ] **Git 커밋 이력 export**
  ```bash
  git log --pretty=fuller --date=iso > evidence/exports/git-log-fuller.txt
  git log --stat --date=iso > evidence/exports/git-log-stat.txt
  ```

- [ ] **Git 릴리스 태그**
  ```bash
  git tag -s v0.1.0 -m "LPHA-SOS v0.1.0"
  git show v0.1.0 > evidence/exports/tag-v0.1.0.txt
  ```

- [ ] **스크린샷** (LPHA Vault Web 동작 화면)

- [ ] **Timestamp proof** (OpenTimestamps 등 — 선택)

### 제출 전 확인

- [ ] 공개 저장소에 올라간 내용과 제출 내용이 일치하는지 확인
- [ ] 민감정보(API 키, 비밀번호, 개인정보)가 포함되지 않았는지 확인
- [ ] 제3자 코드가 포함된 경우 해당 라이선스 표시 확인
- [ ] 회사 명의 등록 시 권리 귀속 문서 준비

---

## 신청 주의사항

1. **실제 신청 정보는 한국저작권위원회 공식 안내를 확인하세요.**
   - 공식 사이트: https://www.cros.or.kr
   - 신청 양식, 수수료, 제출 방식은 변경될 수 있습니다.

2. **등록 전 공개 범위와 제출 범위를 확인하세요.**
   - GitHub에 공개된 코드는 이미 공중에 공표된 것으로 볼 수 있습니다.
   - 미공개 코드를 등록할 경우 별도의 처리가 필요할 수 있습니다.

3. **회사 명의 등록 시 권리 귀속 문서가 필요합니다.**
   - 개인 저작자(HWAKSUNG OH)와 회사 간 IP 양도 계약 또는 사용권 계약이 있어야 합니다.
   - `legal/company-ownership.md` 참고.

4. **프로그램 등록과 저작권 등록의 차이를 확인하세요.**
   - 컴퓨터프로그램저작물 등록은 한국저작권위원회(프로그램등록부)를 통합니다.

---

## 참고 링크

- 한국저작권위원회: https://www.cros.or.kr
- 프로그램 등록 안내: https://www.cros.or.kr/pgmRgtService/main.do
- Apache License 2.0: https://www.apache.org/licenses/LICENSE-2.0

---

*이 체크리스트는 등록 준비를 위한 참고 자료입니다. 법적 효력을 갖지 않습니다.*
