# Sandbox 한계 및 테스트 방법

## 경고

이 디렉터리의 wrapper 스크립트들은 **완전한 격리를 보장하지 않습니다.**

## 현재 구현 수준 (v0.1)

- `chrome-wrapper.sh`: 전용 user-data-dir + firejail (있는 경우)
- `obsidian-official-wrapper.sh`: Vault 경로와 함께 실행

## 한계

1. **완전한 격리 없음**: 커널 취약점 등 OS 수준 공격에는 무력합니다.
2. **firejail 선택**: firejail이 설치되지 않으면 기본 Chrome 플래그만 사용합니다.
3. **네트워크 격리 없음**: wrapper 자체에서 네트워크를 차단하지 않습니다 (nftables와 조합 필요).
4. **AppArmor는 별도**: AppArmor 프로파일은 `/security/apparmor/`에 있습니다.

## 더 강한 격리를 위해

1. **AppArmor**: `security/apparmor/` 프로파일 적용
2. **firejail 설치**: `sudo apt-get install firejail`
3. **nftables**: `security/nftables/lpha-base.nft` 적용

## 테스트 방법

```bash
# chrome-wrapper.sh 테스트
bash security/sandbox/chrome-wrapper.sh

# 별도 프로파일로 열렸는지 확인
# chrome://version 에서 Profile Path 확인
# ~/.config/lpha-sos/chrome-capsule 이어야 함

# AppArmor 상태 확인
sudo aa-status | grep lpha-vaultd
sudo aa-status | grep chrome
```
