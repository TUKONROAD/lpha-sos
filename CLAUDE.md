# CLAUDE.md — Scriptor OS / LPHA-SOS 프로젝트 지침

이 파일은 Claude Code가 이 저장소에서 작업할 때 따라야 할 프로젝트 규칙입니다.

---

## 프로젝트 정체성

| 항목 | 값 |
|------|---|
| **공식 제품명** | Scriptor OS Lite v0.1 |
| **내부 기술명** | LPHA-SOS (Local Personal Hybrid AI Secure OS) |
| **GitHub 저장소명** | lpha-sos |
| **핵심 목적** | 소설 작성 + 개인 지식관리 + AI 보조 |
| **저작자** | HWAKSUNG OH |
| **라이선스** | Apache-2.0 |

---

## 배포 전 필수 원칙

**구현 후 바로 GitHub push 또는 Release를 하지 않습니다.**

모든 변경은 다음 순서를 따릅니다:

```
구현 → 작동 테스트 → 오류 확인 → 디버깅 → 재테스트
     → 보안 점검 → 문서 점검 → Git commit
     → evidence pack 생성 → GitHub push → GitHub Release
```

**테스트하지 않은 기능은 완료로 표시하지 않습니다.**

---

## 금지 사항 (사용자 명시적 승인 전 금지)

- `git push` — GitHub에 push하지 않음
- `git push --force` — 절대 금지
- `sudo` 명령 — 관리자 권한 작업
- 외부 다운로드 (curl, wget, apt-get install 등)
- 디스크 파티션/포맷 관련 명령
- GitHub Release 자동 생성
- ISO 빌드 강행
- Chrome, Obsidian, AI 모델 등 외부 바이너리 저장소 포함

---

## 테스트 요구사항

GitHub push 전에 반드시:

```bash
bash scripts/run-all-tests.sh
```

이 스크립트가 PASS를 반환해야 합니다.

---

## 보안 원칙

- API 키, 비밀번호, 토큰을 파일에 평문 저장 금지
- `.env`, `secrets/`, `*.key`, `*.pem` 파일은 절대 커밋하지 않음
- AI 모델 파일(`*.gguf`, `*.safetensors`)은 저장소에 포함하지 않음
- 외부 바이너리(Chrome, Obsidian, Brave)는 저장소에 포함하지 않음
- `lpha-vaultd`는 root 실행 금지
- 모든 위험 스크립트는 dry-run이 기본값

---

## 코드 원칙

- bash 스크립트: `#!/usr/bin/env bash` + `set -Eeuo pipefail` 필수
- Python: 표준 라이브러리 우선, 외부 의존성 최소화
- 위험 작업 스크립트: `--apply` 플래그 없이는 dry-run
- 주석: WHY가 비명시적일 때만 작성
- 허위 주장 금지: 구현되지 않은 것을 완성되었다고 표현하지 않음

---

## 브랜드 사용 규칙

- 사용자/외부 문서에서: **Scriptor OS** 또는 **Scriptor OS Lite**
- 기술 코드/컴포넌트에서: **LPHA-SOS**, `lpha-vaultd`, `LPHA Vault Web` 등
- 두 이름을 혼용하지 않음 — 문맥에 맞게 선택

---

## 법적 규칙

- Obsidian 앱 코드, UI, 로고를 복제하지 않음
- Chrome, Obsidian, Brave 바이너리를 저장소에 포함하지 않음
- AI 모델 파일을 저장소에 포함하지 않음
- 제3자 소프트웨어의 라이선스를 침해하지 않음
- 저작권 표시: Copyright (c) 2026 HWAKSUNG OH

---

## 관련 문서

- `docs/testing-and-release-gate.md` — 배포 전 품질 게이트 상세
- `scripts/run-all-tests.sh` — 자동 테스트 실행
- `tests/manual-test-plan.md` — 수동 테스트 절차
- `legal/release-evidence-checklist.md` — 릴리스 체크리스트
- `SECURITY.md` — 보안 정책
- `OWNERSHIP.md` — 소유권 정보
