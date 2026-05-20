# 릴리스 전 증거 체크리스트

> 릴리스를 GitHub에 올리기 전과 후에 이 체크리스트를 완료하세요.
> 저작권·소유권 증거는 한 번에 완성되는 것이 아니라, 릴리스마다 지속적으로 축적됩니다.

---

## Part 0: 자동 테스트 통과 (필수 선행 조건)

- [ ] **전체 자동 테스트 PASS**: `bash scripts/run-all-tests.sh` → **PASS**
- [ ] **smoke test PASS**: `bash tests/smoke.sh` → 통과

---

## Part 0.5: 수동 테스트 핵심 항목 (필수)

*`tests/manual-test-plan.md` 참고*

- [ ] **lpha-vaultd 실제 실행 확인** — `python3 apps/lpha-vaultd/lpha-vaultd.py` 시작 성공
- [ ] **LPHA Vault Web 브라우저 접속 확인** — `http://127.0.0.1:47831` 정상 로드
- [ ] **Privacy Router 실제 탐지 확인** — 이메일 탐지, 안전 텍스트 구분
- [ ] **source archive 압축 해제 테스트** — `tar -tzf scriptor-os-lite-v0.1.tar.gz | head -20`
- [ ] **README 설치 명령 검증** — 첫 실행 명령이 실제로 작동하는지 확인

---

## Part 1: 코드 품질 및 보안 확인

### 기본 검사
- [ ] **전체 자동 테스트**: `bash scripts/run-all-tests.sh` → PASS
- [ ] **smoke test**: `bash tests/smoke.sh`
- [ ] **Python 문법 검사**: `bash scripts/lint.sh`
- [ ] **shellcheck 통과** (설치된 경우)
- [ ] **빌드 검증**: `bash build/verify-build.sh`

### 보안 확인
- [ ] **민감정보 없음**: API 키, 비밀번호, 개인정보 미포함 확인
  - `grep -r "sk-" . --include="*.py" --include="*.toml"`
  - `grep -r "API_KEY\s*=" . --include="*.py"`
- [ ] **외부 바이너리 없음**: Chrome, Obsidian, AI 모델 파일 미포함
  - `find . -name "*.gguf" -o -name "*.deb" -o -name "*.AppImage"`
- [ ] **Privacy Router로 README 검사**: `cat README.md | python3 ai/privacy-router.py --quiet`

---

## Part 2: 저작권·소유권 파일 확인

- [ ] **LICENSE** 파일 존재 (Apache-2.0)
- [ ] **OWNERSHIP.md** 존재 및 내용 최신화
- [ ] **COPYRIGHT** 파일 존재
- [ ] **AUTHORS.md** 존재 및 기여자 목록 최신화
- [ ] **SECURITY.md** 존재
- [ ] **CONTRIBUTING.md** 존재
- [ ] **README.md**에 저작권 표시 포함

---

## Part 3: 증거 자료 생성

### 필수
- [ ] **SHA-256 매니페스트 생성**
  ```bash
  bash scripts/create-evidence-pack.sh --apply
  ```
  → `evidence/manifest/sha256-YYYYMMDD.txt`

- [ ] **소스 아카이브 생성**
  ```bash
  bash scripts/create-source-archive.sh --apply
  ```
  → `evidence/releases/lpha-sos-vX.X.X.tar.gz`
  → `evidence/releases/lpha-sos-vX.X.X.tar.gz.sha256`

- [ ] **Git 커밋 이력 내보내기**
  ```bash
  git log --pretty=fuller --date=iso > evidence/exports/git-log-fuller.txt
  git log --stat --date=iso > evidence/exports/git-log-stat.txt
  ```

- [ ] **Git Bundle 생성**
  ```bash
  git bundle create evidence/exports/lpha-sos-$(date +%Y%m%d).bundle --all
  ```

### 권장
- [ ] **저작권 등록용 문서 export**
  ```bash
  bash scripts/create-copyright-export.sh --apply
  ```

- [ ] **Timestamp 지시사항 확인**
  ```bash
  bash scripts/create-timestamp-instructions.sh
  ```

- [ ] **Signed Tag 생성**
  ```bash
  git tag -s vX.X.X -m "LPHA-SOS vX.X.X"
  git show vX.X.X > evidence/exports/tag-vX.X.X.txt
  ```

### 선택
- [ ] **OpenTimestamps 생성** (opentimestamps-client 설치 후)
  ```bash
  ots stamp evidence/releases/lpha-sos-vX.X.X.tar.gz
  # → .ots 파일을 evidence/timestamps/로 이동
  ```

---

## Part 4: GitHub 릴리스

- [ ] **GitHub에 Push** (서명된 태그 포함)
  ```bash
  git push origin main
  git push origin vX.X.X
  ```

- [ ] **GitHub Release 생성**
  - 릴리스 노트 작성
  - `evidence/releases/lpha-sos-vX.X.X.tar.gz` 첨부
  - `evidence/releases/lpha-sos-vX.X.X.tar.gz.sha256` 첨부
  - `evidence/manifest/sha256-YYYYMMDD.txt` 첨부

- [ ] **저장소 공개일 기록** (최초 공개 시)
  ```bash
  echo "GitHub 공개일: $(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    > evidence/exports/repo-public-date.txt
  ```

---

## Part 5: 웹사이트 및 공개 기록

- [ ] **릴리스 노트 작성** (RELEASE_NOTES.md)
- [ ] **웹사이트/GitHub Pages 업데이트**
- [ ] **Wayback Machine 보관 요청**
  - `https://web.archive.org/save/https://github.com/USERNAME/lpha-sos`
- [ ] **Wayback Machine URL 기록** (`evidence/exports/wayback-urls.txt`)

---

## Part 6: 한국저작권위원회 등록 준비 (선택)

- [ ] `legal/copyright-registration-kr.md` 체크리스트 완료
- [ ] `legal/copyright-registration-form-draft.md` 정보 최신화
- [ ] 소스 아카이브 준비 완료
- [ ] 저작자 정보 확인 (HWAKSUNG OH, 2026)
- [ ] 등록 신청 (한국저작권위원회 공식 안내 확인 후)

---

## 증거 패키지 보관 위치

```
evidence/
├── manifest/           # SHA-256 해시 목록
├── timestamps/         # OpenTimestamps .ots 파일
├── releases/           # 소스 아카이브 (.tar.gz, .sha256)
└── exports/            # git log, git bundle, 기타 export
    └── copyright-docs/ # 저작권 등록용 문서 사본
```

**오프라인 백업**: `evidence/` 디렉터리 전체를 외부 저장소에 정기적으로 백업하세요.

---

## 민감정보 주의

evidence pack에 **절대 포함하지 말아야 할 것**:
- API 키, 비밀키, 토큰
- 개인 이메일, 전화번호, 주소
- 비공개 계약서, 법적 문서 원본
- 비밀번호, 인증 정보
- `.env` 파일, `secrets.toml` 등

---

*이 체크리스트는 각 릴리스마다 복사해서 사용하세요.*
*파일명: `evidence/releases/checklist-vX.X.X-YYYYMMDD.md`*
