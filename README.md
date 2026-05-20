# Scriptor OS Lite v0.1
### Powered by LPHA-SOS (Local Personal Hybrid AI Secure OS)

> **Scriptor OS Lite v0.1** — 완성된 독립 OS가 아닙니다.
> GitHub에 배포 가능한 보안/AI/창작 중심 OS 레이어와 핵심 앱 구조를 검증하는 MVP scaffold입니다.

---

## 브랜드 구조

| 이름 | 역할 |
|------|------|
| **Scriptor OS** | 공식 브랜드/제품명 — 사용자와 시장을 향한 이름 |
| **LPHA-SOS** | 내부 기술 구조명 — Local Personal Hybrid AI Secure OS |
| **lpha-sos** | GitHub 저장소명 |
| **Scriptor OS Lite v0.1** | 현재 릴리스명 (MVP scaffold) |

**Scriptor OS**는 소설 작가, 창작자, 개인 지식노동자를 위한 제품 브랜드입니다.
**LPHA-SOS**는 그 제품을 구동하는 내부 OS 레이어 구조의 기술 명칭입니다.

---

## 프로젝트 철학

**Scriptor OS**는 소설 작가, 개인 지식노동자, 창작자를 위한 제품입니다.
그 핵심을 구동하는 기술 구조가 **LPHA-SOS**(Local Personal Hybrid AI Secure OS)입니다.

**Scriptor OS의 기본 작업 중심은 소설 작성, 개인 지식관리, AI 보조입니다.**

일반 범용 데스크톱 OS를 대체하는 것이 목표가 아닙니다.
무거운 환경, 불필요한 백그라운드 서비스, 텔레메트리 없이
**당신의 글, 노트, 아이디어를 로컬에서 안전하게 보호하는 것**이 목표입니다.

---

## 핵심 설계 원칙

- **로컬 우선**: 사용자의 글, 노트, 지식, AI 작업 기록은 기본적으로 로컬 Vault에만 있습니다.
- **가볍고 빠르게**: 구형/저사양 노트북(Intel i7-4700HQ급, RAM 8GiB)에서도 소설 작성과 AI 보조가 가능해야 합니다.
- **보안 지향**: "완성된 최고 보안 OS"가 아니라 "보안을 진지하게 설계하는 MVP scaffold"입니다.
- **Privacy First**: Cloud AI를 쓸 수 있지만, 전체 Vault를 자동 전송하지 않습니다. 외부 전송 전 Privacy Router를 거칩니다.
- **허위 주장 금지**: 이 프로젝트는 보안에 관해 과장된 주장을 하지 않습니다.

---

## LPHA Vault Web 핵심 원칙

> **LPHA-SOS Lite는 공식 Obsidian 앱을 브라우저로 복제한 것이 아닙니다.**
> **LPHA-SOS Lite는 Obsidian Vault와 호환되는 브라우저 기반 로컬 Markdown 작업 환경을 제공합니다.**
> **사용자의 파일은 로컬 Vault에 남으며, 공식 Obsidian 앱과 LPHA Vault Web이 같은 Vault를 공유할 수 있습니다.**

LPHA Vault Web은 독립적인 브라우저 기반 Markdown 편집 환경입니다.
공식 Obsidian 앱의 코드, UI, 로고, 브랜드를 복제하지 않습니다.
공식 Obsidian 앱은 선택적으로 설치할 수 있으며, 같은 `~/Vaults/Novel` 경로를 공유합니다.

---

## Chrome Secure Capsule 원칙

> **Chrome Secure Capsule은 Cloud AI, 웹앱, GitHub, LPHA Vault Web을 위한 기본 브라우저 환경입니다.**
> **단, Chrome 바이너리는 GitHub 저장소나 ISO에 직접 포함하지 않고, 사용자 동의 후 공식 경로를 통해 설치합니다.**

---

## 대상 하드웨어

| 항목 | 기준 |
|------|------|
| CPU | Intel Core i7-4700HQ급 이상 |
| RAM | 8GiB |
| GPU | Intel HD Graphics 4600급 내장 |
| 저장장치 | 256GB 이상 |
| 대표 기기 | Samsung 노트북 동급 |

목표: 이 사양에서 소설 작성, 지식관리, 로컬 AI(경량 모델), 클라우드 AI 보조, 가벼운 앱/게임 개발 가능.

자세한 내용: [docs/hardware-target.md](docs/hardware-target.md)

---

## 핵심 사용 시나리오

### 1. 소설 작성
- LPHA Vault Web에서 Markdown으로 소설 초고 작성
- 인물/장면/챕터/세계관/타임라인 템플릿 활용
- 로컬 AI로 문장 교정, 아이디어 제안 (수동 실행)
- Privacy Router로 선택 텍스트만 Cloud AI에 전달
- Git으로 버전 관리 및 백업

### 2. 개인 지식관리
- `~/Vaults/` 아래 Markdown 노트
- `[[위키링크]]`로 아이디어 연결
- 태그, 백링크, 빠른 검색
- Syncthing over Tailscale로 기기 간 동기화

### 3. AI 보조
- 로컬 AI: llama.cpp 호환 GGUF 모델, 수동 실행
- Cloud AI: Chrome Secure Capsule에서 사용, 전체 Vault 자동 전송 없음
- Privacy Router: 외부 전송 전 이메일/전화번호/API키 등 민감정보 경고

---

## 포함 항목 (기본)

- **LPHA Vault Web**: 브라우저 기반 로컬 Markdown 편집 환경
- **lpha-vaultd**: 로컬 Vault HTTP 서비스 (Python 표준 라이브러리)
- **Chrome Secure Capsule**: 보안 강화 Chrome 설치/실행 구조 (바이너리 미포함)
- **Chromium fallback**: Chrome 설치 불가 시 Chromium 대안
- **Privacy Router**: 외부 전송 전 민감정보 검사 (로컬 전용)
- **AI model manager**: GGUF 모델 등록/목록/삭제 골격
- **소설 Vault 템플릿**: 인물/장면/챕터/세계관/타임라인/갈등/대사/수정/AI프롬프트
- **PKM Vault 템플릿**: 개인 지식관리 노트 구조
- **tools/lpha CLI**: 설치, 실행, 상태 확인 통합 CLI
- **보안 정책 초안**: nftables, AppArmor, sandbox wrapper
- **Git 백업 구조**: 버전 관리 + 백업
- **CI**: shellcheck + Python 문법 검사 + smoke test

---

## 제외 항목 (기본)

다음은 기본 설치에 포함되지 않습니다:

- VS Code, GNOME, KDE, 대형 IDE
- Docker (기본 탑재 없음)
- Snap (기본 의존 없음)
- LibreOffice, 대형 오피스
- Unity/Unreal 같은 고사양 게임 엔진
- 텔레메트리, 광고, 추적 구성요소
- 자동 시작되는 AI 데몬
- 상시 실행 메신저/브라우저 서버
- Telegram, WhatsApp 기본 설치

---

## 선택 Pack

| Pack | 내용 |
|------|------|
| `dev-pack` | Rust, Node.js, Bun/pnpm, Tauri, Python venv, GitHub CLI |
| `game-pack` | Godot 3.x/4.x, 2D/비주얼노벨/경량 3D 개발 중심 |
| `brave-pack` | Brave 브라우저 선택 설치 |
| `ai-pack` | llama.cpp 빌드/설치, GGUF 모델 등록, 로컬 추론 서버 |
| `obsidian-official-pack` | 공식 Obsidian 앱 선택 설치 |

```bash
lpha pack list
lpha pack install dev-pack --dry-run
lpha pack install dev-pack --apply
```

---

## 법적 안전 원칙

- **Obsidian**: 공식 Obsidian 앱은 선택 설치 대상입니다. 코드, UI, 로고, 브랜드를 복제하지 않습니다.
- **Chrome**: 바이너리를 저장소에 포함하지 않습니다. 사용자 동의 후 공식 경로 설치.
- **Brave, Godot, llama.cpp, AI 모델**: 각각의 라이선스를 따릅니다.
- **Third-party software keeps its own license.**
- 이 저장소에는 독점 바이너리, AI 모델, 외부 브라우저 바이너리를 포함하지 않습니다.
- Chrome, Chromium, Obsidian, Brave, Godot, llama.cpp, 각 AI 모델은 각각의 라이선스를 직접 확인하세요.

---

## 첫 실행 (개념)

```bash
git clone https://github.com/YOUR_USERNAME/lpha-sos.git
cd lpha-sos

# 상태 확인
python3 tools/lpha doctor

# Vault 초기화 (dry-run 기본)
python3 tools/lpha vault init --dry-run

# 실제 초기화
python3 tools/lpha vault init --apply

# lpha-vaultd 실행
python3 apps/lpha-vaultd/lpha-vaultd.py

# Chrome에서 LPHA Vault Web 열기
# http://127.0.0.1:47831

# Chrome 설치 (dry-run 기본)
bash apps/chrome-secure-capsule/chrome-secure-install.sh

# 또는 first-boot wizard
bash install/first-boot-wizard.sh --dry-run
bash install/first-boot-wizard.sh --apply
```

---

## GitHub 배포 방식

이 저장소는 **소스 코드와 스크립트만** 포함합니다.
Chrome, Obsidian, Brave, AI 모델 같은 외부 구성요소는 **사용자 동의 후 공식 경로**에서 설치합니다.

자세한 내용: [docs/github-distribution.md](docs/github-distribution.md)

---

## Scriptor OS Lite v0.1 한계 명시

- **Scriptor OS Lite v0.1은 완성된 독립 OS가 아닙니다.**
- Linux-compatible minimal substrate 위에서 시작하는 MVP scaffold입니다.
- 장기적으로는 Windows/Linux/macOS/Android 계통이 아닌 독립 OS를 지향할 수 있습니다.
- 현재는 Ubuntu/Debian 계열 Linux에서 테스트됩니다.
- 모든 보안 기능은 설계 초안 수준입니다. 실전 보안 감사를 거치지 않았습니다.
- ISO 빌드, A/B 업데이트, immutable root은 장기 목표입니다.

로드맵: [docs/roadmap.md](docs/roadmap.md)

---

## 문서

| 문서 | 내용 |
|------|------|
| [docs/architecture.md](docs/architecture.md) | 전체 구조 ASCII 다이어그램 |
| [docs/threat-model.md](docs/threat-model.md) | 위협 모델 |
| [docs/privacy-model.md](docs/privacy-model.md) | 개인정보 보호 원칙 |
| [docs/hardware-target.md](docs/hardware-target.md) | 대상 하드웨어 |
| [docs/lpha-vault-web.md](docs/lpha-vault-web.md) | LPHA Vault Web 상세 |
| [docs/chrome-secure-capsule.md](docs/chrome-secure-capsule.md) | Chrome 보안 실행 모델 |
| [docs/obsidian-compatibility.md](docs/obsidian-compatibility.md) | Obsidian 호환성 원칙 |
| [docs/ai-runtime.md](docs/ai-runtime.md) | 로컬/클라우드 AI 구조 |
| [docs/privacy-router.md](docs/privacy-router.md) | 외부 전송 전 민감정보 검사 |
| [docs/writer-workflow.md](docs/writer-workflow.md) | 소설 작성 워크플로우 |
| [docs/knowledge-management.md](docs/knowledge-management.md) | 개인 지식관리 워크플로우 |
| [docs/sync-over-tailscale.md](docs/sync-over-tailscale.md) | 동기화 설계 |
| [docs/roadmap.md](docs/roadmap.md) | 로드맵 |

---

## 지원 언어 (LPHA Vault Web)

LPHA Vault Web은 다음 언어를 지원합니다:

| 코드 | 언어 | 방향 |
|------|------|------|
| `ko` | 한국어 | LTR |
| `en` | English | LTR |
| `ru` | Русский | LTR |
| `tr` | Türkçe | LTR |
| `es` | Español | LTR |
| `zh` | 中文 | LTR |
| `ar` | العربية | **RTL** |
| `fa` | فارسی | **RTL** |

브라우저 언어 자동 감지 → localStorage 저장 → 아랍어/페르시아어 선택 시 RTL 레이아웃 자동 적용.

---

## 품질 원칙

Scriptor OS / LPHA-SOS는 구현 후 바로 배포하지 않습니다.
모든 변경은 다음 과정을 거칩니다:

```
구현 → 작동 테스트 → 디버깅 → 재테스트 → 보안 점검 → 문서 점검
     → Git commit → evidence pack → GitHub Release
```

**테스트하지 않은 기능은 완료로 표시하지 않습니다.**

```bash
# GitHub push 전 반드시 실행
bash scripts/run-all-tests.sh
```

| 문서 | 내용 |
|------|------|
| [docs/testing-and-release-gate.md](docs/testing-and-release-gate.md) | 배포 전 품질 게이트 |
| [tests/manual-test-plan.md](tests/manual-test-plan.md) | 수동 테스트 절차 |
| [scripts/run-all-tests.sh](scripts/run-all-tests.sh) | 자동 테스트 실행 |

---

## 저작권·소유권 증거 패키지

LPHA-SOS는 GitHub 공개 저장소, signed commits, release manifest, SHA-256 checksums, optional timestamp proof, 한국저작권위원회 등록 준비 문서를 함께 관리할 수 있도록 설계됩니다.

**저작자**: HWAKSUNG OH  
**창작연도**: 2026

```bash
# 증거 패키지 생성 (dry-run 미리보기)
bash scripts/create-evidence-pack.sh

# 실제 생성
bash scripts/create-evidence-pack.sh --apply

# 소스 아카이브 생성
bash scripts/create-source-archive.sh --apply

# 저작권 등록용 문서 export
bash scripts/create-copyright-export.sh --apply

# Timestamp 지시사항 확인
bash scripts/create-timestamp-instructions.sh
```

**주의**:
- 실제 저작권 등록, 법률 검토, 회사 명의 이전은 저장소 스크립트가 대신하지 않습니다.
- 본 저장소는 증빙 자료 생성을 돕는 구조를 제공합니다.
- 민감정보(API 키, 비밀키, 개인정보)는 evidence pack에 절대 포함하지 마세요.

| 문서 | 내용 |
|------|------|
| [OWNERSHIP.md](OWNERSHIP.md) | 소유권 및 저작자 정보 |
| [COPYRIGHT](COPYRIGHT) | 저작권 표시 |
| [AUTHORS.md](AUTHORS.md) | 저작자 및 기여자 목록 |
| [legal/](legal/) | 저작권 등록 준비 문서 |
| [evidence/](evidence/) | 증거 자료 보관 구조 |

---

## 라이선스

프로젝트 자체 코드: **Apache-2.0**

Third-party software keeps its own license.
Chrome, Chromium, Obsidian, Brave, Godot, llama.cpp, AI 모델은 각각의 라이선스를 따릅니다.

---

*Scriptor OS — 당신의 글은 당신의 것입니다.*
*Powered by LPHA-SOS (Local Personal Hybrid AI Secure OS)*
