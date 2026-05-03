# Project Layout

Important paths:

- `_shared/instructions/` contains canonical instruction fragments.
- `_shared/skills/` contains shared Agent Skills.
- `_shared/prompts/` contains optional prompt templates.
- `_shared/claude-agents/` contains Claude Code subagent markdown files.
- `_global/` contains rendered global instruction files for home-directory links.
- `.agents/skills` exposes shared skills for Codex, Pi, OpenClaw, and compatible agents.
- `.claude/skills` exposes shared skills for Claude Code.
- `.pi/skills` exposes shared skills for Pi.
- `skills` exposes shared skills for OpenClaw workspace discovery.
- `projects/` contains user projects that inherit the root instructions.
- `scripts/` contains small shell scripts for rendering, linking, checking, and bootstrapping.

## Editing Policy

When changing this project:

- Keep scripts dependency-light and readable Bash.
- Prefer symlinks and generated markdown over custom runtime code.
- Make global/home-directory changes opt-in and reversible.
- Back up existing user files before replacing them with symlinks.
- Keep OpenClaw-facing symlink targets inside this workspace when possible.

