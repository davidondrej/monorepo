# Hermes Adapter

Hermes can read `AGENTS.md` as project context and `SOUL.md` as global identity context.

In this workspace:

- Use `AGENTS.md` for project instructions.
- Use `SOUL.md` for stable identity/persona only.
- Expose `_shared/skills` through `~/.agents/skills`.
- Configure Hermes external skills to include `~/.agents/skills`.

Do not create `.hermes.md` by default because it can take priority over `AGENTS.md`.

