# Codex Adapter

Codex uses `AGENTS.md` as its native project instruction file.

In this workspace:

- Root instructions live in `AGENTS.md`.
- Nested projects may add their own `AGENTS.md`.
- `.agents/skills` points to `_shared/skills`.
- `_global/AGENTS.md` can be linked to `$CODEX_HOME/AGENTS.md`.

Do not create `AGENTS.override.md` by default.

