# LPHA-SOS 개인정보 보호 원칙

## 핵심 원칙

### 1. 로컬 우선 (Local First)
사용자의 글, 노트, 아이디어, 소설, AI 작업 기록은 기본적으로 `~/Vaults/` 로컬 디렉터리에만 저장됩니다.
자동 클라우드 동기화가 없습니다. 데이터는 사용자가 명시적으로 이동시키기 전까지 로컬에만 있습니다.

### 2. 명시적 동의 (Explicit Consent)
외부로 데이터를 전송하려면 사용자의 명시적인 행동이 필요합니다.
자동으로 외부에 전송되는 것은 없습니다.

### 3. 선택적 공개 (Selective Disclosure)
Cloud AI를 사용할 때 전체 Vault를 전송하지 않습니다.
사용자가 선택한 텍스트만, Privacy Router를 거쳐, 수동으로 붙여넣는 방식입니다.

### 4. 최소 수집 (Data Minimization)
LPHA-SOS는 사용자 행동 데이터, 분석 데이터, 텔레메트리를 수집하지 않습니다.

### 5. 투명성 (Transparency)
어떤 데이터가 어디로 가는지 사용자가 항상 알 수 있어야 합니다.

---

## 데이터 흐름

### 로컬에만 있는 것
- `~/Vaults/` 아래의 모든 Markdown 파일
- lpha-vaultd 서버 로그 (로컬)
- AI 모델 파일
- Chrome 보안 프로파일 데이터 (`~/.config/lpha-sos/chrome-capsule/`)
- Privacy Router 검사 로그

### 사용자가 명시적으로 이동시키는 것
- Cloud AI에 붙여넣는 선택된 텍스트
- Git 원격 저장소로 push하는 내용
- Syncthing으로 동기화하는 내용
- Taildrop으로 전송하는 파일

### 자동으로 외부에 전송되지 않는 것
- Vault 전체 내용
- 작업 기록
- 사용자 행동 데이터

---

## Cloud AI 사용 원칙

Cloud AI(Claude, ChatGPT 등)를 사용할 때의 원칙:

1. **선택 텍스트만**: 사용자가 선택한 텍스트만 처리합니다.
2. **Privacy Router 통과**: 외부 전송 전에 민감정보 검사를 거칩니다.
3. **수동 전달**: Privacy Check 후 사용자가 직접 복사-붙여넣기합니다.
4. **로그 기록**: 어떤 텍스트가 외부로 나갔는지 로컬에 기록합니다 (v0.2 계획).
5. **Vault 전체 전송 없음**: 전체 Vault를 자동으로 Cloud AI에 전송하는 기능은 없습니다.

---

## API 키 보안

API 키, 비밀번호, 토큰을 절대 파일에 평문으로 저장하지 마세요:

- **올바른 방법**: 환경변수, 별도 secrets vault
- **잘못된 방법**: `config.toml`에 `api_key = "sk-..."` 직접 작성

Privacy Router는 API 키 유사 패턴을 탐지합니다.
`.gitignore`에 `*.env`, `secrets.toml` 등이 포함되어 있습니다.

---

## Obsidian Sync / 클라우드 동기화

공식 Obsidian Sync나 다른 클라우드 동기화 서비스를 사용하면:
- Vault 내용이 해당 서비스의 서버에 저장됩니다.
- 이는 LPHA-SOS의 로컬 우선 원칙과 충돌합니다.
- 사용 여부와 그 위험은 사용자의 책임입니다.

권장: Syncthing over Tailscale (기기 간 직접 동기화, 중앙 서버 없음)

---

## 텔레메트리

LPHA-SOS 자체 코드는 어떠한 텔레메트리도 수집하지 않습니다.

단, 다음 외부 소프트웨어는 자체적인 데이터 수집이 있을 수 있습니다:
- Google Chrome: Chrome의 개인정보 정책 적용
- 공식 Obsidian 앱: Obsidian의 개인정보 정책 적용
- llama.cpp 런타임: MIT 라이선스, 텔레메트리 없음 (확인 필요)
- Tailscale: Tailscale의 개인정보 정책 적용

Chrome Secure Capsule의 관리 정책으로 Chrome의 일부 데이터 수집을 제한합니다.
