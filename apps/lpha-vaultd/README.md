# lpha-vaultd — 로컬 Vault HTTP 서비스

Python 표준 라이브러리만 사용합니다. 외부 의존성 없음.

## 실행

```bash
# 기본 실행
python3 lpha-vaultd.py

# Vault 경로 지정
python3 lpha-vaultd.py --vault ~/Vaults/MyNovel

# 포트 변경
python3 lpha-vaultd.py --port 47831
```

## 보안 원칙

- root 실행 거부
- 기본 127.0.0.1 바인딩
- Vault 외부 접근 차단
- path traversal 방어
- symlink escape 방어
- 원자적 파일 쓰기
- 위험한 파일 확장자 실행 차단

## API 엔드포인트

| 메서드 | 경로 | 설명 |
|--------|------|------|
| GET | /api/status | 서버 상태 |
| GET | /api/files | 파일 목록 |
| GET | /api/file?path=... | 파일 읽기 |
| POST | /api/file?path=... | 파일 쓰기 |
| DELETE | /api/file?path=... | 파일 삭제 |
| GET | /api/search?q=... | 검색 |
| GET | /api/backlinks?path=... | 백링크 계산 |
| POST | /api/privacy-check | 민감정보 검사 |
