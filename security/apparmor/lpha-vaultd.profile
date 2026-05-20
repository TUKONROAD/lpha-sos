# lpha-vaultd AppArmor 프로파일 초안
# 경고: 이 프로파일은 초안입니다. 테스트 후 사용하세요.

#include <tunables/global>

profile lpha-vaultd /usr/bin/python3 {
  #include <abstractions/base>
  #include <abstractions/python>
  #include <abstractions/nameservice>

  # lpha-vaultd 스크립트
  /home/*/lpha-sos/apps/lpha-vaultd/lpha-vaultd.py r,

  # Vault 디렉터리 접근
  owner @{HOME}/Vaults/ r,
  owner @{HOME}/Vaults/** rw,
  owner @{HOME}/Vaults/** rwk,

  # 임시 파일 (원자적 쓰기용)
  owner @{HOME}/Vaults/**/.lpha-tmp-* rw,

  # 설정 파일
  owner @{HOME}/.config/lpha-sos/ r,
  owner @{HOME}/.config/lpha-sos/** r,

  # 네트워크 (로컬호스트만)
  network inet stream,
  network inet6 stream,

  # 그 외 차단 (기본 deny)
  deny /etc/** rw,
  deny /root/** rw,
  deny network inet dgram,
}
