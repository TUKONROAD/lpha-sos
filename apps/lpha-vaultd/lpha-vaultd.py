#!/usr/bin/env python3
"""
lpha-vaultd — LPHA-SOS 로컬 Vault HTTP 서비스

Python 표준 라이브러리만 사용합니다.
root 실행을 거부합니다.
127.0.0.1 기본 바인딩, Vault 외부 접근 차단, path traversal 방어.

기본 포트: 47831
기본 Vault: ~/Vaults/Novel
"""

import argparse
import http.server
import json
import mimetypes
import os
import pathlib
import re
import shutil
import sys
import tempfile
import urllib.parse
from typing import Optional


LPHA_VERSION = "0.1.0"
DEFAULT_PORT = 47831
DEFAULT_HOST = "127.0.0.1"
DEFAULT_VAULT = os.path.expanduser("~/Vaults/Novel")
STATIC_DIR = pathlib.Path(__file__).parent.parent / "lpha-vault-web"

ALLOWED_EXTENSIONS = {
    ".md", ".txt", ".json", ".toml", ".yaml", ".yml",
    ".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp",
    ".pdf",
}

DANGEROUS_EXTENSIONS = {
    ".sh", ".bash", ".exe", ".bat", ".cmd", ".py",
    ".rb", ".pl", ".php", ".js", ".ts",
}


def check_not_root() -> None:
    if os.geteuid() == 0:
        print("ERROR: lpha-vaultd를 root로 실행하지 마세요.", file=sys.stderr)
        print("보안 원칙: 최소 권한 실행을 유지해야 합니다.", file=sys.stderr)
        sys.exit(1)


def resolve_vault_path(vault_root: pathlib.Path, rel_path: str) -> Optional[pathlib.Path]:
    """
    rel_path를 vault_root 기준으로 안전하게 해석합니다.
    path traversal, symlink escape를 차단합니다.
    """
    if not rel_path:
        return vault_root

    # URL 디코딩
    rel_path = urllib.parse.unquote(rel_path)

    # null byte 차단
    if "\x00" in rel_path:
        return None

    # 절대 경로 직접 사용 차단
    if rel_path.startswith("/"):
        rel_path = rel_path.lstrip("/")

    candidate = (vault_root / rel_path).resolve()

    # symlink를 따라간 뒤에도 vault_root 안에 있는지 확인
    try:
        vault_resolved = vault_root.resolve()
        candidate.relative_to(vault_resolved)
    except ValueError:
        return None

    return candidate


def atomic_write(path: pathlib.Path, content: bytes) -> None:
    """원자적 파일 쓰기: 임시 파일에 쓰고 rename."""
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_path = tempfile.mkstemp(dir=path.parent, prefix=".lpha-tmp-")
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(content)
        os.replace(tmp_path, path)
    except Exception:
        try:
            os.unlink(tmp_path)
        except OSError:
            pass
        raise


def list_files_recursive(vault_root: pathlib.Path) -> list:
    result = []
    try:
        for p in sorted(vault_root.rglob("*")):
            if p.name.startswith("."):
                continue
            rel = str(p.relative_to(vault_root))
            entry = {
                "path": rel,
                "name": p.name,
                "is_dir": p.is_dir(),
                "size": p.stat().st_size if p.is_file() else 0,
                "modified": p.stat().st_mtime if p.is_file() else 0,
            }
            result.append(entry)
    except PermissionError:
        pass
    return result


def compute_backlinks(vault_root: pathlib.Path, target_path: str) -> list:
    """target_path를 [[링크]]로 참조하는 파일 목록을 반환합니다."""
    target_name = pathlib.Path(target_path).stem
    pattern = re.compile(r"\[\[" + re.escape(target_name) + r"(\|[^\]]+)?\]\]")
    backlinks = []
    for p in sorted(vault_root.rglob("*.md")):
        if p.name.startswith("."):
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
            if pattern.search(text):
                backlinks.append(str(p.relative_to(vault_root)))
        except (PermissionError, OSError):
            pass
    return backlinks


def search_files(vault_root: pathlib.Path, query: str) -> list:
    """파일명과 Markdown 본문에서 query를 검색합니다."""
    query_lower = query.lower()
    results = []
    for p in sorted(vault_root.rglob("*")):
        if p.name.startswith(".") or not p.is_file():
            continue
        rel = str(p.relative_to(vault_root))
        matched_name = query_lower in p.name.lower()
        matched_content = False
        excerpt = ""
        if p.suffix == ".md":
            try:
                text = p.read_text(encoding="utf-8", errors="replace")
                if query_lower in text.lower():
                    matched_content = True
                    idx = text.lower().find(query_lower)
                    start = max(0, idx - 60)
                    end = min(len(text), idx + 120)
                    excerpt = text[start:end].replace("\n", " ")
            except (PermissionError, OSError):
                pass
        if matched_name or matched_content:
            results.append({
                "path": rel,
                "name": p.name,
                "matched_name": matched_name,
                "matched_content": matched_content,
                "excerpt": excerpt,
            })
    return results[:50]  # 최대 50개


def run_privacy_check(text: str) -> dict:
    """로컬 민감정보 패턴 검사 (외부 API 호출 없음)."""
    findings = []

    patterns = [
        ("email", r"\b[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b"),
        ("phone_kr", r"\b0\d{1,2}[-\s]?\d{3,4}[-\s]?\d{4}\b"),
        ("phone_intl", r"\+\d{1,3}[-\s]?\d{2,4}[-\s]?\d{3,4}[-\s]?\d{4}\b"),
        ("rrn", r"\b\d{6}[-\s]?\d{7}\b"),
        ("api_key", r"\b(?:sk|pk|api|token|key|secret|bearer)[-_]?[A-Za-z0-9]{20,}\b"),
        ("hex_token", r"\b[0-9a-fA-F]{32,}\b"),
        ("jwt", r"\beyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\b"),
        ("env_var_secret", r"\b(?:PASSWORD|SECRET|API_KEY|TOKEN|PRIVATE_KEY)\s*=\s*\S+"),
    ]

    for label, pat in patterns:
        matches = re.findall(pat, text, re.IGNORECASE)
        if matches:
            findings.append({
                "type": label,
                "count": len(matches),
                "samples": [m if isinstance(m, str) else m[0] for m in matches[:3]],
            })

    return {
        "safe": len(findings) == 0,
        "findings": findings,
        "message": (
            "민감정보가 감지되지 않았습니다." if not findings
            else f"{len(findings)}종류의 민감정보 패턴이 감지되었습니다. 외부 전송 전에 검토하세요."
        ),
        "warning": "이 검사는 완전하지 않습니다. 자동 전송 전에 반드시 직접 확인하세요.",
    }


class LPHAVaultHandler(http.server.BaseHTTPRequestHandler):

    vault_root: pathlib.Path = pathlib.Path(DEFAULT_VAULT)

    def log_message(self, format, *args):
        # 기본 로그를 stderr로
        pass

    def send_json(self, data: dict, status: int = 200) -> None:
        body = json.dumps(data, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "http://127.0.0.1:47831")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def send_error_json(self, message: str, status: int = 400) -> None:
        self.send_json({"error": message}, status)

    def send_static(self, file_path: pathlib.Path) -> None:
        if not file_path.is_file():
            self.send_error_json("Not found", 404)
            return
        mime, _ = mimetypes.guess_type(str(file_path))
        mime = mime or "application/octet-stream"
        data = file_path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(data)

    def parse_path(self):
        parsed = urllib.parse.urlparse(self.path)
        path = parsed.path
        params = urllib.parse.parse_qs(parsed.query)
        return path, params

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "http://127.0.0.1:47831")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, DELETE, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        path, params = self.parse_path()

        # Static files
        if path == "/" or path == "/index.html":
            static_index = STATIC_DIR / "index.html"
            if static_index.is_file():
                self.send_static(static_index)
            else:
                self.send_json({"message": "LPHA Vault Web UI not found. Place index.html in apps/lpha-vault-web/"})
            return

        if not path.startswith("/api/"):
            # Try to serve static file
            static_file = STATIC_DIR / path.lstrip("/")
            if static_file.is_file():
                # Security: only serve from static dir
                try:
                    static_file.resolve().relative_to(STATIC_DIR.resolve())
                    self.send_static(static_file)
                except ValueError:
                    self.send_error_json("Forbidden", 403)
            else:
                self.send_error_json("Not found", 404)
            return

        # API routes
        if path == "/api/status":
            self.handle_status()
        elif path == "/api/files":
            self.handle_list_files()
        elif path == "/api/file":
            self.handle_get_file(params)
        elif path == "/api/search":
            self.handle_search(params)
        elif path == "/api/backlinks":
            self.handle_backlinks(params)
        else:
            self.send_error_json("Unknown API endpoint", 404)

    def do_POST(self):
        path, params = self.parse_path()
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length) if length > 0 else b""

        if path == "/api/file":
            self.handle_write_file(params, body)
        elif path == "/api/privacy-check":
            self.handle_privacy_check(body)
        else:
            self.send_error_json("Unknown API endpoint", 404)

    def do_DELETE(self):
        path, params = self.parse_path()
        if path == "/api/file":
            self.handle_delete_file(params)
        else:
            self.send_error_json("Unknown API endpoint", 404)

    def handle_status(self):
        self.send_json({
            "status": "ok",
            "version": LPHA_VERSION,
            "vault": str(self.vault_root),
            "vault_exists": self.vault_root.is_dir(),
            "host": DEFAULT_HOST,
            "port": DEFAULT_PORT,
        })

    def handle_list_files(self):
        files = list_files_recursive(self.vault_root)
        self.send_json({"files": files, "vault": str(self.vault_root)})

    def handle_get_file(self, params):
        rel = params.get("path", [""])[0]
        if not rel:
            self.send_error_json("path parameter required")
            return
        target = resolve_vault_path(self.vault_root, rel)
        if target is None:
            self.send_error_json("Invalid path", 403)
            return
        if not target.exists():
            self.send_error_json("File not found", 404)
            return
        if target.is_dir():
            self.send_error_json("Path is a directory", 400)
            return
        if target.suffix.lower() in DANGEROUS_EXTENSIONS:
            self.send_error_json("File type not allowed", 403)
            return
        try:
            content = target.read_text(encoding="utf-8", errors="replace")
            self.send_json({
                "path": rel,
                "content": content,
                "name": target.name,
                "size": target.stat().st_size,
                "modified": target.stat().st_mtime,
            })
        except PermissionError:
            self.send_error_json("Permission denied", 403)

    def handle_write_file(self, params, body):
        rel = params.get("path", [""])[0]
        if not rel:
            # body가 JSON일 수 있음
            try:
                data = json.loads(body)
                rel = data.get("path", "")
                content = data.get("content", "")
            except (json.JSONDecodeError, UnicodeDecodeError):
                self.send_error_json("path parameter required")
                return
        else:
            try:
                content = body.decode("utf-8")
            except UnicodeDecodeError:
                self.send_error_json("Invalid UTF-8 content")
                return

        if not rel:
            self.send_error_json("path required")
            return

        # 확장자 검사
        ext = pathlib.Path(rel).suffix.lower()
        if ext in DANGEROUS_EXTENSIONS:
            self.send_error_json("File type not allowed", 403)
            return

        target = resolve_vault_path(self.vault_root, rel)
        if target is None:
            self.send_error_json("Invalid path", 403)
            return

        try:
            atomic_write(target, content.encode("utf-8"))
            self.send_json({"status": "ok", "path": rel})
        except PermissionError:
            self.send_error_json("Permission denied", 403)
        except OSError as e:
            self.send_error_json(f"Write error: {e}", 500)

    def handle_delete_file(self, params):
        rel = params.get("path", [""])[0]
        if not rel:
            self.send_error_json("path parameter required")
            return
        target = resolve_vault_path(self.vault_root, rel)
        if target is None:
            self.send_error_json("Invalid path", 403)
            return
        if not target.exists():
            self.send_error_json("File not found", 404)
            return
        if target.is_dir():
            self.send_error_json("Cannot delete directory via API", 400)
            return
        try:
            target.unlink()
            self.send_json({"status": "ok", "path": rel})
        except PermissionError:
            self.send_error_json("Permission denied", 403)

    def handle_search(self, params):
        query = params.get("q", [""])[0]
        if not query:
            self.send_error_json("q parameter required")
            return
        results = search_files(self.vault_root, query)
        self.send_json({"query": query, "results": results, "count": len(results)})

    def handle_backlinks(self, params):
        rel = params.get("path", [""])[0]
        if not rel:
            self.send_error_json("path parameter required")
            return
        target = resolve_vault_path(self.vault_root, rel)
        if target is None:
            self.send_error_json("Invalid path", 403)
            return
        backlinks = compute_backlinks(self.vault_root, rel)
        self.send_json({"path": rel, "backlinks": backlinks, "count": len(backlinks)})

    def handle_privacy_check(self, body):
        try:
            data = json.loads(body)
            text = data.get("text", "")
        except (json.JSONDecodeError, UnicodeDecodeError):
            try:
                text = body.decode("utf-8", errors="replace")
            except Exception:
                self.send_error_json("Invalid body")
                return

        if not text:
            self.send_error_json("text required")
            return

        result = run_privacy_check(text)
        self.send_json(result)


def main():
    check_not_root()

    parser = argparse.ArgumentParser(
        description="lpha-vaultd — LPHA-SOS 로컬 Vault HTTP 서비스 (v{})".format(LPHA_VERSION)
    )
    parser.add_argument("--vault", default=DEFAULT_VAULT, help="Vault 경로 (기본: ~/Vaults/Novel)")
    parser.add_argument("--host", default=DEFAULT_HOST, help="바인딩 호스트 (기본: 127.0.0.1)")
    parser.add_argument("--port", type=int, default=DEFAULT_PORT, help="포트 (기본: 47831)")
    parser.add_argument("--allow-lan", action="store_true", help="LAN 바인딩 허용 (보안 위험)")
    parser.add_argument("--allow-tailscale", action="store_true", help="Tailscale 인터페이스 바인딩 허용")
    args = parser.parse_args()

    host = args.host
    if host not in ("127.0.0.1", "localhost", "::1"):
        if not (args.allow_lan or args.allow_tailscale):
            print(
                f"ERROR: 외부 호스트 '{host}' 바인딩은 --allow-lan 또는 --allow-tailscale 플래그가 필요합니다.",
                file=sys.stderr,
            )
            print("보안 원칙: lpha-vaultd는 기본적으로 127.0.0.1에만 바인딩합니다.", file=sys.stderr)
            sys.exit(1)
        print(f"WARNING: 외부 호스트 '{host}'에 바인딩합니다. Vault가 네트워크에 노출됩니다.", file=sys.stderr)

    vault_root = pathlib.Path(args.vault).expanduser().resolve()

    # Vault 디렉터리 생성 및 권한 설정
    if not vault_root.exists():
        print(f"Vault 디렉터리를 생성합니다: {vault_root}")
        vault_root.mkdir(parents=True, exist_ok=True)

    try:
        os.chmod(vault_root, 0o700)
    except OSError as e:
        print(f"WARNING: Vault 디렉터리 권한 설정 실패: {e}", file=sys.stderr)

    LPHAVaultHandler.vault_root = vault_root

    print(f"lpha-vaultd v{LPHA_VERSION} 시작")
    print(f"  Vault: {vault_root}")
    print(f"  주소:  http://{host}:{args.port}")
    print(f"  LPHA Vault Web: http://{host}:{args.port}/")
    print("  종료: Ctrl+C")

    server = http.server.HTTPServer((host, args.port), LPHAVaultHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nlpha-vaultd 종료.")
        server.server_close()


if __name__ == "__main__":
    main()
