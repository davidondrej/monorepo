#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

ROOT="$(monorepo_root)"

"$ROOT/scripts/render.sh"
"$ROOT/scripts/link.sh"
"$ROOT/scripts/doctor.sh"

if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$ROOT" status --short
else
  warn "not a git repository yet"
fi

