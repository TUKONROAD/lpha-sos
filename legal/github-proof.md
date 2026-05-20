# GitHub 기반 선행 개발 증거 체계

## 개요

GitHub 공개 저장소의 commit history, signed tags, release artifacts는
**특정 코드·문서가 특정 시점에 존재했음을 증명하는 가장 강력한 실용적 증거** 중 하나입니다.

아이디어 자체보다 실제 코드, 커밋 기록, 릴리스 기록이 더 강한 증거가 됩니다.

---

## 증거 요소별 설명

### 1. Commit History

GitHub의 커밋 기록은 각 변경의 작성자, 날짜, 내용을 포함합니다.

```bash
# 전체 커밋 이력 내보내기 (증거 보관용)
git log --pretty=fuller --date=iso > evidence/exports/git-log-fuller.txt

# 변경 통계 포함 이력
git log --stat --date=iso > evidence/exports/git-log-stat.txt

# 특정 파일 이력
git log --follow --date=iso -- apps/lpha-vaultd/lpha-vaultd.py \
  > evidence/exports/git-log-vaultd.txt
```

### 2. Signed Commits (GPG 서명)

GPG 서명된 커밋은 작성자 신원을 암호학적으로 검증할 수 있습니다.

```bash
# GPG 키 생성 (처음 한 번)
gpg --full-generate-key

# Git에 GPG 키 등록
git config --global user.signingkey YOUR_KEY_ID
git config --global commit.gpgsign true

# 서명된 커밋
git commit -S -m "LPHA-SOS v0.1.0 initial release"

# 서명 확인
git log --show-signature -1
```

**GitHub에서**: Settings → SSH and GPG keys → New GPG key

### 3. Signed Tags (서명된 릴리스 태그)

```bash
# 서명된 태그 생성 (실제 릴리스 시 실행)
# 지금은 실행하지 마세요 — 릴리스 준비 후 실행하세요
git tag -s v0.1.0 -m "LPHA-SOS v0.1.0 — Initial MVP Scaffold

저작자: HWAKSUNG OH
창작연도: 2026
라이선스: Apache-2.0

주요 구성요소:
- LPHA Vault Web (브라우저 기반 Markdown 편집 환경)
- lpha-vaultd (로컬 Vault HTTP 서비스)
- Privacy Router (민감정보 검사 모듈)
- AI Model Manager (GGUF 모델 관리)
- Chrome Secure Capsule 설계
- 소설/PKM Vault 템플릿"

# 태그 정보 내보내기 (증거 보관용)
git show v0.1.0 > evidence/exports/tag-v0.1.0.txt

# 태그 목록 내보내기
git tag -l -n9 > evidence/exports/tags.txt
```

### 4. GitHub Releases

GitHub Release는 태그와 연결되어 특정 시점의 소스 스냅샷을 보존합니다.

- Release tarball: GitHub이 자동 생성
- Release zip: GitHub이 자동 생성
- 추가 첨부 가능: SHA-256 매니페스트, 소스 아카이브

```bash
# GitHub CLI로 릴리스 생성 (실제 릴리스 시)
# gh release create v0.1.0 \
#   --title "LPHA-SOS v0.1.0 — MVP Scaffold" \
#   --notes-file RELEASE_NOTES.md \
#   evidence/releases/lpha-sos-v0.1.0.tar.gz \
#   evidence/releases/lpha-sos-v0.1.0.tar.gz.sha256
```

### 5. SHA-256 Manifest

모든 파일의 SHA-256 해시 목록:

```bash
# 전체 매니페스트 생성
bash scripts/create-evidence-pack.sh --apply

# 또는 직접 생성
find . -type f ! -path "./.git/*" | sort | xargs sha256sum \
  > evidence/manifest/sha256-$(date +%Y%m%d-%H%M%S).txt
```

### 6. Git Bundle (로컬 백업)

Git bundle은 전체 저장소 이력을 하나의 파일로 보관합니다.

```bash
# 전체 저장소 bundle 생성
git bundle create evidence/exports/lpha-sos-$(date +%Y%m%d).bundle --all

# bundle 무결성 확인
git bundle verify evidence/exports/lpha-sos-$(date +%Y%m%d).bundle
```

### 7. Repository Archive (저장소 공개 기록)

- GitHub에서 저장소를 Public으로 설정한 날짜와 시간을 기록하세요.
- Repository Settings에서 공개 이력 확인 불가 → 별도로 기록하세요.

```bash
# 저장소 공개일 기록 (GitHub에 push하기 전 또는 직후)
echo "저장소 GitHub 공개일: $(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  > evidence/exports/repo-public-date.txt
```

### 8. GitHub Pages / Website Archive

- GitHub Pages 또는 별도 웹사이트에 프로젝트 소개 페이지를 공개합니다.
- web.archive.org (Wayback Machine)으로 공개일을 보존합니다.

```bash
# Wayback Machine에 저장 요청 (브라우저에서)
# https://web.archive.org/save/https://github.com/USERNAME/lpha-sos
```

---

## 권장 워크플로우

```
[코드 작성/커밋]
      ↓ (signed commit)
[main branch에 push]
      ↓
[릴리스 준비]
      ↓
[git tag -s v0.1.0 ...]
      ↓
[create-evidence-pack.sh --apply]
      ↓
[create-source-archive.sh --apply]
      ↓
[GitHub Release 생성 + SHA-256 첨부]
      ↓
[Wayback Machine 저장 요청]
      ↓
[optional: OpenTimestamps]
      ↓
[evidence/ 디렉터리 안전 보관]
```

---

## 증거 보관 원칙

- **오프라인 백업**: evidence/exports/ 를 외부 저장소(HDD, USB, 개인 서버)에 백업하세요.
- **민감정보 금지**: API 키, 비밀번호, 개인정보는 절대 포함하지 마세요.
- **날짜 포함**: 모든 내보내기 파일에 생성 날짜를 포함하세요.
- **해시 보관**: 아카이브 파일의 SHA-256 해시를 별도로 보관하세요.
