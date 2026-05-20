# 도메인·웹사이트 공개 증거

## 개요

공식 웹사이트와 도메인을 통한 프로젝트 공개는
특정 시점에 이 프로젝트가 존재하고 운영되고 있었다는 **공개 증거**가 됩니다.
GitHub Pages나 정적 웹사이트를 통해 비용 없이 시작할 수 있습니다.

---

## 도메인 후보

| 도메인 | 용도 | 비고 |
|--------|------|------|
| `lpha-sos.dev` | 프로젝트 공식 도메인 | 미등록 (확인 필요) |
| `lpha-sos.io` | 대안 | 미등록 (확인 필요) |
| `lpha-sos.com` | 대안 | 미등록 (확인 필요) |
| `lpha.tukonroad.com` | 회사 서브도메인 | 회사 명의 관리 시 |
| GitHub Pages URL | `USERNAME.github.io/lpha-sos` | 무료, 즉시 사용 가능 |

> **주의**: 도메인 등록 전에 이미 등록된 도메인인지 확인하세요.
> 도메인 구매는 이 저장소 스크립트가 자동으로 수행하지 않습니다.

---

## GitHub Pages (무료, 즉시 가능)

GitHub Pages로 프로젝트 소개 페이지를 만드는 방법:

### 방법 1: docs/ 폴더 사용

```bash
# GitHub 저장소 Settings → Pages
# Source: Deploy from a branch
# Branch: main / docs (또는 root)
```

### 방법 2: gh-pages 브랜치

```bash
# gh-pages 브랜치에 정적 웹사이트 파일 배포
# GitHub Actions로 자동화 가능
```

### 방법 3: Jekyll / Hugo

GitHub Pages는 Jekyll을 기본 지원합니다.
간단한 `index.html`만으로도 충분합니다.

---

## 웹사이트에 포함할 내용

공개 증거로 활용할 수 있는 웹사이트 내용:

- [ ] **프로젝트 소개**: LPHA-SOS 목적, 핵심 기능
- [ ] **저작권 표시**: `Copyright (c) 2026 HWAKSUNG OH`
- [ ] **라이선스 정보**: Apache-2.0
- [ ] **GitHub 저장소 링크**
- [ ] **릴리스 페이지 링크**
- [ ] **문서 링크**: README, architecture, roadmap
- [ ] **초기 공개일 표시**

---

## 공개일 기록 방법

```bash
# 웹사이트 공개 날짜를 파일로 기록
cat > evidence/exports/website-launch.txt << EOF
LPHA-SOS 공식 웹사이트/GitHub Pages 공개 기록

공개 URL: https://USERNAME.github.io/lpha-sos
          (또는 https://lpha-sos.dev 등)
공개 날짜: $(date -u +%Y-%m-%dT%H:%M:%SZ)
저작자: HWAKSUNG OH
EOF
```

---

## Wayback Machine (web.archive.org) 보관

공개 웹사이트를 Wayback Machine에 보관하면 제3자 서버에 날짜가 기록됩니다.

```
# 브라우저에서 수행:
# https://web.archive.org/save/https://github.com/USERNAME/lpha-sos
# https://web.archive.org/save/https://USERNAME.github.io/lpha-sos
```

저장 후 Wayback Machine URL을 `evidence/exports/wayback-urls.txt`에 기록하세요.

---

## 공개 증거 체크리스트

- [ ] GitHub 저장소 Public 설정
- [ ] GitHub Pages 또는 웹사이트 공개
- [ ] 공개 URL 기록
- [ ] 공개일 기록 (`website-launch.txt`)
- [ ] Wayback Machine 보관 요청
- [ ] Wayback Machine URL 기록
- [ ] 스크린샷 보관 (`evidence/exports/screenshots/`)
- [ ] 도메인 등록 (선택, 별도 구매 필요)

---

## 도메인 등록 시 권장 사항

도메인을 등록하는 경우:

1. **WHOIS 정보 기록**: 등록일, 등록자 정보 스크린샷 보관
2. **개인정보 보호**: WHOIS Privacy 서비스 사용 여부 결정
3. **회사 명의 등록**: 회사 명의로 등록 시 법인 정보 필요
4. **자동 갱신 설정**: 도메인 만료로 인한 분실 방지
5. **도메인 등록 후 evidence에 기록**

```bash
# 도메인 등록 후 WHOIS 정보 저장 (예시)
# whois lpha-sos.dev > evidence/exports/whois-lpha-sos.txt
```
