# Agent Support

This file describes the intended compatibility surface.
Agent behavior changes over time, so verify against each agent's current docs before publishing a release.

## Codex

Codex uses `AGENTS.md` as the native project instruction file.

Monorepo exposes:

- `AGENTS.md`
- nested project `AGENTS.md` files
- `.agents/skills`
- optional `~/.codex/AGENTS.md` through `scripts/bootstrap.sh --apply`

## Claude Code

Claude Code uses `CLAUDE.md` and `.claude/` project directories.

Monorepo exposes:

- generated `CLAUDE.md`
- `.claude/skills`
- `.claude/agents`
- optional `~/.claude/CLAUDE.md`
- optional `~/.claude/skills`
- optional `~/.claude/agents`

## Pi

Pi can use `AGENTS.md`, `CLAUDE.md`, `.pi/APPEND_SYSTEM.md`, and skill directories.

Monorepo exposes:

- `AGENTS.md`
- `.pi/APPEND_SYSTEM.md`
- `.pi/skills`
- `.agents/skills`
- optional `~/.pi/agent/AGENTS.md`

## Hermes

Hermes can use `AGENTS.md` for project context and `SOUL.md` for identity-style context.

Monorepo exposes:

- `AGENTS.md`
- `SOUL.md`
- optional `~/.hermes/SOUL.md`
- optional `~/.agents/skills`

Add `~/.agents/skills` to Hermes external skill directories.

## OpenClaw

OpenClaw is workspace-oriented.

Monorepo exposes:

- `AGENTS.md`
- `SOUL.md`
- `TOOLS.md`
- `USER.md`
- `IDENTITY.md`
- `HEARTBEAT.md`
- `skills`
- `.agents/skills`

Set OpenClaw's workspace to the Monorepo root instead of copying files into another workspace.

## Compatibility Rule

Prefer native discovery paths.
Avoid transforming agent-specific config unless the user explicitly opts in.

