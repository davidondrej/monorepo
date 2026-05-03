# OpenClaw Adapter

OpenClaw is workspace-oriented and can read files such as `AGENTS.md`, `SOUL.md`, `TOOLS.md`, `USER.md`, `IDENTITY.md`, and `HEARTBEAT.md`.

In this workspace:

- Point OpenClaw's workspace to the Monorepo root.
- Keep workspace skill links resolving inside the workspace.
- Use `skills` and `.agents/skills` to expose `_shared/skills`.
- Keep credentials and sessions outside this repository.

Avoid linking OpenClaw workspace files to targets outside the workspace.

