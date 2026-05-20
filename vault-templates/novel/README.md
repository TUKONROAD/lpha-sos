# Novel Vault 템플릿

소설 작성을 위한 Markdown Vault 템플릿입니다.

## 폴더 구조

| 폴더 | 용도 |
|------|------|
| `00_Inbox/` | 빠른 메모, 아이디어 수집 |
| `01_Ideas/` | 아이디어 발전 |
| `02_Worldbuilding/` | 세계관 설정 |
| `03_Characters/` | 인물 설정 |
| `04_Plot/` | 플롯 구조, 타임라인 |
| `05_Scenes/` | 장면 초고 |
| `06_Drafts/` | 챕터 초고 |
| `07_Revision/` | 수정 작업 |
| `08_Research/` | 리서치 노트 |
| `09_AI_Assist/` | AI 보조 작업 기록 |
| `10_Backups/` | 중요 버전 백업 |
| `99_Publish/` | 최종 원고 |
| `Templates/` | 템플릿 파일들 |

## 사용 방법

1. 이 폴더를 `~/Vaults/Novel/`로 복사:
   ```bash
   lpha vault init --apply
   ```

2. LPHA Vault Web에서 열기:
   ```bash
   python3 apps/lpha-vaultd/lpha-vaultd.py
   # http://127.0.0.1:47831 접속
   ```

3. Templates/에서 원하는 템플릿을 복사해서 사용

## Obsidian 호환성

이 Vault는 공식 Obsidian 앱과 호환됩니다.
Obsidian에서 이 폴더를 `Open folder as vault`로 열 수 있습니다.
