# LPHA-SOS AI 모듈

## 핵심 원칙

- AI 모델 파일은 저장소에 포함되지 않습니다.
- AI 서버는 부팅 시 자동으로 시작하지 않습니다.
- Cloud AI에 데이터를 자동으로 전송하지 않습니다.
- v0.1에서는 외부 API 호출이 없습니다.

## 파일 목록

| 파일 | 역할 |
|------|------|
| `lpha-ai` | AI 런타임 통합 CLI |
| `model-manager.py` | GGUF 모델 등록/목록/삭제 |
| `privacy-router.py` | 외부 전송 전 민감정보 검사 |
| `example-config.toml` | AI 설정 파일 예시 |

## 사용 방법

```bash
# AI 상태 확인
python3 lpha-ai status

# 모델 등록
python3 lpha-ai model add /path/to/model.gguf --name 모델이름

# 모델 목록
python3 lpha-ai model list

# AI 서버 시작 (v0.1 stub)
python3 lpha-ai start --model 모델이름

# Privacy Check
echo "텍스트" | python3 lpha-ai privacy-check
python3 lpha-ai privacy-check 파일.md
```

## 자세한 내용

- [docs/ai-runtime.md](../docs/ai-runtime.md)
- [docs/privacy-router.md](../docs/privacy-router.md)
