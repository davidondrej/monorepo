#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

APPLY=1
for arg in "$@"; do
  case "$arg" in
    --dry-run) APPLY=0 ;;
    --apply) APPLY=1 ;;
    -h|--help)
      printf 'Usage: scripts/link.sh [--dry-run|--apply]\n'
      exit 0
      ;;
    *) die "unknown argument: $arg" ;;
  esac
done

ROOT="$(monorepo_root)"

safe_link "_shared/skills" "$ROOT/skills"
safe_link "../_shared/skills" "$ROOT/.agents/skills"
safe_link "../_shared/skills" "$ROOT/.claude/skills"
safe_link "../_shared/claude-agents" "$ROOT/.claude/agents"
safe_link "../_shared/skills" "$ROOT/.pi/skills"
safe_link "../_shared/prompts" "$ROOT/.pi/prompts"

safe_link "../../../_shared/skills" "$ROOT/projects/example-project/.agents/skills"
safe_link "../../../_shared/skills" "$ROOT/projects/example-project/.claude/skills"
safe_link "../../../_shared/claude-agents" "$ROOT/projects/example-project/.claude/agents"

