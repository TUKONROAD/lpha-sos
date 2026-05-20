# AppArmor 프로파일

## 경고

이 프로파일들은 **초안**입니다.
완성된 강제 정책이 아닙니다.
실제 적용 전에 각 배포판 환경에서 충분히 테스트하세요.

## 적용 방법 (Ubuntu/Debian)

```bash
# 프로파일 복사
sudo cp chrome.profile /etc/apparmor.d/google-chrome
sudo cp lpha-vaultd.profile /etc/apparmor.d/lpha-vaultd

# 프로파일 로드 (complain 모드: 위반 로그만, 차단 없음)
sudo apparmor_parser -C /etc/apparmor.d/google-chrome
sudo apparmor_parser -C /etc/apparmor.d/lpha-vaultd

# 로그 확인
sudo journalctl -f | grep apparmor

# 강제 모드 전환 (충분한 테스트 후)
sudo aa-enforce /etc/apparmor.d/google-chrome
```

## 테스트 방법

1. complain 모드로 프로파일 적용
2. 정상 작업 수행 (LPHA Vault Web 사용, 파일 읽기/쓰기)
3. `audit.log` 또는 `journalctl`에서 AppArmor 메시지 확인
4. 거부된 정상 작업이 있으면 프로파일 수정
5. 충분한 테스트 후 enforce 모드 전환

## 한계

- AppArmor는 프로세스 수준의 격리를 제공합니다.
- 잘못 설정하면 앱이 동작하지 않을 수 있습니다.
- 모든 위협을 차단하지는 않습니다.
