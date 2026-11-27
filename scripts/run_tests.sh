#!/bin/bash
# scripts/run_tests.sh — full local verification gate for rss2go (frontend + Go).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: ./scripts/run_tests.sh

Runs the full local quality gate:
  1. Frontend: bun install --frozen-lockfile, bun prune, bun run verify
  2. Backend:  go vet, go test -race, golangci-lint
EOF
  exit 0
fi

for cmd in go bun golangci-lint; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: required tool '$cmd' is not installed or not in PATH." >&2
    exit 1
  fi
done

echo "[1/4] Verifying frontend..."
(
  cd "$REPO_ROOT/frontend"
  bun install --frozen-lockfile
  bun prune
  bun run verify
)

echo "[2/4] Running go vet..."
go vet ./...

echo "[3/4] Running go test -race..."
go test -race ./...

echo "[4/4] Running golangci-lint..."
golangci-lint run ./...

echo "All rss2go checks passed."
