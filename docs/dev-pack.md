# Dev Pack — 앱 개발 환경

## 철학

Dev Pack은 LPHA-SOS 위에서 가벼운 앱/서비스 개발을 가능하게 합니다.
무거운 IDE, Docker, 대형 빌드 시스템은 포함하지 않습니다.
소설 작가가 간단한 도구를 직접 만들거나, 개발자가 창작 도구를 확장하는 것을 지원합니다.

## 설치 항목

```bash
lpha pack install dev-pack --dry-run   # 미리보기
lpha pack install dev-pack --apply     # 실제 설치
```

| 도구 | 용도 |
|------|------|
| Rust + Cargo | 시스템 도구, Tauri 앱 개발 |
| Node.js + npm | 웹앱, 스크립트 |
| Bun 또는 pnpm | 빠른 패키지 관리 |
| Tauri | 경량 데스크톱 앱 (Rust + 웹뷰) |
| Python venv 도구 | Python 가상환경 관리 |
| GitHub CLI (gh) | GitHub 연동 |

## 목표 개발 환경

- **경량 에디터**: VS Code (미포함, 별도 설치), Neovim, Helix 등
- **터미널 중심**: 무거운 IDE 없이 터미널 + 경량 에디터
- **Tauri**: Electron보다 훨씬 가벼운 데스크톱 앱 프레임워크

## LPHA-SOS와 연동 아이디어

Dev Pack을 통해 만들 수 있는 것:
- lpha-vaultd 확장 플러그인 (Python)
- 소설 작성 보조 스크립트 (Bash/Python)
- Tauri 기반 LPHA Vault 데스크톱 앱 (v0.3 실험)
- 개인 AI 파이프라인 스크립트

## 주의사항

- Dev Pack은 기본 설치에 포함되지 않습니다.
- 소설 작가가 개발 도구를 원하지 않으면 설치하지 않아도 됩니다.
- Rust 빌드는 메모리와 시간이 필요합니다 (8GB RAM에서 가능, 느림).
