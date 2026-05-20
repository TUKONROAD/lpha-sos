# Chrome Secure Capsule

Chrome을 LPHA-SOS 보안 설정으로 설치하고 실행하는 스크립트.

Chrome 바이너리는 저장소에 포함하지 않습니다.
사용자 동의 후 공식 Google 저장소를 통해 설치합니다.

## 파일

- `chrome-secure-install.sh` — Chrome 설치 (dry-run 기본)
- `chrome-secure-launch.sh` — 보안 옵션으로 Chrome 실행
- `chromium-fallback-install.sh` — Chromium fallback

## 실행

```bash
# 설치 (dry-run)
bash chrome-secure-install.sh

# 실제 설치
bash chrome-secure-install.sh --apply

# 보안 실행
bash chrome-secure-launch.sh

# LPHA Vault Web으로 시작
bash chrome-secure-launch.sh http://127.0.0.1:47831

# Chromium fallback
bash chromium-fallback-install.sh --apply
```

자세한 내용: [docs/chrome-secure-capsule.md](../../docs/chrome-secure-capsule.md)
