# Research Notes

The original research brief is preserved in `origin.md`.
The longer working analysis is preserved in `IDEA.md`.

The project implementation follows these conclusions:

- `AGENTS.md` is the shared instruction baseline.
- `CLAUDE.md` is generated as a Claude Code adapter.
- `SKILL.md` folders are the shared reusable capability layer.
- `SOUL.md` is identity/persona context, not project policy.
- Global links are useful but must be opt-in.
- OpenClaw-facing workspace links should resolve inside the workspace.
- Pi should use `APPEND_SYSTEM.md` by default, not `SYSTEM.md`.
- No daemon is needed for same-filesystem synchronization.

Before publishing a release, re-check the current docs for each supported agent and update `docs/agent-support.md` if discovery paths have changed.

