# Scriptor OS / LPHA-SOS 배포 전 품질 게이트

## 원칙

**구현 후 바로 배포하지 않습니다. 테스트하지 않은 기능은 완료로 표시하지 않습니다.**

```
구현
  ↓
작동 테스트 (run-all-tests.sh + 수동 테스트)
  ↓
오류 발견 시 → 디버깅 → 재테스트
  ↓
보안 점검 (보안 점검 PASS 전 push 금지)
  ↓
문서 점검 (README, CHANGELOG, SECURITY.md 최신 여부)
  ↓
Git commit
  ↓
evidence pack 생성
  ↓
GitHub push
  ↓
GitHub Release 배포
```

---

## 자동 테스트 항목 (`scripts/run-all-tests.sh`)

| # | 항목 | 실패 시 |
|---|------|--------|
| 1 | Python 파일 문법 (`py_compile`) | FAIL — 즉시 중단 |
| 2 | Bash 스크립트 문법 (`bash -n`) | FAIL |
| 3 | shellcheck (설치된 경우) | WARN (선택) |
| 4 | 핵심 파일 존재 확인 | FAIL |
| 5 | tests/smoke.sh | FAIL |
| 6 | evidence 스크립트 dry-run | FAIL |
| 7 | .gitignore 민감 패턴 확인 | FAIL |
| 8 | 실제 민감정보 grep | FAIL |
| 9 | 외부 바이너리 없음 확인 | FAIL |
| 10 | AI 모델 파일 없음 확인 | FAIL |
| 11 | README에 Scriptor OS / LPHA-SOS 명칭 존재 | WARN |
| 12 | OWNERSHIP.md / legal/ / evidence/ 존재 | FAIL |

---

## 수동 테스트 항목 (`tests/manual-test-plan.md`)

GitHub Release 전에 수동으로 완료해야 하는 항목:

### 핵심 (MUST)
- [ ] lpha-vaultd 실제 시작 및 `/api/status` 응답 확인
- [ ] LPHA Vault Web 브라우저 접속 (`http://127.0.0.1:47831`)
- [ ] Markdown 파일 생성/편집/저장 확인
- [ ] Privacy Router 민감정보 탐지 확인
- [ ] `lpha doctor` 정상 실행 확인

### 권장 (SHOULD)
- [ ] 자동 저장 (debounce) 동작 확인
- [ ] `[[위키링크]]` 인식 및 클릭 동작
- [ ] 백링크 계산 결과 확인
- [ ] path traversal 차단 확인 (API 직접 호출)
- [ ] source archive 압축 해제 테스트

---

## 보안 테스트 항목

GitHub push 전 반드시:

```bash
# 1. 민감정보 없음 확인
grep -rn "sk-[A-Za-z0-9]\{20,\}" . --include="*.py" --include="*.toml" \
  --exclude-dir=.git | grep -v privacy-router

# 2. 외부 바이너리 없음 확인
find . \( -name "*.gguf" -o -name "*.AppImage" -o -name "*.deb" \) \
  ! -path "./.git/*"

# 3. 비밀 파일 없음 확인
find . \( -name ".env" -o -name "*.key" -o -name "*.pem" \) \
  ! -path "./.git/*"

# 4. .gitignore 검증
git check-ignore ".env" "secrets/" "test.gguf" "test.key"
```

---

## 문서 점검 항목

| 문서 | 확인 사항 |
|------|---------|
| README.md | 브랜드명(Scriptor OS / LPHA-SOS) 올바른지, 다음 명령 정확한지 |
| SECURITY.md | 버전 정보 최신인지 |
| OWNERSHIP.md | 저작자 정보 정확한지 |
| docs/roadmap.md | 현재 버전 상태 정확한지 |
| docs/architecture.md | 구조도가 현재 코드를 반영하는지 |
| legal/release-evidence-checklist.md | 체크리스트 완료 여부 |

---

## GitHub Release 전 체크리스트

### 자동 (스크립트)
- [ ] `bash scripts/run-all-tests.sh` → **PASS**
- [ ] `bash scripts/create-evidence-pack.sh --apply` 성공
- [ ] `bash scripts/create-source-archive.sh --apply --version=scriptor-os-lite-vX.X` 성공
- [ ] `bash scripts/create-copyright-export.sh --apply` 성공

### 수동 (사람이 직접)
- [ ] `tests/manual-test-plan.md` 핵심 항목 완료
- [ ] lpha-vaultd 실제 시작 확인
- [ ] LPHA Vault Web 브라우저 접속 확인
- [ ] Privacy Router 실제 탐지 확인
- [ ] source archive 압축 해제 및 내용 확인
- [ ] README 설치 명령 실제 실행 검증

### 저작권/증거
- [ ] `legal/release-evidence-checklist.md` 완료
- [ ] OWNERSHIP.md 최신화
- [ ] COPYRIGHT 최신화
- [ ] git tag (signed 권장) 생성

### GitHub 작업 (사용자 직접)
- [ ] `git push origin main`
- [ ] `git push origin vX.X.X` (태그)
- [ ] GitHub Release 생성 + 아카이브 첨부
- [ ] Wayback Machine 보관 요청

---

## 버전 게이트

| 버전 상태 | 게이트 |
|---------|------|
| MVP scaffold (v0.1) | 자동 테스트 PASS + 핵심 수동 테스트 |
| 실제 사용 (v0.2+) | 전체 자동 + 전체 수동 + 보안 감사 |
| Release 후보 | 외부 베타 테스터 피드백 |

---

## 참고

- `scripts/run-all-tests.sh` — 자동 테스트 실행
- `tests/manual-test-plan.md` — 수동 테스트 절차
- `tests/smoke.sh` — CI smoke test
- `legal/release-evidence-checklist.md` — 전체 릴리스 체크리스트
