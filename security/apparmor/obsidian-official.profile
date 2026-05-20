# 공식 Obsidian 앱 AppArmor 프로파일 초안
# 경고: 이 프로파일은 초안입니다. Obsidian은 Electron 앱이므로 복잡한 권한이 필요합니다.

#include <tunables/global>

profile obsidian /home/*/.local/bin/obsidian.AppImage {
  #include <abstractions/base>
  #include <abstractions/nameservice>
  #include <abstractions/user-tmp>

  # Vault 접근
  owner @{HOME}/Vaults/ rw,
  owner @{HOME}/Vaults/** rw,

  # Obsidian 설정
  owner @{HOME}/.config/obsidian/ rw,
  owner @{HOME}/.config/obsidian/** rw,
  owner @{HOME}/.local/share/obsidian/ rw,
  owner @{HOME}/.local/share/obsidian/** rw,

  # Electron 필요 사항
  /proc/ r,
  /proc/*/status r,
  /sys/devices/ r,

  # 네트워크 (Obsidian은 업데이트 확인 등에 네트워크 사용)
  network inet stream,
  network inet6 stream,
}
