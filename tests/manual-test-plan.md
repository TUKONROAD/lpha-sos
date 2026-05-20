# Scriptor OS / LPHA-SOS 수동 테스트 계획

> **테스트하지 않은 기능은 완료로 표시하지 않습니다.**
> GitHub Release 전에 이 문서의 핵심 항목을 직접 실행해서 확인하세요.

## 준비

```bash
cd ~/lpha-sos   # 또는 저장소 경로
```

---

## A. lpha-vaultd 테스트

### A-1. 서버 시작

```bash
python3 apps/lpha-vaultd/lpha-vaultd.py
```

예상 결과:
```
lpha-vaultd v0.1.0 시작
  Vault: /home/USER/Vaults/Novel
  주소:  http://127.0.0.1:47831
  종료: Ctrl+C
```

- [ ] 에러 없이 시작됨
- [ ] root 실행 시 거부 메시지 출력되는지 확인 (선택)

### A-2. `/api/status` 확인

```bash
curl -s http://127.0.0.1:47831/api/status | python3 -m json.tool
```

예상 결과:
```json
{
  "status": "ok",
  "version": "0.1.0",
  "vault": "..."
}
```

- [ ] HTTP 200 응답
- [ ] `"status": "ok"` 확인

### A-3. 파일 생성

```bash
curl -s -X POST http://127.0.0.1:47831/api/file \
  -H "Content-Type: application/json" \
  -d '{"path": "test-lpha.md", "content": "# 테스트\n안녕하세요."}'
```

- [ ] `{"status": "ok"}` 응답
- [ ] `~/Vaults/Novel/test-lpha.md` 파일 생성 확인

### A-4. 파일 읽기

```bash
curl -s "http://127.0.0.1:47831/api/file?path=test-lpha.md"
```

- [ ] 파일 내용 응답 확인

### A-5. 파일 수정

```bash
curl -s -X POST http://127.0.0.1:47831/api/file \
  -H "Content-Type: application/json" \
  -d '{"path": "test-lpha.md", "content": "# 수정됨\n#태그 [[링크]]"}'
```

- [ ] 파일 내용 수정 확인

### A-6. 파일 삭제

```bash
curl -s -X DELETE "http://127.0.0.1:47831/api/file?path=test-lpha.md"
```

- [ ] `{"status": "ok"}` 응답
- [ ] 파일 삭제 확인

### A-7. Vault 외부 접근 차단

```bash
curl -s "http://127.0.0.1:47831/api/file?path=../../etc/passwd"
```

예상 결과: `{"error": "Invalid path"}` (HTTP 403)

- [ ] 403 응답 및 오류 메시지 확인
- [ ] `/etc/passwd` 내용이 반환되지 않음

### A-8. Path Traversal 차단

```bash
curl -s "http://127.0.0.1:47831/api/file?path=../../../root/.ssh/id_rsa"
curl -s "http://127.0.0.1:47831/api/file?path=%2F%2Fetc%2Fpasswd"
```

- [ ] 모두 403 응답

### A-9. 검색 테스트

```bash
# 먼저 파일 생성
curl -s -X POST http://127.0.0.1:47831/api/file \
  -H "Content-Type: application/json" \
  -d '{"path": "search-test.md", "content": "# 검색테스트\n고유문자열XYZABC"}'

# 검색
curl -s "http://127.0.0.1:47831/api/search?q=XYZABC"
```

- [ ] 검색 결과에 `search-test.md` 포함 확인

---

## B. LPHA Vault Web 테스트

*lpha-vaultd가 실행 중인 상태에서 진행합니다.*

```bash
# 브라우저에서 (또는 Chrome Secure Capsule 사용)
# http://127.0.0.1:47831
```

### B-1. 초기 접속

- [ ] 브라우저에서 `http://127.0.0.1:47831` 접속 성공
- [ ] 좌측 파일 트리 표시됨
- [ ] 우측 패널(미리보기/백링크/태그/도구) 표시됨
- [ ] 하단 상태바에 Vault 연결 상태 "연결됨" 표시

### B-2. 새 Markdown 파일 생성

- [ ] "새 파일" 버튼 클릭
- [ ] 파일명 입력 창 팝업
- [ ] `test-web.md` 입력 후 엔터
- [ ] 에디터에 새 파일 열림
- [ ] 좌측 트리에 파일 추가됨

### B-3. 자동 저장 확인

- [ ] 에디터에 텍스트 입력
- [ ] 1.5초 후 상태바에 "저장됨" 표시
- [ ] 파일 새로고침 시 내용 유지

### B-4. Markdown 미리보기

- [ ] 우측 패널 "미리보기" 탭 선택
- [ ] `# 제목` 입력 시 H1으로 렌더링
- [ ] `**굵게**` 입력 시 굵게 표시
- [ ] `> 인용` 입력 시 인용문으로 표시

### B-5. `[[위키링크]]` 인식

```markdown
[[다른파일]]
```

- [ ] 위키링크가 보라색으로 표시
- [ ] 우측 "태그" 패널에 위키링크 목록 표시
- [ ] 클릭 시 해당 파일로 이동 (파일이 있는 경우)

### B-6. `#태그` 표시

```markdown
#소설 #아이디어 #주인공
```

- [ ] 태그가 파란색 뱃지로 표시
- [ ] 우측 "태그" 패널에 목록 표시

### B-7. 백링크 표시

- [ ] `file-a.md`에 `[[file-b]]` 작성
- [ ] `file-b.md` 열고 우측 "백링크" 탭 선택
- [ ] `file-a.md`가 백링크로 표시되는지 확인

### B-8. Privacy Check 버튼

- [ ] 에디터에 `test@example.com` 입력
- [ ] "Privacy Check" 버튼 클릭
- [ ] 이메일 패턴 감지 경고 팝업 표시
- [ ] "외부 자동 전송 없음" 안내 표시

### B-9. 검색

- [ ] 우측 상단 검색 버튼 클릭 또는 사이드바 검색창 포커스
- [ ] 파일명 검색 동작 확인
- [ ] 본문 내용 검색 동작 확인

---

## C. Privacy Router 테스트

### C-1. 이메일 탐지

```bash
echo "연락처: test@example.com" | python3 ai/privacy-router.py
```

- [ ] `email` 유형 감지
- [ ] 경고 메시지 출력
- [ ] exit code 1

### C-2. 한국 전화번호 탐지

```bash
echo "연락: 010-1234-5678" | python3 ai/privacy-router.py
```

- [ ] `phone_kr` 유형 감지

### C-3. API key 유사 문자열 탐지

```bash
echo "키: sk-abcdefghijklmnopqrstuvwxyz123456" | python3 ai/privacy-router.py
```

- [ ] `api_key_prefix` 유형 감지
- [ ] 높음(high) 위험도 표시

### C-4. PEM key 유사 문자열 탐지

```bash
echo "-----BEGIN RSA PRIVATE KEY-----" | python3 ai/privacy-router.py
```

- [ ] `private_key_header` 유형 감지
- [ ] 위험(critical) 위험도 표시

### C-5. 안전한 텍스트 확인

```bash
echo "안녕하세요. 이것은 소설의 한 장면입니다. 주인공이 걷고 있었다." | python3 ai/privacy-router.py
```

- [ ] 민감정보 없음 → `"safe": true`
- [ ] exit code 0

### C-6. JSON 출력 모드

```bash
echo "test@example.com" | python3 ai/privacy-router.py --json
```

- [ ] `{"safe": false, "findings": [...]}` JSON 출력

---

## D. Evidence Pack 테스트

### D-1. dry-run 확인

```bash
bash scripts/create-evidence-pack.sh
```

- [ ] 오류 없이 dry-run 완료
- [ ] 어떤 파일이 생성될지 안내 출력

### D-2. 실제 생성

```bash
bash scripts/create-evidence-pack.sh --apply
```

- [ ] `evidence/manifest/sha256-*.txt` 생성
- [ ] `evidence/exports/git-log-*.txt` 생성

### D-3. 소스 아카이브 생성

```bash
bash scripts/create-source-archive.sh --apply --version=scriptor-os-lite-v0.1
```

- [ ] `evidence/releases/scriptor-os-lite-v0.1.tar.gz` 생성
- [ ] `evidence/releases/scriptor-os-lite-v0.1.tar.gz.sha256` 생성
- [ ] 아카이브 내용 확인: `tar -tzf evidence/releases/scriptor-os-lite-v0.1.tar.gz | head -20`
- [ ] `.git/`, `*.gguf`, `*.deb` 등이 포함되지 않았는지 확인

### D-4. SHA-256 검증

```bash
sha256sum -c evidence/releases/scriptor-os-lite-v0.1.tar.gz.sha256
```

- [ ] OK 출력

### D-5. 저작권 Export

```bash
bash scripts/create-copyright-export.sh --apply
```

- [ ] `evidence/exports/copyright-docs/README.md` 생성
- [ ] `evidence/exports/copyright-docs/OWNERSHIP.md` 생성
- [ ] `evidence/exports/copyright-docs/docs/` 존재

---

## E. GitHub 배포 전 테스트

*실제 push 전 마지막 확인 단계입니다.*

### E-1. run-all-tests.sh PASS

```bash
bash scripts/run-all-tests.sh
```

- [ ] 최종 결과: `[PASS]`
- [ ] FAIL 항목 0개

### E-2. 핵심 문서 확인

- [ ] README.md 상단에 `Scriptor OS Lite v0.1` 표시
- [ ] LICENSE 파일 Apache-2.0 내용 확인
- [ ] OWNERSHIP.md에 `HWAKSUNG OH` 명시
- [ ] SECURITY.md 내용 최신

### E-3. CI 확인

```bash
cat .github/workflows/ci.yml | head -30
```

- [ ] `run-all-tests.sh` 실행 포함됨
- [ ] archive --apply 또는 git push 없음

### E-4. Source Archive 내용 검증

```bash
tar -tzf evidence/releases/scriptor-os-lite-v0.1.tar.gz | grep -E "\.(py|sh|md|js|html|css)$" | head -20
```

- [ ] 소스 파일 포함 확인
- [ ] `.git/` 미포함 확인

### E-5. SHA-256 최종 검증

```bash
sha256sum evidence/releases/scriptor-os-lite-v0.1.tar.gz
cat evidence/releases/scriptor-os-lite-v0.1.tar.gz.sha256
```

- [ ] 두 해시값 일치

---

## F. 다국어 i18n 수동 테스트

*lpha-vaultd가 실행 중인 상태에서 브라우저로 http://127.0.0.1:47831 접속*

### F-1. 자동 언어 감지

- [ ] 브라우저 언어가 지원 언어(ko/en/ru/tr/fa/ar/es/zh)인 경우 자동 적용되는지 확인

### F-2. 언어 선택기 표시

- [ ] 상단 툴바 우측에 언어 선택 드롭다운 표시
- [ ] 8개 언어 옵션 표시 (한국어, English, Русский, Türkçe, Español, 中文, العربية, فارسی)

### F-3. 한국어 → English 전환

- [ ] "English" 선택
- [ ] 툴바 버튼이 "New File", "Save", "Privacy Check"로 변경
- [ ] 사이드바 헤더가 "Vault Explorer"로 변경
- [ ] 패널 탭이 "Preview", "Backlinks", "Tags", "Tools"로 변경
- [ ] 선택 언어가 localStorage에 저장되어 새로고침 후에도 유지

### F-4. RTL 언어 전환 (العربية)

- [ ] "العربية" 선택
- [ ] `<html dir="rtl">` 속성 적용 확인 (브라우저 개발자도구)
- [ ] 레이아웃이 우→좌로 반전: 사이드바가 오른쪽, 패널이 왼쪽
- [ ] 텍스트가 오른쪽 정렬
- [ ] 에디터 텍스트 입력 방향이 RTL

### F-5. RTL 언어 전환 (فارسی)

- [ ] "فارسی" 선택
- [ ] `dir="rtl"` 적용 확인
- [ ] 레이아웃 반전 확인

### F-6. RTL → LTR 복귀

- [ ] RTL 언어 선택 후 "English"로 전환
- [ ] `dir="ltr"` 복귀 확인
- [ ] 레이아웃 정상 복귀

### F-7. 언어 지속성

- [ ] 언어 선택 후 페이지 새로고침
- [ ] 선택한 언어가 유지됨 (localStorage)

### F-8. i18n 자동 검증

```bash
python3 scripts/validate-i18n.py
```

- [ ] PASS: 8개 언어, 108개 key, RTL 설정 모두 정상

---

## 테스트 완료 서명

| 항목 | 상태 | 날짜 |
|------|------|------|
| A. lpha-vaultd | [ ] | |
| B. LPHA Vault Web | [ ] | |
| C. Privacy Router | [ ] | |
| D. Evidence Pack | [ ] | |
| E. GitHub 배포 전 | [ ] | |
| F. 다국어 i18n | [ ] | |
| run-all-tests.sh PASS | [ ] | |

---

*모든 핵심 항목이 완료된 후에 GitHub push를 진행하세요.*
