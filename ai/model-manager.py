#!/usr/bin/env python3
"""
LPHA AI Model Manager — GGUF 모델 등록/목록/삭제 골격

v0.1: 모델 파일은 저장소에 포함하지 않습니다.
      AI 서버는 자동으로 시작하지 않습니다.
      외부 API 호출 없음.
"""

import argparse
import json
import os
import pathlib
import sys
import hashlib
from typing import Optional


MANAGER_VERSION = "0.1.0"
DEFAULT_MODEL_REGISTRY = os.path.expanduser("~/.config/lpha-sos/models.json")
DEFAULT_MODEL_DIR = os.path.expanduser("~/Models/GGUF")


def load_registry(registry_path: str) -> dict:
    path = pathlib.Path(registry_path)
    if not path.exists():
        return {"models": [], "version": MANAGER_VERSION}
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except (json.JSONDecodeError, PermissionError) as e:
        print(f"ERROR: 레지스트리 로드 실패: {e}", file=sys.stderr)
        return {"models": [], "version": MANAGER_VERSION}


def save_registry(registry_path: str, data: dict) -> None:
    path = pathlib.Path(registry_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        os.replace(tmp, path)
    except PermissionError as e:
        print(f"ERROR: 레지스트리 저장 실패: {e}", file=sys.stderr)
        sys.exit(1)


def compute_sha256(file_path: pathlib.Path, chunk_size: int = 65536) -> str:
    """파일의 SHA-256 해시를 계산합니다."""
    h = hashlib.sha256()
    try:
        with open(file_path, "rb") as f:
            while True:
                chunk = f.read(chunk_size)
                if not chunk:
                    break
                h.update(chunk)
    except PermissionError:
        return "permission-denied"
    return h.hexdigest()


def cmd_list(args, registry: dict) -> int:
    models = registry.get("models", [])
    if not models:
        print("등록된 모델이 없습니다.")
        print(f"모델을 추가하려면: lpha-ai model add /path/to/model.gguf")
        return 0

    print(f"{'이름':<30} {'크기':>12} {'상태':<10} 경로")
    print("-" * 80)
    for m in models:
        path = pathlib.Path(m.get("path", ""))
        exists = path.exists()
        size = m.get("size_bytes", 0)
        size_str = f"{size / 1024**3:.2f}GB" if size > 0 else "?"
        status = "존재" if exists else "파일없음"
        print(f"{m.get('name', '?'):<30} {size_str:>12} {status:<10} {m.get('path', '?')}")
    return 0


def cmd_add(args, registry: dict) -> int:
    model_path = pathlib.Path(args.path).expanduser().resolve()

    if not model_path.exists():
        print(f"ERROR: 모델 파일을 찾을 수 없습니다: {model_path}", file=sys.stderr)
        return 1

    if model_path.suffix.lower() not in (".gguf", ".ggml"):
        print(f"WARNING: 알 수 없는 확장자 '{model_path.suffix}'. GGUF/GGML 파일을 권장합니다.")

    name = args.name or model_path.stem
    models = registry.get("models", [])

    # 중복 체크
    for m in models:
        if m.get("name") == name:
            print(f"ERROR: 이미 '{name}' 이름의 모델이 등록되어 있습니다.", file=sys.stderr)
            print(f"  제거 후 다시 추가: lpha-ai model remove {name}")
            return 1

    size = model_path.stat().st_size
    print(f"모델 해시 계산 중... ({size / 1024**3:.2f}GB)")
    sha256 = compute_sha256(model_path)

    entry = {
        "name": name,
        "path": str(model_path),
        "size_bytes": size,
        "sha256": sha256,
        "format": model_path.suffix.lower().lstrip("."),
        "added": __import__("datetime").datetime.utcnow().isoformat() + "Z",
        "runtime_hint": "llama.cpp",
    }
    models.append(entry)
    registry["models"] = models
    save_registry(args.registry, registry)

    print(f"모델 등록 완료: {name}")
    print(f"  경로: {model_path}")
    print(f"  크기: {size / 1024**3:.2f}GB")
    print(f"  SHA-256: {sha256[:16]}...")
    print(f"")
    print(f"시작하려면: lpha-ai start --model {name}")
    return 0


def cmd_remove(args, registry: dict) -> int:
    name = args.name
    models = registry.get("models", [])
    before = len(models)
    models = [m for m in models if m.get("name") != name]
    if len(models) == before:
        print(f"ERROR: '{name}' 모델을 찾을 수 없습니다.", file=sys.stderr)
        return 1
    registry["models"] = models
    save_registry(args.registry, registry)
    print(f"모델 제거 완료: {name}")
    print("(모델 파일 자체는 삭제되지 않았습니다.)")
    return 0


def cmd_start(args, registry: dict) -> int:
    """로컬 AI 서버 시작 골격. 실제 실행은 llama.cpp 등 외부 런타임에 위임."""
    name = args.model
    models = registry.get("models", [])
    model_entry = next((m for m in models if m.get("name") == name), None)

    if model_entry is None:
        print(f"ERROR: '{name}' 모델이 등록되어 있지 않습니다.", file=sys.stderr)
        print(f"등록된 모델 목록: lpha-ai model list")
        return 1

    model_path = pathlib.Path(model_entry["path"])
    if not model_path.exists():
        print(f"ERROR: 모델 파일이 없습니다: {model_path}", file=sys.stderr)
        return 1

    host = getattr(args, "host", "127.0.0.1")
    port = getattr(args, "port", 8080)
    ctx = getattr(args, "ctx", 2048)
    threads = getattr(args, "threads", 4)

    print(f"[v0.1 stub] 로컬 AI 서버 시작 준비")
    print(f"  모델: {name}")
    print(f"  경로: {model_path}")
    print(f"  주소: http://{host}:{port}")
    print(f"  컨텍스트: {ctx} tokens")
    print(f"  스레드: {threads}")
    print()
    print("실제 실행을 위해서는 llama.cpp 서버가 필요합니다:")
    print(f"  llama-server -m '{model_path}' --host {host} --port {port} -c {ctx} -t {threads}")
    print()
    print("ai-pack 설치 후 실제 실행이 가능합니다:")
    print("  lpha pack install ai-pack --apply")
    print()
    print("AI 서버는 부팅 시 자동으로 시작하지 않습니다. 항상 수동으로 실행하세요.")
    return 0


def cmd_stop(args, registry: dict) -> int:
    print("[v0.1 stub] AI 서버 종료 명령")
    print("실제 서버 프로세스를 종료하려면 해당 프로세스를 직접 종료하세요.")
    return 0


def cmd_status(args, registry: dict) -> int:
    models = registry.get("models", [])
    print(f"LPHA AI Model Manager v{MANAGER_VERSION}")
    print(f"  등록된 모델: {len(models)}개")
    print(f"  레지스트리: {args.registry}")
    print()
    print("AI 서버 상태: [v0.1 stub — 실제 프로세스 확인 미구현]")
    print("AI 모델 파일은 저장소에 포함되지 않습니다.")
    print("모델은 사용자가 직접 제공하거나 다운로드해야 합니다.")
    return 0


def main():
    parser = argparse.ArgumentParser(
        description=f"LPHA AI Model Manager v{MANAGER_VERSION}"
    )
    parser.add_argument(
        "--registry",
        default=DEFAULT_MODEL_REGISTRY,
        help=f"모델 레지스트리 경로 (기본: {DEFAULT_MODEL_REGISTRY})",
    )

    sub = parser.add_subparsers(dest="command")

    sub.add_parser("status", help="현재 상태 표시")

    model_sub = sub.add_parser("model", help="모델 관리")
    model_cmd = model_sub.add_subparsers(dest="model_command")

    model_cmd.add_parser("list", help="등록된 모델 목록")

    add_p = model_cmd.add_parser("add", help="모델 등록")
    add_p.add_argument("path", help="모델 파일 경로 (.gguf)")
    add_p.add_argument("--name", help="모델 이름 (기본: 파일명)")

    rm_p = model_cmd.add_parser("remove", help="모델 제거")
    rm_p.add_argument("name", help="제거할 모델 이름")

    start_p = sub.add_parser("start", help="AI 서버 시작 [v0.1 stub]")
    start_p.add_argument("--model", required=True, help="사용할 모델 이름")
    start_p.add_argument("--host", default="127.0.0.1")
    start_p.add_argument("--port", type=int, default=8080)
    start_p.add_argument("--ctx", type=int, default=2048, help="컨텍스트 길이")
    start_p.add_argument("--threads", type=int, default=4)

    sub.add_parser("stop", help="AI 서버 종료 [v0.1 stub]")

    args = parser.parse_args()
    registry = load_registry(args.registry)

    if args.command == "status":
        return cmd_status(args, registry)
    elif args.command == "model":
        if args.model_command == "list":
            return cmd_list(args, registry)
        elif args.model_command == "add":
            return cmd_add(args, registry)
        elif args.model_command == "remove":
            return cmd_remove(args, registry)
        else:
            parser.print_help()
            return 1
    elif args.command == "start":
        return cmd_start(args, registry)
    elif args.command == "stop":
        return cmd_stop(args, registry)
    else:
        parser.print_help()
        return 0


if __name__ == "__main__":
    sys.exit(main())
