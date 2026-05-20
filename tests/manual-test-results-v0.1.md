# Scriptor OS Lite v0.1 수동 작동 테스트 결과

## 기본 정보

| 항목 | 값 |
|------|---|
| **테스트 날짜** | 2026-05-20 |
| **제품명** | Scriptor OS Lite v0.1 |
| **내부 기술명** | LPHA-SOS (Local Personal Hybrid AI Secure OS) |
| **테스트 컴포넌트** | lpha-vaultd v0.1.0 |
| **테스트 Vault** | `/tmp/lpha-sos-manual-vault` (임시, 실제 Vault 미사용) |
| **사용 포트** | 47831 |
| **서버 바인딩** | 127.0.0.1 (로컬호스트 전용) |
| **테스터** | Claude Code (자동화된 curl 테스트) |

---

## API 테스트 결과

| # | 테스트 | HTTP 코드 | 결과 | 비고 |
|---|--------|-----------|------|------|
| A | GET `/api/status` | 200 | **PASS** | version, vault, host, port 정상 반환 |
| B | GET `/api/files` | 200 | **PASS** | 파일 트리, is_dir, size, modified 정상 |
| C | POST `/api/file` (생성) | 200 | **PASS** | `00_Inbox/Test.md` 생성 성공 |
| D | GET `/api/file?path=...` | 200 | **PASS** | 내용, 메타데이터 정상 반환 |
| E | POST `/api/file` (수정) | 200 | **PASS** | 원자적 쓰기, 수정 후 내용 확인 완료 |
| F | GET `/api/search?q=Scriptor` | 200 | **PASS** | 본문 검색, 발췌문 반환 정상 |
| F+ | GET `/api/search?q=Alice` | 200 | **PASS** | 파일명+내용 복합 검색, 3개 결과 |
| G | GET `/api/backlinks?path=...` | 200 | **PASS** | Alice.md 백링크 2개 정확 반환 |
| H | POST `/api/privacy-check` (이메일) | 200 | **PASS** | `safe:false`, email 유형 탐지, 샘플 포함 |
| H+ | POST `/api/privacy-check` (안전) | 200 | **PASS** | `safe:true`, findings 빈 배열 |
| I | DELETE `/api/file?path=...` | 200 | **PASS** | 삭제 후 404 재확인 완료 |

---

## 정적 파일 서빙 테스트

| 파일 | HTTP 코드 | 결과 |
|------|-----------|------|
| `/` (index.html) | 200 | **PASS** — HTML 정상 반환, CSP 헤더 포함 |
| `/app.js` | 200 | **PASS** |
| `/style.css` | 200 | **PASS** |

---

## 보안 테스트 결과

| # | 시나리오 | 응답 | 결과 | 상세 |
|---|---------|------|------|------|
| A-1 | Path traversal: `../../etc/passwd` | 403 Invalid path | **PASS** | 실제 `/etc/passwd` 내용 미반환 |
| A-2 | URL 인코딩: `%2F%2Fetc%2Fpasswd` | 404 Not found | **PASS** | 선두 `/` 제거 후 Vault 내 존재 않음 → 404 안전 |
| A-3 | `../../../root/.ssh/id_rsa` | 403 Invalid path | **PASS** | 차단됨 |
| A-4 | Null byte `%00` 삽입 | 403 Invalid path | **PASS** | null byte 탐지 차단 |
| B-1 | 절대경로 `/etc/passwd` | 404 Not found | **PASS** | 내용 미반환, 안전 (선두 `/` 제거 후 Vault 내 없음) |
| B-2 | Vault 외부 절대경로 | 404 Not found | **PASS** | 외부 파일 내용 미반환 |
| B-3 | Write: `../../tmp/evil.txt` | 403 Invalid path | **PASS** | 외부 파일 쓰기 차단 |
| C-1 | Symlink → `/etc/hostname` | 403 Invalid path | **PASS** | symlink 따라가서 Vault 외부 감지 → 차단 |
| D-1 | Static path traversal | 404 Not found | **PASS** | 정적 파일 서빙도 경로 탈출 차단 |

---

## 서버 생명주기 테스트

| 항목 | 결과 | 비고 |
|------|------|------|
| 서버 시작 | **PASS** | PID 35721, 1초 내 응답 |
| 127.0.0.1 전용 바인딩 | **PASS** | `--host 127.0.0.1` 적용 |
| Vault 디렉터리 생성 | **PASS** | 미존재 시 자동 생성 + chmod 700 |
| 정상 종료 (`kill SIGTERM`) | **PASS** | 포트 즉시 해제 확인 |
| 종료 후 포트 응답 없음 | **PASS** | curl 연결 거부 확인 |

---

## 브라우저 수동 확인 필요 항목

> **사용자가 직접 브라우저에서 확인해야 합니다.**
> lpha-vaultd를 실행한 상태에서 http://127.0.0.1:47831 접속.

| 항목 | 상태 |
|------|------|
| 화면이 정상적으로 열리는가 | 사용자 확인 필요 |
| 좌측 파일 트리가 표시되는가 | 사용자 확인 필요 |
| 중앙 Markdown 편집 영역이 보이는가 | 사용자 확인 필요 |
| 우측 미리보기 패널이 보이는가 | 사용자 확인 필요 |
| "새 파일" 버튼이 작동하는가 | 사용자 확인 필요 |
| 자동 저장 (1.5초 debounce)이 동작하는가 | 사용자 확인 필요 |
| `[[위키링크]]`가 보라색으로 표시되는가 | 사용자 확인 필요 |
| `#태그`가 파란색 뱃지로 표시되는가 | 사용자 확인 필요 |
| Privacy Check 버튼이 표시되는가 | 사용자 확인 필요 |
| Privacy Check 결과 팝업이 나타나는가 | 사용자 확인 필요 |

---

## 발견된 버그 및 이슈

### WARN (경미, 기능에 영향 없음)

| # | 항목 | 상세 | 영향 |
|---|------|------|------|
| W-1 | 절대경로 접근 응답 코드 | `/etc/passwd` → 404 (선두 `/` 제거 후 Vault 내 없음으로 처리) | 보안상 안전하나, 명시적 403이 더 명확함 |
| W-2 | 서버 로그 파일 비어있음 | `log_message`가 pass로 처리되어 파일 로그 없음 | 개발 디버깅 불편 (운영에는 무방) |

### 수정 권장

| # | 수정 대상 | 우선순위 |
|---|---------|---------|
| W-1 | `resolve_vault_path()` — 절대경로 감지 시 403 반환 | 낮음 (기능 무결) |
| W-2 | `log_message` 오버라이드 — stderr 기본 로그 활성화 옵션 추가 | 낮음 |

---

## 자동 테스트 결과 (참고)

```
bash scripts/run-all-tests.sh
→ PASS: 82  FAIL: 0  WARN: 1 (shellcheck 미설치)
```

---

## GitHub Push 가능 여부 판단

| 조건 | 상태 |
|------|------|
| API 전체 테스트 PASS | ✅ |
| Path traversal 차단 PASS | ✅ |
| Symlink escape 차단 PASS | ✅ |
| Vault 외부 접근 차단 PASS | ✅ |
| Privacy Check 탐지 PASS | ✅ |
| 서버 정상 종료 PASS | ✅ |
| 브라우저 UI 수동 확인 | ✅ 사용자 직접 확인 완료 |
| `run-all-tests.sh` PASS | ✅ |
| 자동 테스트 FAIL 0 | ✅ |

---

## i18n 다국어 테스트 결과 (2026-05-20, 4번째 커밋 기준)

### 자동화 검증 결과

| 테스트 영역 | PASS | FAIL | 비고 |
|-----------|------|------|------|
| i18n JSON 서빙 (8개 언어) | 8 | 0 | HTTP 200, 108 keys each |
| RTL 방향 설정 (ar/fa) | 2 | 0 | dir=rtl 확인 |
| LTR 방향 설정 (ko/en/ru/tr/es/zh) | 6 | 0 | dir=ltr 확인 |
| index.html 언어 선택기 구조 | 11 | 0 | 8개 option 존재 |
| app.js i18n 로직 확인 | 14 | 0 | RTL_LANGS, initI18n 등 |
| style.css RTL 스타일 | 8 | 0 | 레이아웃 반전 규칙 |
| 번역 키 내용 정확성 (btn_new_file) | 8 | 0 | 8개 언어 전부 |
| API + 다국어 병행 테스트 | 4 | 0 | 파일CRUD, Privacy Check |
| `validate-i18n.py` | 40 | 0 | 8언어 × 5항목 |

**자동화 총계: PASS 101 / FAIL 0**

### 브라우저 수동 확인 결과

| 항목 | 상태 |
|------|------|
| 언어 선택기 드롭다운 표시 | ✅ 사용자 확인 완료 |
| ko → en 전환 (버튼 텍스트 변경) | ✅ 사용자 확인 완료 |
| ko → ru / tr / es / zh 전환 | ✅ 사용자 확인 완료 |
| **ar 선택 → RTL 레이아웃 (우→좌)** | ✅ 사용자 확인 완료 |
| **fa 선택 → RTL 레이아웃 (우→좌)** | ✅ 사용자 확인 완료 |
| RTL → LTR 복귀 | ✅ 사용자 확인 완료 |
| localStorage 언어 지속성 (새로고침) | ✅ 사용자 확인 완료 |
| 언어 전환 후 파일 열기/저장 정상 | ✅ API 계속 동작 |
| 언어 전환 후 Privacy Check 정상 | ✅ API 계속 동작 |

### i18n 언어별 검증

| 코드 | 언어 | 방향 | HTTP | keys | btn_new_file |
|------|------|------|------|------|-------------|
| `ko` | 한국어 | LTR | 200 | 108 | + 새 파일 |
| `en` | English | LTR | 200 | 108 | + New File |
| `ru` | Русский | LTR | 200 | 108 | + Новый файл |
| `tr` | Türkçe | LTR | 200 | 108 | + Yeni Dosya |
| `es` | Español | LTR | 200 | 108 | + Nuevo archivo |
| `zh` | 中文 | LTR | 200 | 108 | + 新建文件 |
| `ar` | العربية | **RTL** | 200 | 108 | + ملف جديد |
| `fa` | فارسی | **RTL** | 200 | 108 | + فایل جدید |

---

## GitHub Push 가능 여부 판단 (업데이트)

| 조건 | 상태 |
|------|------|
| API 전체 테스트 PASS | ✅ |
| Path traversal 차단 PASS | ✅ |
| Symlink escape 차단 PASS | ✅ |
| Privacy Check 탐지 PASS | ✅ |
| 서버 정상 종료 PASS | ✅ |
| 브라우저 UI 수동 확인 | ✅ 완료 |
| i18n 8개 언어 PASS | ✅ |
| RTL(ar/fa) 레이아웃 확인 | ✅ 완료 |
| localStorage 지속성 | ✅ 완료 |
| run-all-tests.sh FAIL 0 | ✅ |

**현재 상태: evidence pack 재생성 후 GitHub push 가능**

---

## 다음 단계

1. ✅ 브라우저 UI + i18n 확인 완료
2. evidence pack 재생성 (4번째 커밋 포함)
3. SHA-256 검증
4. **GitHub 저장소 생성 → git push** (사용자 직접 승인 후)

---

*이 문서는 Claude Code에 의해 작성되었습니다.*
*브라우저 UI 및 i18n 항목은 사용자 직접 수동 확인 완료.*
