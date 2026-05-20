# 동기화 설계: Tailscale, Syncthing, Git

## 개요

LPHA-SOS는 **공개 인터넷 노출 없이** 기기 간 동기화를 지원하는 방향으로 설계합니다.

---

## 구성요소별 역할

### Tailscale — 네트워크 연결 계층

**역할**: 기기 간 안전한 사설 네트워크 (VPN) 구성  
**동기화 직접 수행**: ❌ (Tailscale은 동기화 도구가 아닌 네트워크 레이어)

Tailscale은 다음을 제공합니다:
- 기기 간 암호화된 P2P 연결 (WireGuard 기반)
- 공개 인터넷 없이 기기 간 통신
- 동적 IP 없이 고정 Tailscale IP 사용

설치: https://tailscale.com/download  
LPHA-SOS는 Tailscale 바이너리를 포함하지 않습니다.

**기본 설정**:
- Tailscale은 사용자가 명시적으로 활성화해야 합니다.
- lpha-vaultd의 Tailscale 노출은 `--allow-tailscale` 플래그로만 가능합니다.
- Tailscale Funnel (공개 인터넷 노출): **기본 금지**

---

### Syncthing over Tailscale — 실제 폴더 동기화 (권장)

**역할**: Vault 폴더를 기기 간 직접 동기화  
**사용 시점**: 여러 기기에서 같은 Vault를 실시간 또는 자동 동기화할 때

**장점**:
- 중앙 서버 없음 (P2P)
- 기기 간 직접 동기화
- Tailscale 네트워크 위에서 실행하면 공개 인터넷 노출 없음
- 충돌 파일 자동 생성 (`.sync-conflict-*` 형식)
- 오픈소스 (MPL-2.0)

**설정 방법** (개요):
```bash
# Syncthing 설치
sudo apt-get install syncthing

# Syncthing 시작
syncthing

# Syncthing Web UI: http://127.0.0.1:8384

# Vault 폴더 추가: ~/Vaults/Novel
# 다른 기기의 Tailscale IP로 피어 추가
# 예: 100.x.x.x (Tailscale IP)
```

**충돌 처리**:
- Syncthing은 충돌 시 `.sync-conflict-YYYYMMDD-HHMMSS-DEVICEID.md` 파일을 생성합니다.
- Git 백업과 함께 사용하면 버전 복원이 가능합니다.
- 충돌 파일은 수동으로 검토 후 병합하세요.

LPHA-SOS는 Syncthing 바이너리를 포함하지 않습니다.

---

### Git over Tailscale — 버전 관리 및 백업

**역할**: Vault의 버전 관리 + 원격 백업  
**사용 시점**: 변경 이력 보존, 롤백, 원격 백업

**장점**:
- 강력한 버전 관리
- 특정 시점으로 복원 가능
- Tailscale 네트워크의 개인 Git 서버에 Push 가능

**기본 워크플로우**:
```bash
cd ~/Vaults/Novel

# 초기화 (한 번만)
git init
git add -A
git commit -m "Initial vault"

# 작업 후 백업
git add -A
git commit -m "Vault backup $(date +%Y-%m-%d)"

# 원격 서버로 Push (Tailscale 기기)
git remote add backup git@100.x.x.x:~/vault-backup.git
git push backup main
```

**주의**: GitHub 같은 공개 원격 저장소에 Vault를 Push하면 내용이 공개됩니다.  
개인 Git 서버 또는 암호화된 저장소를 사용하세요.

---

### Taildrop — 단발성 파일 전송 (선택)

**역할**: 기기 간 단발성 파일 전달  
**사용 시점**: 특정 파일을 다른 기기에 빠르게 전송할 때

**특징**:
- Tailscale 내에서 파일 전송
- 폴더 동기화 기능 없음
- 일회성 파일 전달에 적합

**주의**: alpha/experimental 기능일 수 있습니다. Tailscale 공식 문서를 확인하세요.

---

### Taildrive — 원격 파일시스템 접근 (선택, 실험적)

**역할**: Tailscale 네트워크의 다른 기기 파일시스템에 마운트  
**상태**: alpha/experimental 기능

**주의사항**:
- 실험적 기능이므로 안정성이 보장되지 않습니다.
- 중요한 데이터에는 Syncthing + Git 조합을 권장합니다.
- 사용 전 Tailscale 공식 문서에서 현재 상태를 확인하세요.

---

## 권장 설정 조합

| 시나리오 | 권장 구성 |
|---------|---------|
| 1개 기기, 로컬 백업만 | Git (로컬) |
| 2개 기기, 실시간 동기화 | Syncthing over Tailscale |
| 2개 기기, 버전 관리 중심 | Git over Tailscale |
| 3개 이상 기기 | Syncthing + Git (둘 다) |

---

## 공개 인터넷 노출 금지

다음은 기본적으로 금지입니다:
- lpha-vaultd를 0.0.0.0으로 바인딩 (허용 플래그 없이)
- Tailscale Funnel (공개 인터넷 노출)
- Vault 폴더를 공개 웹에 직접 노출

공개 노출이 필요한 경우에는 별도의 보안 검토가 필요합니다.
