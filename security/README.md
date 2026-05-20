# LPHA-SOS 보안 정책

## 경고

이 디렉터리의 파일들은 **초안 수준**입니다.
실전 보안 감사를 거치지 않았습니다.
직접 적용하기 전에 충분히 검토하세요.

## 구조

```
security/
├── nftables/
│   └── lpha-base.nft          # 기본 방화벽 ruleset (예시)
├── apparmor/
│   ├── README.md               # AppArmor 안내
│   ├── chrome.profile          # Chrome AppArmor 초안
│   ├── lpha-vaultd.profile     # lpha-vaultd AppArmor 초안
│   └── obsidian-official.profile
├── sandbox/
│   ├── README.md               # sandbox 한계 설명
│   ├── chrome-wrapper.sh       # Chrome sandbox wrapper
│   └── obsidian-official-wrapper.sh
└── policies/
    ├── chrome-managed-policy.json   # Chrome 관리 정책
    └── permissions.example.toml    # 권한 설정 예시
```

## nftables 적용 방법

**반드시 네트워크 환경에 맞게 수정 후 적용하세요.**

```bash
# 문법 검사 (dry-run)
sudo nft -c -f nftables/lpha-base.nft

# 현재 규칙 백업
sudo nft list ruleset > nft-backup-$(date +%Y%m%d).nft

# 적용 (주의!)
sudo nft -f nftables/lpha-base.nft
```

## AppArmor

AppArmor 프로파일은 초안이며 배포판에 따라 다르게 동작합니다.
Ubuntu 22.04에서 테스트 후 사용하세요.

자세한 내용: [SECURITY.md](../SECURITY.md)
