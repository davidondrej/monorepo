#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=scripts/lib.sh
. "$SCRIPT_DIR/lib.sh"

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ] || [ "$#" -ne 1 ]; then
  printf 'Usage: scripts/new-project.sh <project-name>\n'
  exit 0
fi

NAME="$1"
case "$NAME" in
  *[!A-Za-z0-9._-]*|'') die "project name must use letters, numbers, dot, underscore, or dash" ;;
esac

ROOT="$(monorepo_root)"
PROJECT_DIR="$ROOT/projects/$NAME"

[ -e "$PROJECT_DIR" ] && die "already exists: projects/$NAME"

mkdir -p "$PROJECT_DIR/.agents" "$PROJECT_DIR/.claude"

cat > "$PROJECT_DIR/AGENTS.md" <<EOF
# $NAME Instructions

This project inherits the root Monorepo instructions.

Add only project-specific rules here:
- purpose
- local commands
- ownership boundaries
- deployment notes
EOF

cat > "$PROJECT_DIR/CLAUDE.md" <<EOF
# $NAME Claude Instructions

Read AGENTS.md in this folder first.

Claude-specific notes can live here if this project needs them.
EOF

(cd "$PROJECT_DIR/.agents" && ln -s "../../../_shared/skills" skills)
(cd "$PROJECT_DIR/.claude" && ln -s "../../../_shared/skills" skills)
(cd "$PROJECT_DIR/.claude" && ln -s "../../../_shared/claude-agents" agents)

log "created projects/$NAME"

