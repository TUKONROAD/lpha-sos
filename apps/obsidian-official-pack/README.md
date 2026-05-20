# 공식 Obsidian 앱 선택 설치 Pack

공식 Obsidian 앱을 LPHA-SOS와 함께 사용하기 위한 선택 설치 구조.

## 중요

- Obsidian 바이너리는 저장소에 포함하지 않습니다.
- LPHA-SOS는 Obsidian 코드, UI, 로고를 복제하지 않습니다.
- 이 Pack은 공식 Obsidian 앱의 선택 설치를 안내합니다.

## 파일

- `obsidian-official-install.sh` — 공식 Obsidian 설치 (해시 검증 포함)
- `obsidian-official-launch.sh` — Vault와 함께 Obsidian 실행

## 실행

```bash
# 설치 안내
bash obsidian-official-install.sh

# 로컬 파일로 설치 (해시 검증)
bash obsidian-official-install.sh \
  --local=Obsidian-1.x.x.AppImage \
  --expected-hash=HASH \
  --apply

# Vault와 함께 실행
bash obsidian-official-launch.sh
```

자세한 내용: [docs/obsidian-official-install.md](../../docs/obsidian-official-install.md)
