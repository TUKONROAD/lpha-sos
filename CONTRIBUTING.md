# LPHA-SOS 기여 가이드

LPHA-SOS에 기여해 주셔서 감사합니다.

## 기여 원칙

1. **보안 우선**: 보안에 영향을 주는 변경사항은 SECURITY.md를 먼저 읽으세요.
2. **허위 주장 금지**: "완성된 OS", "최고 보안" 같은 과장된 주장을 코드나 문서에 추가하지 마세요.
3. **로컬 우선**: 사용자 데이터를 외부로 보내는 기능은 신중하게 설계하세요.
4. **외부 바이너리 금지**: Chrome, Obsidian, AI 모델 등 외부 바이너리를 저장소에 추가하지 마세요.
5. **Dry-run 기본**: 위험한 작업 스크립트는 dry-run을 기본으로 하세요.

## 개발 환경

```bash
# 저장소 클론
git clone https://github.com/YOUR_USERNAME/lpha-sos.git
cd lpha-sos

# Python 문법 검사
python3 -m py_compile apps/lpha-vaultd/lpha-vaultd.py
python3 -m py_compile ai/model-manager.py
python3 -m py_compile ai/privacy-router.py

# shellcheck (설치된 경우)
shellcheck scripts/*.sh

# smoke test
bash tests/smoke.sh
```

## Pull Request 가이드

- PR 제목은 변경사항을 명확하게 설명해 주세요.
- 새 스크립트는 `#!/usr/bin/env bash` + `set -Eeuo pipefail`로 시작해야 합니다.
- Python 파일은 표준 라이브러리만 사용하는 것을 권장합니다 (외부 의존성 최소화).
- 문서 변경은 README.md와 관련 docs/*.md를 함께 업데이트해 주세요.

## 법적 고려사항

- Obsidian 앱 코드, UI, 로고, 브랜드를 복제하지 마세요.
- Chrome, Brave 등 외부 브라우저 바이너리를 포함하지 마세요.
- AI 모델 파일을 포함하지 마세요.
- 라이선스가 불분명한 코드를 추가하지 마세요.

## 이슈 신고

- 보안 취약점은 공개 이슈가 아닌 Security Advisories로 신고해 주세요.
- 버그 신고 시 재현 방법과 환경(OS, Python 버전 등)을 포함해 주세요.

## 라이선스

기여하신 코드는 프로젝트의 Apache-2.0 라이선스 하에 배포됩니다.
