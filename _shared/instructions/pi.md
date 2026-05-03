# Pi Adapter

Pi can read `AGENTS.md`, `CLAUDE.md`, `.pi/APPEND_SYSTEM.md`, and skill directories.

In this workspace:

- Use `AGENTS.md` for durable project instructions.
- Use `.pi/APPEND_SYSTEM.md` for a small Pi-specific note.
- Do not create `.pi/SYSTEM.md` by default.
- `.pi/skills` points to `_shared/skills`.
- `_global/AGENTS.md` can be linked to `~/.pi/agent/AGENTS.md`.

Prefer appending to Pi's system prompt over replacing it.

