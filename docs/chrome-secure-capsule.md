# Chrome Secure Capsule

## 개요

**Chrome Secure Capsule은 Cloud AI, 웹앱, GitHub, LPHA Vault Web을 위한 기본 브라우저 환경입니다.**
**단, Chrome 바이너리는 GitHub 저장소나 ISO에 직접 포함하지 않고, 사용자 동의 후 공식 경로를 통해 설치합니다.**

---

## 보안 실행 모델

### 원칙

1. **Chrome은 root로 실행하지 않습니다.**
2. **별도 user-data-dir 사용**: 기본 Chrome 프로파일과 분리됩니다.
3. **Chrome Sync 기본 비활성화**: 계정 동기화 없음.
4. **비밀번호 저장 기본 비활성화**: 비밀번호 관리자 없음.
5. **자동완성 최소화**: 개인 데이터 수집 최소화.
6. **백그라운드 실행 비활성화**: 창을 닫으면 Chrome이 종료됩니다.
7. **확장 프로그램 allowlist 구조**: 기본적으로 모든 확장 차단.

### 관리 정책 (chrome-managed-policy.json)

`security/policies/chrome-managed-policy.json`으로 설정을 강제합니다:

- SyncDisabled: true
- BrowserSignin: 0 (로그인 비활성화)
- AutofillAddressEnabled: false
- PasswordManagerEnabled: false
- MetricsReportingEnabled: false
- BackgroundModeEnabled: false
- ExtensionInstallBlocklist: ["*"] (모든 확장 차단)

---

## 설치 방법

```bash
# dry-run (무엇을 할지 확인)
bash apps/chrome-secure-capsule/chrome-secure-install.sh

# 실제 설치 (사용자 동의 필요)
bash apps/chrome-secure-capsule/chrome-secure-install.sh --apply
```

또는:
```bash
python3 tools/lpha chrome install --apply
```

### Chrome 설치 실패 시: Chromium fallback

Chrome을 설치할 수 없거나 원하지 않는 경우:

```bash
bash apps/chrome-secure-capsule/chromium-fallback-install.sh --apply
```

Chromium은 Chrome의 오픈소스 버전입니다.
Google 독점 구성요소(Flash, 일부 코덱 등)가 없을 수 있습니다.

---

## 실행 방법

```bash
# Chrome Secure Capsule 실행
bash apps/chrome-secure-capsule/chrome-secure-launch.sh

# LPHA Vault Web으로 시작
bash apps/chrome-secure-capsule/chrome-secure-launch.sh http://127.0.0.1:47831

# 또는 sandbox wrapper
bash security/sandbox/chrome-wrapper.sh
```

---

## Vault와의 관계

Chrome Secure Capsule은 Vault에 직접 접근하지 않습니다.
Vault 접근은 lpha-vaultd(127.0.0.1:47831)를 통해서만 가능합니다.

LPHA Vault Web이 브라우저 탭에서 실행될 때:
- `http://127.0.0.1:47831`로 lpha-vaultd와 통신
- 이 통신은 로컬호스트 내에서만 발생

Cloud AI 탭에서:
- Cloud AI 서비스(Claude, ChatGPT 등)에 접근
- Vault 전체가 자동으로 전송되지 않음
- 사용자가 수동으로 복사-붙여넣기한 내용만 전달

---

## 알려진 한계

- Chrome은 여전히 Google의 소프트웨어입니다. 완전한 프라이버시를 원하면 Chromium을 사용하세요.
- 관리 정책은 Chrome의 모든 기능을 제어하지 못합니다.
- 악성 확장 프로그램을 설치하면 Vault 보호가 무력화될 수 있습니다.
- Chrome의 업데이트는 보안 정책을 변경할 수 있습니다.
