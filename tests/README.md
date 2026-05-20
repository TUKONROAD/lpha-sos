# LPHA-SOS 테스트

## smoke test 실행

```bash
# 저장소 루트에서
bash tests/smoke.sh

# 또는
bash scripts/smoke-test.sh
```

## 테스트 내용

1. **필수 파일 존재 확인**: 핵심 파일들이 생성되었는지 확인
2. **Python 문법 검사**: py_compile로 문법 오류 확인
3. **shellcheck**: 스크립트 문법 검사 (설치된 경우)
4. **lpha CLI 실행**: `lpha doctor`, `lpha pack list` 등
5. **privacy-router.py**: 안전한/민감한 텍스트 검사
6. **model-manager.py**: status 명령 실행
7. **Vault 템플릿 파일**: 필수 템플릿 존재 확인

## CI

`.github/workflows/ci.yml`에서 자동으로 실행됩니다.

Push 또는 PR 시:
- Python 문법 검사
- shellcheck
- 필수 파일 확인
- lpha CLI 테스트
- privacy-router 테스트
- smoke test
