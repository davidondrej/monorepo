#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

APPLY=0
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    --dry-run) APPLY=0 ;;
    -h|--help)
      printf 'Usage: scripts/bootstrap.sh [--dry-run|--apply]\n\n'
      printf 'Default is --dry-run. Use --apply to create global links under $HOME.\n'
      exit 0
      ;;
    *) die "unknown argument: $arg" ;;
  esac
done

ROOT="$(monorepo_root)"

if [ "$APPLY" = "1" ]; then
  "$ROOT/scripts/sync.sh"
else
  log "dry run: no files outside this repo will be changed"
fi

safe_link "$ROOT/_shared/skills" "$HOME/.agents/skills"
safe_link "$ROOT/_global/AGENTS.md" "$HOME/.codex/AGENTS.md"
safe_link "$ROOT/_global/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
safe_link "$ROOT/_shared/skills" "$HOME/.claude/skills"
safe_link "$ROOT/_shared/claude-agents" "$HOME/.claude/agents"
safe_link "$ROOT/_global/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"
safe_link "$ROOT/_global/PI_APPEND_SYSTEM.md" "$HOME/.pi/agent/APPEND_SYSTEM.md"
safe_link "$ROOT/_global/SOUL.md" "$HOME/.hermes/SOUL.md"

cat <<EOF

Manual checks still required:
- Hermes: add ~/.agents/skills to skills.external_dirs in ~/.hermes/config.yaml.
- OpenClaw: set agents.defaults.workspace to $ROOT in ~/.openclaw/openclaw.json.
- Codex: trust this project before relying on .codex/config.toml.

Run scripts/doctor.sh --global after applying global links.
EOF

