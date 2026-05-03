# Claude Code Adapter

Claude Code reads `CLAUDE.md` and `.claude/` project files.

In this workspace:

- `CLAUDE.md` is generated from the same canonical fragments as `AGENTS.md`.
- `.claude/skills` points to `_shared/skills`.
- `.claude/agents` points to `_shared/claude-agents`.
- Project-specific Claude notes may live in a project-level `CLAUDE.md`.

When instructions conflict, prefer the nearest project instruction and preserve user edits.

