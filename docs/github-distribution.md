# GitHub 배포 방식

## 저장소 / 브랜드 명명 구조

| 항목 | 값 |
|------|---|
| **브랜드/제품명** | Scriptor OS |
| **현재 릴리스명** | Scriptor OS Lite v0.1 |
| **GitHub 저장소명** | `lpha-sos` |
| **내부 기술명** | LPHA-SOS |
| **GitHub URL** | `github.com/USERNAME/lpha-sos` |

**GitHub 저장소명은 기술명 기반 `lpha-sos`를 유지합니다.**
릴리스와 외부 공개 문서에서는 제품명 `Scriptor OS Lite`를 사용합니다.

### Release 명명 예시

```
Scriptor OS Lite v0.1         ← GitHub Release 제목
lpha-sos v0.1.0               ← git tag
scriptor-os-lite-v0.1.tar.gz  ← 소스 아카이브 파일명
```

---

## 왜 외부 바이너리를 포함하지 않는가?

Scriptor OS / LPHA-SOS GitHub 저장소에는 Chrome, Obsidian, Brave, AI 모델 같은 외부 구성요소를 포함하지 않습니다.

### 이유

1. **라이선스 문제**: Chrome(Google EULA), Obsidian(Obsidian EULA), AI 모델(각 모델별 라이선스)은 재배포에 제한이 있을 수 있습니다.
2. **저장소 크기**: AI 모델은 수 GB, Chrome도 100MB 이상입니다.
3. **보안**: 서드파티 바이너리를 저장소에 포함하면 무결성을 보장하기 어렵습니다.
4. **업데이트**: 외부 소프트웨어는 자체 업데이트 채널이 있습니다.

---

## 외부 구성요소 설치 방식

| 구성요소 | 설치 방식 |
|---------|---------|
| Google Chrome | `chrome-secure-install.sh --apply` (Google 공식 저장소) |
| Chromium | `chromium-fallback-install.sh --apply` (배포판 패키지) |
| 공식 Obsidian | `obsidian-official-install.sh --local FILE --apply` |
| llama.cpp | `lpha pack install ai-pack --apply` (소스 빌드) |
| GGUF 모델 | `python3 ai/model-manager.py model add FILE` |
| Tailscale | https://tailscale.com/download |
| Syncthing | 배포판 패키지 관리자 |

---

## 설치 안전 원칙

1. **사용자 동의**: 설치 전에 무엇을 설치하는지 설명합니다.
2. **공식 출처**: 가능한 경우 공식 저장소나 다운로드 URL을 사용합니다.
3. **해시/서명 검증**: 사용자 제공 파일은 SHA-256 해시 검증 구조를 제공합니다.
4. **Dry-run 기본**: 모든 설치 스크립트는 기본적으로 dry-run입니다.
5. **라이선스 안내**: 각 구성요소의 라이선스를 사용자에게 안내합니다.

---

## Third-party software keeps its own license.

이 저장소의 Apache-2.0 라이선스는 Scriptor OS / LPHA-SOS 자체 코드에만 적용됩니다.

| 소프트웨어 | 라이선스 | 확인 |
|-----------|---------|------|
| Google Chrome | Google Chrome EULA | https://www.google.com/intl/en/chrome/terms/ |
| Chromium | BSD 3-Clause 등 | https://chromium.googlesource.com/ |
| Obsidian | Obsidian EULA | https://obsidian.md/license |
| Brave | Mozilla Public License 2.0 | https://github.com/brave/brave-browser |
| llama.cpp | MIT | https://github.com/ggerganov/llama.cpp |
| Godot | MIT | https://godotengine.org/license |
| Tailscale | BSD 3-Clause 등 | https://github.com/tailscale/tailscale |
| Syncthing | MPL-2.0 | https://github.com/syncthing/syncthing |
| AI 모델 | 모델별 상이 | 각 모델 카드 참고 |

---

## CI 배포 정책

CI는 다음만 수행합니다:
- shellcheck (스크립트 문법 검사)
- Python 문법 검사
- 필수 파일 존재 확인
- smoke test
- 증거 스크립트 dry-run

ISO 빌드, 실제 패키지 설치는 CI에서 수행하지 않습니다.
