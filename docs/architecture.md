# Architecture

Monorepo has three layers.

## 1. Canonical Files

Canonical content lives in:

```text
_shared/instructions/
_shared/skills/
_shared/prompts/
_shared/claude-agents/
```

Users edit these files directly.

## 2. Rendered Adapters

`scripts/render.sh` generates files that agents expect:

```text
AGENTS.md
CLAUDE.md
SOUL.md
TOOLS.md
USER.md
IDENTITY.md
HEARTBEAT.md
.pi/APPEND_SYSTEM.md
_global/*.md
```

Generated files have a header and should not be hand-edited.

## 3. Symlink Exposure

`scripts/link.sh` creates local workspace links:

```text
skills -> _shared/skills
.agents/skills -> ../_shared/skills
.claude/skills -> ../_shared/skills
.claude/agents -> ../_shared/claude-agents
.pi/skills -> ../_shared/skills
.pi/prompts -> ../_shared/prompts
```

`scripts/bootstrap.sh --apply` creates optional home-directory links.

## Why Not A Daemon

On one VPS filesystem, there is nothing to continuously sync.
Generated files and symlinks are enough.

Cross-device sync belongs to Git or an existing file-sync tool.

## Generated Versus Linked

Instructions are generated because agent-specific adapters sometimes need slightly different wording.

Skills are linked because the `SKILL.md` format is already shared across the supported agents.

