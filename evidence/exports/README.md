# exports — 증거 내보내기 파일

이 디렉터리에는 git log, git bundle, 기타 내보내기 파일이 보관됩니다.

## 포함 가능한 파일

| 파일 | 내용 | 생성 명령 |
|------|------|---------|
| `git-log-fuller.txt` | 전체 커밋 이력 (상세) | `git log --pretty=fuller --date=iso` |
| `git-log-stat.txt` | 전체 커밋 이력 (변경 통계) | `git log --stat --date=iso` |
| `lpha-sos-YYYYMMDD.bundle` | Git bundle 전체 백업 | `git bundle create ... --all` |
| `tag-vX.X.X.txt` | 릴리스 태그 정보 | `git show vX.X.X` |
| `tags.txt` | 태그 목록 | `git tag -l -n9` |
| `repo-public-date.txt` | GitHub 공개일 기록 | 수동 작성 |
| `website-launch.txt` | 웹사이트 공개일 기록 | 수동 작성 |
| `wayback-urls.txt` | Wayback Machine URL | 수동 작성 |
| `timestamp-instructions.txt` | Timestamp 지시사항 | `scripts/create-timestamp-instructions.sh` |

```
exports/
└── copyright-docs/     # 저작권 등록용 문서 사본
    ├── README.md
    ├── OWNERSHIP.md
    ├── COPYRIGHT
    ├── AUTHORS.md
    ├── docs/
    └── legal/
```

## 생성 방법

```bash
# 전체 증거 패키지 생성
bash scripts/create-evidence-pack.sh --apply

# 저작권 등록용 문서 export만
bash scripts/create-copyright-export.sh --apply
```

## 보안 주의

이 디렉터리에 포함하지 마세요:
- API 키, 비밀키, 토큰
- 개인 이메일, 전화번호
- 비공개 계약서
- 비밀번호
