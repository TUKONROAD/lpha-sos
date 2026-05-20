# LPHA Vault Web

브라우저 기반 로컬 Markdown 편집 환경.
외부 프레임워크 없음. 순수 HTML/CSS/JavaScript.

## 실행 방법

1. lpha-vaultd 실행:
   ```bash
   python3 ../lpha-vaultd/lpha-vaultd.py
   ```

2. Chrome에서 `http://127.0.0.1:47831` 열기

## 파일 구조

- `index.html` — 메인 HTML
- `app.js` — 앱 로직 (API 통신, 에디터, 미리보기 등)
- `style.css` — 스타일시트 (다크 테마)

## 법적 고지

LPHA Vault Web은 공식 Obsidian 앱을 복제한 것이 아닙니다.
LPHA Vault Web은 Obsidian-compatible Markdown Vault 구조를 지원하는
독립적으로 구현된 브라우저 기반 Markdown 편집 환경입니다.

자세한 내용: [docs/obsidian-compatibility.md](../../docs/obsidian-compatibility.md)
