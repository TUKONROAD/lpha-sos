# LPHA-SOS AI 런타임 설계

## 핵심 원칙

1. **로컬 AI는 수동 실행**: AI 서버는 부팅 시 자동으로 시작하지 않습니다.
2. **AI 모델 미포함**: GGUF 모델 등 AI 모델 파일은 저장소에 포함하지 않습니다.
3. **Cloud AI 자동 전송 없음**: 전체 Vault를 자동으로 Cloud AI에 전송하지 않습니다.
4. **Privacy First**: Cloud AI 전송 전에 Privacy Router를 거칩니다.

---

## 로컬 AI

### 아키텍처

```
사용자 → (수동) → llama.cpp 서버 → GGUF 모델
                        ↑
              model-manager.py로 등록된 모델
```

### 설정 방법

1. **ai-pack 설치**:
   ```bash
   lpha pack install ai-pack --apply
   ```

2. **GGUF 모델 준비** (사용자가 별도로):
   - Hugging Face 등에서 GGUF 형식 모델 다운로드
   - 예: Llama-3.2-3B-Instruct-Q4_K_M.gguf

3. **모델 등록**:
   ```bash
   python3 ai/model-manager.py model add /path/to/model.gguf --name llama3-3b
   ```

4. **AI 서버 수동 시작**:
   ```bash
   python3 ai/model-manager.py start --model llama3-3b
   # 실제 실행은 llama.cpp 서버로 위임됨 (v0.1 stub)
   ```

5. **LPHA Vault Web에서 연결**:
   - "Local AI" 버튼으로 연결 상태 확인

### 지원 런타임 (v0.1 계획)

- **llama.cpp**: `llama-server` (추천)
- 연결 포트: 기본 8080 (127.0.0.1)
- API: OpenAI-compatible `/v1/chat/completions`

### v0.1 한계

- 실제 llama.cpp 연동은 v0.1 stub 수준입니다.
- 실제 AI 추론은 llama.cpp를 직접 설치하고 실행해야 합니다.

---

## Cloud AI

### 아키텍처

```
사용자 선택 텍스트
    ↓
Privacy Router (민감정보 검사)
    ↓ (사용자 승인)
사용자가 복사 (Ctrl+C)
    ↓
Chrome Secure Capsule
    ↓
Cloud AI 서비스 (Claude, ChatGPT 등)
```

### 원칙

- **자동 전송 없음**: Cloud AI API를 자동으로 호출하지 않습니다.
- **선택적 전달**: 사용자가 선택한 텍스트만 전달합니다.
- **수동 붙여넣기**: 사용자가 직접 복사-붙여넣기합니다.
- **Vault 전체 전송 없음**: 전체 Vault를 Cloud AI에 보내는 기능이 없습니다.

### 사용 방법

1. LPHA Vault Web에서 텍스트 선택
2. "Privacy Check" 버튼으로 민감정보 확인
3. 민감정보 제거/마스킹
4. 텍스트 복사 (Ctrl+C)
5. Chrome에서 Cloud AI 서비스 열기
6. 붙여넣기 (Ctrl+V)
7. AI 응답을 Vault로 수동 복사

---

## 모델 관리

### 등록 가능한 형식
- `.gguf` (llama.cpp 기본)
- `.ggml` (구 형식)

### model-manager.py 명령

```bash
# 상태 확인
python3 ai/model-manager.py status

# 모델 목록
python3 ai/model-manager.py model list

# 모델 등록
python3 ai/model-manager.py model add /path/to/model.gguf --name 모델이름

# 모델 제거 (파일은 삭제 안 됨)
python3 ai/model-manager.py model remove 모델이름

# 서버 시작 (v0.1 stub)
python3 ai/model-manager.py start --model 모델이름
```

### 레지스트리 위치

`~/.config/lpha-sos/models.json`

---

## AI 모델 보안 주의사항

- **신뢰할 수 있는 출처**: Hugging Face 공식 모델, 검증된 GGUF 파일만 사용하세요.
- **해시 확인**: 모델 등록 시 SHA-256 해시가 자동으로 기록됩니다.
- **격리**: AI 서버는 127.0.0.1에서만 실행합니다.
- **수동 시작**: 필요할 때만 AI 서버를 시작하고, 사용 후 종료하세요.
- **모델 파일**: `.gitignore`에 `*.gguf` 포함 (저장소에 업로드 금지).

---

## 권장 경량 모델 (참고)

> 이 목록은 정보 제공 목적이며, LPHA-SOS가 이 모델들을 보증하지 않습니다.
> 모델 사용 전 해당 모델의 라이선스를 확인하세요.

| 모델 | 크기 (Q4) | 8GB RAM에서 | 용도 |
|------|----------|------------|------|
| Llama-3.2-3B-Q4_K_M | ~2GB | 가능 | 일반 보조 |
| Mistral-7B-Q4_K_M | ~4GB | 가능 (타이트) | 일반 보조 |
| Phi-3-mini-Q4_K_M | ~2GB | 가능 | 경량, 영어 |

한국어 지원 모델은 별도로 검색하세요 (예: EEVE, SOLAR 등).
