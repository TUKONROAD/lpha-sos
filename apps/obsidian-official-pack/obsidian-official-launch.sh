#!/usr/bin/env bash
set -Eeuo pipefail

# obsidian-official-launch.sh — 공식 Obsidian 앱을 Vault와 함께 실행

# sandbox wrapper로 위임
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

exec bash "${REPO_ROOT}/security/sandbox/obsidian-official-wrapper.sh" "$@"
