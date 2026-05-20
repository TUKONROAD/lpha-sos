# Chrome AppArmor 프로파일 초안
# 경고: 이 프로파일은 초안입니다. 완성된 프로파일은 Ubuntu의 기본 Chrome 프로파일을 참고하세요.
# 실제 적용 전에 반드시 complain 모드에서 테스트하세요.

#include <tunables/global>

profile google-chrome /opt/google/chrome/chrome {
  #include <abstractions/base>
  #include <abstractions/nameservice>
  #include <abstractions/user-tmp>

  # Chrome 전용 프로파일 디렉터리
  owner @{HOME}/.config/lpha-sos/chrome-capsule/ rw,
  owner @{HOME}/.config/lpha-sos/chrome-capsule/** rw,

  # lpha-vaultd 접근 허용 (로컬호스트)
  network inet stream,
  network inet6 stream,

  # 다운로드 폴더
  owner @{HOME}/다운로드/ rw,
  owner @{HOME}/다운로드/** rw,

  # Vault 전체 직접 접근 금지 (lpha-vaultd API를 통해서만)
  deny @{HOME}/Vaults/ rw,
  deny @{HOME}/Vaults/** rw,
}
