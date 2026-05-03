#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

APPLY=0
GLOBAL=0
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    --dry-run) APPLY=0 ;;
    --global) GLOBAL=1 ;;
    -h|--help)
      printf 'Usage: scripts/unlink.sh [--dry-run|--apply] [--global]\n'
      exit 0
      ;;
    *) die "unknown argument: $arg" ;;
  esac
done

ROOT="$(monorepo_root)"

remove_link_if_inside_root "$ROOT/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/.agents/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/.claude/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/.claude/agents" "$ROOT"
remove_link_if_inside_root "$ROOT/.pi/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/.pi/prompts" "$ROOT"
remove_link_if_inside_root "$ROOT/projects/example-project/.agents/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/projects/example-project/.claude/skills" "$ROOT"
remove_link_if_inside_root "$ROOT/projects/example-project/.claude/agents" "$ROOT"

if [ "$GLOBAL" = "1" ]; then
  remove_link_if_inside_root "$HOME/.agents/skills" "$ROOT"
  remove_link_if_inside_root "$HOME/.codex/AGENTS.md" "$ROOT"
  remove_link_if_inside_root "$HOME/.claude/CLAUDE.md" "$ROOT"
  remove_link_if_inside_root "$HOME/.claude/skills" "$ROOT"
  remove_link_if_inside_root "$HOME/.claude/agents" "$ROOT"
  remove_link_if_inside_root "$HOME/.pi/agent/AGENTS.md" "$ROOT"
  remove_link_if_inside_root "$HOME/.pi/agent/APPEND_SYSTEM.md" "$ROOT"
  remove_link_if_inside_root "$HOME/.hermes/SOUL.md" "$ROOT"
fi

