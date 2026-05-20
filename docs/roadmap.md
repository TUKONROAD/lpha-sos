# Scriptor OS 로드맵

## 명명 규칙 (Naming Convention)

| 릴리스명 | 내부 기술명 | 설명 |
|---------|-----------|------|
| Scriptor OS Lite v0.1 | LPHA-SOS v0.1 | GitHub MVP scaffold |
| Scriptor OS Lite v0.2 | LPHA-SOS v0.2 | 실제 사용 가능한 환경 |
| Scriptor OS Lite v0.3 | LPHA-SOS v0.3 | 보안 강화 + ISO 실험 |
| Scriptor OS (미정) | LPHA-SOS vX.X | 독립 OS 방향 탐구 |

> **v0.1의 한계를 솔직하게 명시합니다.**
> Scriptor OS Lite v0.1은 완성된 독립 OS가 아닙니다.
> Linux-compatible minimal substrate 위에서 시작하는 MVP scaffold입니다.

---

## v0.1 — Scriptor OS Lite v0.1 (현재)

**내부 기술명**: LPHA-SOS v0.1
**목표**: 보안/AI/창작 중심 OS 레이어와 핵심 앱 구조를 검증하는 GitHub 배포 가능한 scaffold

### 포함된 것
- [x] LPHA Vault Web (순수 HTML/CSS/JS + lpha-vaultd Python 서버)
- [x] lpha-vaultd (Python 표준 라이브러리 기반 로컬 Vault API)
- [x] Privacy Router (로컬 패턴 매칭, 외부 API 없음)
- [x] AI Model Manager skeleton (GGUF 모델 등록/목록/삭제)
- [x] Chrome Secure Capsule (설치/실행 스크립트 + 보안 정책)
- [x] Chromium fallback
- [x] 공식 Obsidian 선택 설치 구조
- [x] 소설 Vault 템플릿 (인물/장면/챕터/세계관/타임라인/갈등/대사/수정/AI프롬프트)
- [x] PKM Vault 템플릿
- [x] tools/lpha CLI
- [x] First Boot Wizard (dry-run 중심)
- [x] 보안 정책 초안 (nftables, AppArmor, Chrome 관리 정책)
- [x] CI (shellcheck + Python 문법 + smoke test)
- [x] 저작권·소유권 증거 패키지 구조 (legal/, evidence/)
- [x] 전체 문서화

### 의도적으로 포함하지 않은 것
- ISO 빌드 (v0.2 목표)
- 실제 rootfs 빌드
- A/B 업데이트
- 완성된 AppArmor 프로파일
- 전체 디스크 암호화 스크립트

---

## v0.2 — Scriptor OS Lite v0.2 (계획)

**내부 기술명**: LPHA-SOS v0.2
**목표**: 실제 Linux 설치 환경 위에서 소설 작가가 매일 사용할 수 있는 환경

### 계획
- [ ] lpha-vaultd 안정화 (실제 사용 피드백 반영)
- [ ] LPHA Vault Web 기능 확장
  - [ ] 파일 이름 변경, 폴더 생성/이동
  - [ ] 이미지 미리보기, 첨부 파일 관리
  - [ ] 전체 텍스트 검색 개선
- [ ] llama.cpp 연동 실제 구현 (ai-pack)
- [ ] Git 백업 실제 구현 (git init, commit)
- [ ] Syncthing 설정 자동화
- [ ] 경량 데스크톱 환경 선택 (Sway/i3wm 또는 Openbox)
- [ ] 첫 설치 스크립트 (Ubuntu/Debian 위에)
- [ ] Scriptor OS 공식 웹사이트 공개

---

## v0.3 — Scriptor OS Lite v0.3 (탐구)

**내부 기술명**: LPHA-SOS v0.3
**목표**: 보안 강화, 최소 ISO 실험, 실제 하드웨어 테스트

### 계획
- [ ] 최소 Debian/Ubuntu 기반 ISO 실험 빌드
- [ ] 전체 디스크 암호화 (LUKS) 설정 스크립트
- [ ] 검증된 AppArmor 프로파일
- [ ] 보안 감사 준비
- [ ] Tauri 기반 LPHA Vault 데스크톱 앱 실험 (dev-pack)
- [ ] Godot 비주얼 노벨 개발 환경 (game-pack)

---

## 장기 목표 — Scriptor OS (독립 방향, 미정)

**내부 기술명**: LPHA-SOS vX.X
> 이것은 **가능성**입니다. 확정된 계획이 아닙니다.

### 탐구할 방향
- Windows/Linux/macOS/Android 계통에서 독립적인 OS 레이어
- immutable root + A/B 업데이트
- 완전히 사용자 제어 가능한 보안 모델
- 창작/AI/지식관리에 최적화된 경량 데스크톱 환경

### 현실적 제약
- 많은 개발 자원이 필요합니다.
- 기존 OS 생태계와의 호환성을 잃을 수 있습니다.
- v0.1~v0.3을 성공적으로 완성한 후에 고려할 방향입니다.

---

## 버전 원칙

각 버전에서 지켜야 할 원칙:
1. **허위 주장 금지** — 구현되지 않은 것을 완성되었다고 말하지 않는다.
2. **로컬 우선** — 사용자 데이터는 항상 로컬 우선.
3. **수동 제어** — AI, 동기화, 외부 전송은 사용자가 명시적으로 제어.
4. **안전한 기본값** — 모든 위험한 작업은 dry-run이 기본.
5. **법적 안전** — 외부 바이너리, 브랜드, 라이선스를 존중.
6. **브랜드 일관성** — 제품명(Scriptor OS)과 기술명(LPHA-SOS)을 구분해 사용.
