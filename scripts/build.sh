#!/bin/bash
# scripts/build.sh — build the Svelte frontend and rss2go Go binary.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

usage() {
  cat <<'EOF'
Usage: ./scripts/build.sh [option] [extra go build args...]

Options:
  --skip-ui    Skip rebuilding frontend/ (requires internal/server/ui/dist to exist)
  -h, --help   Show this help message
EOF
}

SKIP_UI=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --skip-ui)
      SKIP_UI=1
      shift
      ;;
    *)
      break
      ;;
  esac
done

for cmd in go bun; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: required tool '$cmd' is not installed or not in PATH." >&2
    exit 1
  fi
done

if [[ "$SKIP_UI" -eq 0 ]]; then
  echo "Building frontend..."
  (
    cd "$REPO_ROOT/frontend"
    if [[ ! -d node_modules ]]; then
      bun install --frozen-lockfile
    fi
    bun run build
  )
fi

echo "Building rss2go..."
exec go build -o "$REPO_ROOT/rss2go" "$@" ./cmd/rss2go
