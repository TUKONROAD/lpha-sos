# 공식 Obsidian 앱 선택 설치

## 원칙

1. **바이너리 미포함**: 공식 Obsidian 앱 파일을 저장소에 포함하지 않습니다.
2. **선택 설치**: 사용자가 원할 때만 설치합니다.
3. **Vault 공유**: 공식 Obsidian 앱과 LPHA Vault Web이 같은 `~/Vaults/Novel`을 공유할 수 있습니다.
4. **브랜드 분리**: LPHA-SOS는 Obsidian 코드, UI, 로고를 복제하지 않습니다.

---

## 라이선스 주의사항

공식 Obsidian 앱은 독자적인 라이선스를 따릅니다:

- **개인 사용**: 무료
- **상업적 사용**: 유료 라이선스 필요 (확인 필요)
- **공식 라이선스**: https://obsidian.md/license

LPHA-SOS는 Obsidian 앱의 라이선스 조건에 대해 책임지지 않습니다.
설치 전에 Obsidian의 공식 라이선스를 직접 확인하세요.

---

## 설치 방법

### 방법 1: LPHA Pack 사용 (안내만 제공)

```bash
lpha pack install obsidian-official-pack --apply
```

이 명령은 실제 설치 방법을 안내합니다.

### 방법 2: 직접 설치 스크립트

1. Obsidian 공식 사이트에서 Linux 파일 다운로드:
   - AppImage 또는 .deb 형식
   - https://obsidian.md/download
   - 또는 GitHub Releases: https://github.com/obsidianmd/obsidian-releases/releases

2. 해시 확인 (GitHub Releases에서 SHA-256 해시 확인):

3. 설치 스크립트 실행:
   ```bash
   # AppImage (해시 검증 포함, 권장)
   bash apps/obsidian-official-pack/obsidian-official-install.sh \
     --local=Obsidian-1.x.x.AppImage \
     --expected-hash=SHA256HASHHERE \
     --apply
   
   # 해시 없이 (비권장)
   bash apps/obsidian-official-pack/obsidian-official-install.sh \
     --local=Obsidian-1.x.x.AppImage \
     --allow-unverified \
     --apply
   ```

---

## Vault 공유 설정

공식 Obsidian 앱과 LPHA Vault Web이 같은 Vault를 공유하는 방법:

1. Obsidian 실행
2. `Open folder as vault` 선택
3. `~/Vaults/Novel` 폴더 선택

이제 공식 Obsidian 앱과 LPHA Vault Web이 같은 `.md` 파일에 접근할 수 있습니다.

---

## 주의사항

- **동시 편집 주의**: 두 앱에서 같은 파일을 동시에 편집하면 충돌이 발생할 수 있습니다.
- **Obsidian Sync 주의**: Obsidian Sync를 활성화하면 Vault 내용이 Obsidian 서버에 업로드됩니다. LPHA-SOS의 로컬 우선 원칙과 충돌합니다.
- **커뮤니티 플러그인 주의**: 신뢰할 수 없는 플러그인은 보안 위험이 있습니다.
- **Git 백업**: 두 앱을 함께 사용할 때 Git 백업을 더 자주 실행하세요.

---

## sandbox wrapper

```bash
bash security/sandbox/obsidian-official-wrapper.sh
```

Obsidian을 Vault 경로와 함께 실행합니다 (firejail이 있으면 더 강한 격리).
