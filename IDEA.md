# Idea

This markdown file is intentionally exempt from the 300 LOC limit. The workspace line-count rule applies to non-markdown files, so this document can hold the full idea and research context in one place.

# Main finding

The clean design is **not** “one mega system prompt for every agent.”

The clean design is:

**Monorepo = one canonical workspace + thin compatibility adapters for each agent.**

The two shared primitives are:

**`AGENTS.md` for durable project instructions.** Codex, Pi, Hermes, and OpenClaw all explicitly understand or load `AGENTS.md`-style context. Claude Code’s equivalent is `CLAUDE.md`, so Monorepo should render or symlink a Claude-specific view from the same canonical source. Codex loads `AGENTS.md` from global and project scopes, walking from repo root to the current working directory. Hermes prioritizes project context files including `AGENTS.md`. Pi loads `AGENTS.md` or `CLAUDE.md` from global, parent, and current directories. OpenClaw injects workspace files including `AGENTS.md` on the first turn. ([OpenAI Developers][1])

**`SKILL.md` for reusable capabilities.** Claude Code, Codex, Pi, Hermes, and OpenClaw all support Agent-Skills-style folders where each skill is a directory containing a `SKILL.md`, usually with `name` and `description` metadata and optional scripts/assets/references. The key difference is not the skill format. The key difference is **where each agent scans for skills**. ([Claude][2])

So the project should be extremely simple:

```text
canonical instructions
        ↓
agent-specific instruction files

canonical skills
        ↓
agent-specific skill directories

one VPS filesystem
        ↓
many agents reading the same workspace
```

The hard part is not code. The hard part is respecting each agent’s discovery rules without creating a fragile abstraction layer.

---

# Important distinction: “system prompt” means different things here

When people say “system prompt” for coding agents, they often mix together four different layers:

1. The vendor or agent’s hidden/internal system prompt.
2. User-level global instructions.
3. Project-level context files like `AGENTS.md` or `CLAUDE.md`.
4. On-demand skill files like `SKILL.md`.

Monorepo should **not** try to replace the hidden internal prompts. That would be brittle and agent-hostile.

Instead, Monorepo should manage the files each agent already expects:

```text
AGENTS.md
CLAUDE.md
SOUL.md
TOOLS.md
USER.md
IDENTITY.md
SYSTEM.md / APPEND_SYSTEM.md
SKILL.md folders
settings/config files
```

That makes the project useful immediately, while staying minimal.

---

# Agent-by-agent analysis

## 1. Hermes Agent

Hermes has a clean project-context model.

Its home directory is `~/.hermes/`, containing things like `config.yaml`, `.env`, `auth.json`, `SOUL.md`, memories, skills, cron, sessions, and logs. Hermes config precedence is CLI arguments first, then `~/.hermes/config.yaml`, then `~/.hermes/.env`, then built-in defaults. ([Hermes Agent][3])

For project instructions, Hermes supports several context file names:

```text
.hermes.md
HERMES.md
AGENTS.md
CLAUDE.md
SOUL.md
.cursorrules
.cursor/rules/*.mdc
```

But only one project context type is loaded per session, with this priority:

```text
.hermes.md
AGENTS.md
CLAUDE.md
.cursorrules
```

`SOUL.md` is separate global identity/personality context loaded from `HERMES_HOME`, not just another project instruction file. ([Hermes Agent][4])

The important part for Monorepo is that Hermes treats `AGENTS.md` as primary project context. At session start, Hermes loads the `AGENTS.md` from the working directory into the prompt. During the session, when the agent touches files in subdirectories, Hermes can progressively discover context files in those directories and inject relevant subdirectory hints. ([Hermes Agent][4])

Hermes also supports skills. Its primary skill source is:

```text
~/.hermes/skills/
```

Hermes skill folders use this shape:

```text
~/.hermes/skills/<category>/<skill>/SKILL.md
~/.hermes/skills/<category>/<skill>/references/
~/.hermes/skills/<category>/<skill>/templates/
~/.hermes/skills/<category>/<skill>/scripts/
~/.hermes/skills/<category>/<skill>/assets/
```

Hermes can also scan external skill directories via `~/.hermes/config.yaml`, for example `~/.agents/skills`. External skills are treated as read-only, appear in the skill index, and can be used through skill commands and prompts. ([Hermes Agent][5])

Hermes also has platform gating for skills, so a skill can be hidden if it is incompatible with the current platform. Skill-specific config can live in `config.yaml` under `skills.config` and is injected when the skill loads. ([Hermes Agent][5])

### What this means for Monorepo

Hermes is easy to support.

Monorepo should:

```text
~/monorepo/AGENTS.md
~/monorepo/projects/<name>/AGENTS.md
~/monorepo/_shared/skills/<skill>/SKILL.md
```

Then configure Hermes with:

```yaml
skills:
  external_dirs:
    - ~/.agents/skills
```

And link:

```text
~/.agents/skills -> ~/monorepo/_shared/skills
```

Optionally also link:

```text
~/.hermes/SOUL.md -> ~/monorepo/_global/SOUL.md
```

The main design rule is this:

**Do not create `.hermes.md` by default.**

If Monorepo creates `.hermes.md`, Hermes will prefer it over `AGENTS.md`, which defeats the goal of one canonical shared context file. Use `AGENTS.md` as the default, and only create `.hermes.md` when the user explicitly wants Hermes-only behavior.

---

## 2. OpenClaw

OpenClaw is more opinionated than the others because it owns the full prompt-building pipeline.

OpenClaw explicitly says it builds an OpenClaw-owned system prompt for every agent run rather than using Pi’s default coding-agent prompt. Provider plugins can contribute prompt sections, prefixes, or suffixes. ([OpenClaw][6])

Its prompt has a fixed section structure, including tooling, execution bias, safety, skills, self-update, workspace, documentation, workspace files, sandbox, date/time, reply tags, heartbeats, runtime, and reasoning. It also supports prompt modes such as full, minimal, and none; minimal mode is used for sub-agents and omits sections like skills, memory recall, and self-update while keeping core safety/workspace/tooling sections. ([OpenClaw][6])

OpenClaw’s central concept is the **workspace**. Its default workspace is usually:

```text
~/.openclaw/workspace
```

OpenClaw expects editable workspace files like:

```text
AGENTS.md
SOUL.md
TOOLS.md
BOOTSTRAP.md
IDENTITY.md
USER.md
HEARTBEAT.md
MEMORY.md
memory/YYYY-MM-DD.md
skills/
canvas/
```

On the first turn, OpenClaw injects workspace files such as `AGENTS.md`, `SOUL.md`, `TOOLS.md`, `BOOTSTRAP.md`, `IDENTITY.md`, and `USER.md` directly into the prompt, with trimming/truncation for large files. ([OpenClaw][7])

OpenClaw’s config lives outside the workspace:

```text
~/.openclaw/openclaw.json
```

Its sessions and private state also live under `~/.openclaw`, not inside the workspace. The docs explicitly warn not to commit auth, credentials, sessions, or managed state. ([OpenClaw][8])

OpenClaw skills are Agent-Skills-compatible. Its skill sources, in priority order, include:

```text
<workspace>/skills
<workspace>/.agents/skills
~/.agents/skills
~/.openclaw/skills
bundled skills
extra configured dirs
```

OpenClaw requires `name` and `description` in `SKILL.md`. It also supports agent-specific metadata, platform gating, environment requirements, command requirements, and config requirements. ([GitHub][9])

There is one important symlink caveat: when OpenClaw seeds sandbox workspaces, it copies only regular in-workspace files and ignores symlink or hardlink aliases that resolve outside the source workspace. ([OpenClaw][8])

### What this means for Monorepo

OpenClaw should either use Monorepo itself as the workspace:

```text
agents.defaults.workspace = ~/monorepo
```

Or use a dedicated workspace inside it:

```text
~/monorepo/workspaces/openclaw-main
```

The simplest default should be:

```text
~/monorepo = OpenClaw workspace
```

That lets OpenClaw read:

```text
~/monorepo/AGENTS.md
~/monorepo/SOUL.md
~/monorepo/TOOLS.md
~/monorepo/USER.md
~/monorepo/IDENTITY.md
~/monorepo/skills/
```

But because of the sandbox symlink caveat, Monorepo should keep symlink targets **inside the workspace**.

Good:

```text
~/monorepo/skills -> ~/monorepo/_shared/skills
~/monorepo/.agents/skills -> ~/monorepo/_shared/skills
```

Risky for OpenClaw sandbox seeding:

```text
~/monorepo/skills -> ~/.agents/skills
~/.agents/skills -> ~/somewhere/outside/monorepo
```

The cleanest OpenClaw-compatible design is:

```text
~/monorepo/_shared/skills/
~/monorepo/skills -> _shared/skills
~/monorepo/.agents/skills -> ../_shared/skills
~/.agents/skills -> ~/monorepo/_shared/skills
```

This way, the project-level skill links resolve inside the workspace, while the global `~/.agents/skills` link still works for Codex, Pi, Hermes, and OpenClaw.

OpenClaw also imports or migrates from older configs, including `SOUL.md`, memories, skills, command allowlists, messaging settings, API keys, TTS assets, and workspace `AGENTS.md`. That confirms its workspace files are first-class context, not random documentation. ([GitHub][10])

---

## 3. Claude Code

Claude Code has a different structure.

The key directory is:

```text
~/.claude/
```

And per-project config usually lives in:

```text
.claude/
```

Claude Code reads instructions, settings, skills, subagents, and memory from project scope or from `~/.claude`. Project files can be committed, while home files are personal. The docs say most users edit `CLAUDE.md` and `settings.json`. ([Claude][11])

Claude Code’s main project instruction file is:

```text
CLAUDE.md
```

It can exist globally:

```text
~/.claude/CLAUDE.md
```

Or in the project:

```text
CLAUDE.md
.claude/CLAUDE.md
CLAUDE.local.md
```

Claude settings can exist at multiple scopes:

```text
~/.claude/settings.json
.claude/settings.json
.claude/settings.local.json
```

The precedence is managed policy, CLI arguments, local project settings, project settings, then user settings. ([Claude][12])

Claude Code skills live here:

```text
~/.claude/skills/<skill>/SKILL.md
.claude/skills/<skill>/SKILL.md
```

Claude uses skill names/descriptions at session start and loads the full skill body only when relevant or directly invoked. It follows the Agent Skills open standard and adds Claude-specific invocation behavior and dynamic context. ([Claude][2])

Claude also supports subagents as markdown files with YAML frontmatter. They can live in managed policy, CLI-provided agent config, project `.claude/agents/`, user `~/.claude/agents/`, or plugins. The subagent body is effectively the subagent’s system prompt. ([Claude][13])

### What this means for Monorepo

Claude Code is the one agent where `AGENTS.md` is not the native project instruction file.

So Monorepo should generate or link:

```text
~/monorepo/CLAUDE.md
```

from the same canonical source as:

```text
~/monorepo/AGENTS.md
```

For skills:

```text
~/monorepo/.claude/skills -> ../_shared/skills
~/.claude/skills -> ~/monorepo/_shared/skills
```

For Claude subagents:

```text
~/monorepo/_shared/claude-agents/
~/monorepo/.claude/agents -> ../_shared/claude-agents
~/.claude/agents -> ~/monorepo/_shared/claude-agents
```

The key design choice is this:

**`AGENTS.md` should be canonical. `CLAUDE.md` should be an adapter.**

That adapter can be a symlink if the content is identical, or a generated file if Claude needs slightly different wording.

A generated file is safer than a symlink because Claude-specific instructions can live in a Claude-only section without polluting Codex, Pi, Hermes, or OpenClaw.

Example:

```text
_shared/instructions/base.md
        ↓
AGENTS.md

_shared/instructions/base.md
_shared/instructions/claude.md
        ↓
CLAUDE.md
```

---

## 4. Codex

Codex is probably the easiest agent to support because `AGENTS.md` is its native project instruction mechanism.

Codex discovers instructions in two scopes:

Global:

```text
$CODEX_HOME/AGENTS.md
$CODEX_HOME/AGENTS.override.md
```

where `$CODEX_HOME` defaults to:

```text
~/.codex
```

Project:

```text
AGENTS.md
AGENTS.override.md
```

Codex walks from the repository root or Git root down to the current working directory and concatenates relevant instructions from root to leaf. Closer files override higher-level guidance when they conflict. It also supports fallback filenames through `project_doc_fallback_filenames`, and a default max project-doc size of 32 KiB. ([OpenAI Developers][1])

Codex user config lives here:

```text
~/.codex/config.toml
```

Project config can live here:

```text
.codex/config.toml
```

but project config is loaded only in trusted projects. Codex config includes things like sandbox mode, approval policy, profiles, project root markers, project doc fallback filenames, and max project-doc bytes. ([OpenAI Developers][14])

Codex skills use progressive disclosure. At startup Codex sees the skill name, description, and path. The full `SKILL.md` loads only when selected. Codex scans skills from several locations, including repo `.agents/skills`, user `$HOME/.agents/skills`, admin `/etc/codex/skills`, and bundled system skills. It supports symlinked skill folders and follows the target. ([OpenAI Developers][15])

### What this means for Monorepo

Codex should be the reference model for nested `AGENTS.md`.

A Monorepo workspace should have:

```text
~/monorepo/AGENTS.md
~/monorepo/projects/<name>/AGENTS.md
~/monorepo/apps/<name>/AGENTS.md
~/monorepo/packages/<name>/AGENTS.md
```

And shared skills should be exposed as:

```text
~/monorepo/.agents/skills -> ../_shared/skills
~/.agents/skills -> ~/monorepo/_shared/skills
```

Global Codex instructions should be:

```text
~/.codex/AGENTS.md -> ~/monorepo/_global/AGENTS.md
```

Do **not** generate `AGENTS.override.md` by default.

`AGENTS.override.md` is useful for temporary global overrides, but it can accidentally dominate normal project instructions. For an open-source scaffold, it should be opt-in.

---

## 5. Pi Agent

Pi is very flexible and minimal.

Pi describes itself as a small terminal coding harness that supports customization through extensions, skills, prompt templates, themes, and packages. It supports interactive, print, RPC, and SDK usage. ([Pi Dev][16])

For context engineering, Pi loads:

```text
AGENTS.md
CLAUDE.md
```

from:

```text
~/.pi/agent/
parent directories
current directory
```

All matching files are concatenated, and this can be disabled with `--no-context-files`. Pi can also replace or append to the default system prompt using:

```text
.pi/SYSTEM.md
~/.pi/agent/SYSTEM.md
.pi/APPEND_SYSTEM.md
~/.pi/agent/APPEND_SYSTEM.md
```

([GitHub][17])

Pi settings live here:

```text
~/.pi/agent/settings.json
.pi/settings.json
```

Pi skills can be discovered from:

```text
~/.pi/agent/skills
~/.agents/skills
.pi/skills
.agents/skills
```

Pi searches project skill directories from the current directory up through parent directories. It also supports package-provided skills and explicitly selected skills. ([GitHub][17])

Pi skills are also Agent-Skills-compatible. At startup, Pi adds skill names/descriptions to the system prompt in XML, then loads the full `SKILL.md` only when needed. Missing descriptions are not loaded, and name collisions keep the first discovered skill. ([GitHub][18])

Pi also supports extensions and packages. Extensions can add tools, commands, sub-agent-like behavior, plan mode, hooks, and dynamic context. Packages can bundle extensions, skills, prompts, and themes. ([GitHub][17])

### What this means for Monorepo

Pi works naturally with Monorepo.

Expose instructions as:

```text
~/monorepo/AGENTS.md
~/.pi/agent/AGENTS.md -> ~/monorepo/_global/AGENTS.md
```

Expose skills as:

```text
~/monorepo/.agents/skills -> ../_shared/skills
~/monorepo/.pi/skills -> ../_shared/skills
~/.agents/skills -> ~/monorepo/_shared/skills
```

Use `APPEND_SYSTEM.md` only if needed:

```text
~/monorepo/.pi/APPEND_SYSTEM.md
```

Do **not** create `SYSTEM.md` by default.

Pi allows full system prompt replacement, but Monorepo should not use that as the default. Replacing the base prompt increases fragility. Appending a small adapter note is safer.

---

# Cross-agent compatibility conclusions

## The shared instruction file should be `AGENTS.md`

`AGENTS.md` is the best canonical instruction file because:

Codex uses it directly and recursively from repo root to current directory. Hermes uses it as a high-priority project context file. Pi loads it from global, parent, and current directories. OpenClaw injects it from the workspace. Claude does not natively use `AGENTS.md`, but it has an equivalent `CLAUDE.md` that Monorepo can generate from the same source. ([OpenAI Developers][1])

So the core rule should be:

```text
Write canonical instructions in AGENTS.md.
Generate agent-specific files from it.
```

## The shared skill format should be `SKILL.md`

The shared skill directory should be:

```text
~/monorepo/_shared/skills/<skill-name>/SKILL.md
```

Then expose that same directory through each agent’s expected path:

```text
~/monorepo/.agents/skills
~/monorepo/.claude/skills
~/monorepo/.pi/skills
~/monorepo/skills
~/.agents/skills
~/.claude/skills
```

The important thing is that `SKILL.md` must include at least:

```yaml
---
name: skill-name
description: Clear trigger condition for when the agent should use this skill.
---
```

Codex, Pi, OpenClaw, and Hermes all depend heavily on the skill description for implicit discovery. Claude also uses skill descriptions at startup and loads full skill content on demand. ([OpenAI Developers][15])

## `SOUL.md` is not universal

`SOUL.md` matters for Hermes and OpenClaw.

It should not become a dumping ground for engineering instructions.

Use it for identity/personality only:

```text
Who the agent is.
How it should communicate.
What the user values.
What persistent behavioral constraints matter.
```

Keep repo rules, build commands, testing policy, code style, and architecture rules in `AGENTS.md`.

## `CLAUDE.md` should be generated, not manually maintained

Claude Code needs `CLAUDE.md`.

But if users manually edit both `AGENTS.md` and `CLAUDE.md`, the system will drift.

So Monorepo should treat `CLAUDE.md` as a rendered adapter:

```text
AGENTS.md + _shared/instructions/claude.md -> CLAUDE.md
```

The same applies to:

```text
SOUL.md
TOOLS.md
USER.md
IDENTITY.md
.pi/APPEND_SYSTEM.md
```

They should be generated from canonical fragments, unless the user opts out.

## Skills should be shared globally and locally

There are two useful skill scopes:

Global skills:

```text
~/.agents/skills -> ~/monorepo/_shared/skills
```

Project skills:

```text
~/monorepo/.agents/skills -> ../_shared/skills
```

Why both?

Global skills help when an agent is launched outside the Monorepo root.

Project skills help when an agent runs inside Monorepo and needs repo-local discovery.

Codex, Pi, and OpenClaw can directly read `.agents/skills` or `~/.agents/skills`. Hermes can read `~/.agents/skills` through `skills.external_dirs`. Claude needs `~/.claude/skills` or `.claude/skills`, so Monorepo should link or copy the same shared skill folder there. ([OpenAI Developers][15])

---

# Proposed project architecture

The GitHub project should be named:

```text
monorepo
```

The repo should be small. Mostly Markdown, shell scripts, and a few config templates.

A clean default structure:

```text
monorepo/
├── README.md
├── LICENSE
├── AGENTS.md
├── CLAUDE.md
├── SOUL.md
├── TOOLS.md
├── USER.md
├── IDENTITY.md
├── HEARTBEAT.md
│
├── skills -> _shared/skills
│
├── .agents/
│   └── skills -> ../_shared/skills
│
├── .claude/
│   ├── settings.json
│   ├── skills -> ../_shared/skills
│   └── agents -> ../_shared/claude-agents
│
├── .codex/
│   └── config.toml
│
├── .pi/
│   ├── settings.json
│   ├── APPEND_SYSTEM.md
│   ├── skills -> ../_shared/skills
│   └── prompts -> ../_shared/prompts
│
├── _global/
│   ├── AGENTS.md
│   ├── CLAUDE.md
│   ├── SOUL.md
│   ├── USER.md
│   └── TOOLS.md
│
├── _shared/
│   ├── instructions/
│   │   ├── base.md
│   │   ├── project.md
│   │   ├── persona.md
│   │   ├── user.md
│   │   ├── tools.md
│   │   ├── security.md
│   │   ├── claude.md
│   │   ├── codex.md
│   │   ├── hermes.md
│   │   ├── openclaw.md
│   │   └── pi.md
│   │
│   ├── skills/
│   │   └── example-skill/
│   │       ├── SKILL.md
│   │       ├── references/
│   │       ├── scripts/
│   │       └── assets/
│   │
│   ├── prompts/
│   ├── claude-agents/
│   ├── codex-agents/
│   └── memory/
│
├── projects/
│   └── example-project/
│       ├── AGENTS.md
│       ├── CLAUDE.md
│       ├── .agents/
│       │   └── skills -> ../../_shared/skills
│       └── .claude/
│           └── skills -> ../../_shared/skills
│
├── scripts/
│   ├── bootstrap.sh
│   ├── sync.sh
│   ├── render.sh
│   ├── doctor.sh
│   ├── link.sh
│   └── unlink.sh
│
└── config/
    └── monorepo.yaml
```

This is still minimal because almost everything is either:

```text
Markdown
symlink
small shell script
small config file
```

No daemon is required.

No database is required.

No web server is required.

No custom agent runtime is required.

---

# Why each top-level file exists

## `AGENTS.md`

This is the canonical project instruction file.

It should contain:

```text
Project purpose.
Repository structure.
Coding standards.
Testing commands.
Deployment commands.
Editing rules.
What not to touch.
How to reason about tasks.
How to use nested AGENTS.md files.
```

This file should be loaded by Codex, Hermes, Pi, and OpenClaw directly.

Claude gets the same information through `CLAUDE.md`.

## `CLAUDE.md`

This is the Claude Code adapter.

It can either be:

```text
symlink to AGENTS.md
```

or:

```text
generated from AGENTS.md + Claude-specific notes
```

Generated is better.

Claude-specific notes might include:

```text
Use .claude/agents for subagents.
Use .claude/skills for shared skills.
Respect .claude/settings.json permissions.
```

## `SOUL.md`

This is the Hermes/OpenClaw identity file.

It should be short and stable.

Good `SOUL.md` content:

```text
You are a pragmatic engineering agent.
Prefer small, reversible changes.
Never invent facts about the repository.
When uncertain, inspect files.
Communicate in concise, direct language.
```

Bad `SOUL.md` content:

```text
Build command is npm run build.
The frontend lives in apps/web.
Database migrations live in packages/db.
```

Those belong in `AGENTS.md`.

## `TOOLS.md`

This is mainly for OpenClaw.

It can describe local tools, aliases, known scripts, and workflow notes.

Other agents may see similar information through `AGENTS.md` or skills.

## `USER.md`

This is optional personal context.

For a public open-source Monorepo template, it should be empty or ignored by default.

For personal deployment, it can contain durable user preferences.

## `IDENTITY.md`

This is optional agent identity context for OpenClaw.

Keep it separate from `SOUL.md` only if OpenClaw-specific identity behavior is needed.

## `HEARTBEAT.md`

OpenClaw has heartbeat-related prompt sections and workspace files. Monorepo can include this as an optional OpenClaw compatibility file, but it should be empty or minimal by default.

---

# The canonical instruction model

Monorepo should not ask users to edit five files.

It should ask them to edit fragments:

```text
_shared/instructions/base.md
_shared/instructions/project.md
_shared/instructions/persona.md
_shared/instructions/user.md
_shared/instructions/tools.md
_shared/instructions/security.md
```

Then `scripts/render.sh` generates:

```text
AGENTS.md
CLAUDE.md
SOUL.md
TOOLS.md
USER.md
IDENTITY.md
.pi/APPEND_SYSTEM.md
_global/AGENTS.md
_global/CLAUDE.md
_global/SOUL.md
```

The default render logic should be simple:

```text
base.md + project.md + security.md
        -> AGENTS.md

base.md + project.md + security.md + claude.md
        -> CLAUDE.md

persona.md
        -> SOUL.md

tools.md
        -> TOOLS.md

user.md
        -> USER.md

base.md + pi.md
        -> .pi/APPEND_SYSTEM.md
```

This keeps the project configurable without becoming complex.

---

# Recommended global links

After installing Monorepo on a VPS at:

```text
~/monorepo
```

`bootstrap.sh` should create these links:

```text
~/.agents/skills -> ~/monorepo/_shared/skills

~/.codex/AGENTS.md -> ~/monorepo/_global/AGENTS.md

~/.pi/agent/AGENTS.md -> ~/monorepo/_global/AGENTS.md

~/.claude/CLAUDE.md -> ~/monorepo/_global/CLAUDE.md
~/.claude/skills -> ~/monorepo/_shared/skills
~/.claude/agents -> ~/monorepo/_shared/claude-agents

~/.hermes/SOUL.md -> ~/monorepo/_global/SOUL.md
```

For OpenClaw, instead of linking random files into `~/.openclaw/workspace`, the clean default is to point OpenClaw’s workspace at Monorepo:

```text
~/monorepo
```

OpenClaw docs use `agents.defaults.workspace` for the default agent workspace. ([OpenClaw][19])

For Hermes, `bootstrap.sh` should patch or instruct the user to add:

```yaml
skills:
  external_dirs:
    - ~/.agents/skills
```

Hermes supports external skill directories in `~/.hermes/config.yaml`, including `~/.agents/skills`. ([Hermes Agent][5])

For Codex, `bootstrap.sh` should not overwrite existing `~/.codex/config.toml`. It should create it only if missing, or append a clearly marked Monorepo block.

For Pi, global config is:

```text
~/.pi/agent/settings.json
```

and project config is:

```text
.pi/settings.json
```

Pi already reads `~/.agents/skills`, so Monorepo does not need much Pi-specific config unless the user wants extra skill directories, packages, themes, or extensions. ([GitHub][20])

---

# Recommended `SKILL.md` format

Use one conservative cross-agent skill format.

```markdown
---
name: repo-map
description: Use when you need to understand the repository structure, important directories, ownership boundaries, or where to make a change.
metadata: {"openclaw":{"requires":{"bins":["rg","find"]}}}
---

# Repo Map

## Purpose

Help the agent quickly inspect and summarize the repository structure before making changes.

## Steps

1. Run `pwd`.
2. Run `find . -maxdepth 3 -type f | sed 's#^\./##' | sort | head -200`.
3. Run `rg --files | head -200` if `rg` is available.
4. Read the nearest `AGENTS.md`.
5. Summarize the project structure before editing files.

## Notes

Prefer reading real files over guessing.
```

Why this shape works:

The `name` and `description` fields satisfy the agents that require skill metadata. The description is action-oriented, which helps implicit invocation. The OpenClaw-specific metadata is a single-line JSON value, matching OpenClaw’s documented metadata style. Scripts, references, templates, and assets can be added under the same folder when needed. ([GitHub][9])

Keep default skills small.

A good initial skill set for Monorepo:

```text
repo-map
read-instructions
safe-edit
test-runner
deploy-check
git-hygiene
vps-maintenance
```

Do not ship 100 skills. That defeats progressive disclosure and bloats startup context.

---

# How nested `AGENTS.md` should work

The user specifically wants `AGENTS.md` at every folder level. That is correct, but it needs to be done carefully.

Use this pattern:

```text
~/monorepo/AGENTS.md
~/monorepo/apps/AGENTS.md
~/monorepo/apps/web/AGENTS.md
~/monorepo/apps/api/AGENTS.md
~/monorepo/packages/AGENTS.md
~/monorepo/packages/db/AGENTS.md
```

Root `AGENTS.md` should contain universal rules.

Nested `AGENTS.md` should contain only local rules.

Example root:

```markdown
# Monorepo Instructions

This workspace is used by multiple coding agents.

Always read the nearest AGENTS.md before editing files.

Prefer small, reversible changes.

Never edit generated adapter files directly. Edit files in _shared/instructions/ and run scripts/sync.sh.
```

Example nested file:

```markdown
# apps/web Instructions

This folder contains the web frontend.

Use pnpm for package commands.

Before changing UI behavior, inspect existing components and routes.

Do not edit backend code from this folder unless the task explicitly requires it.
```

Codex will naturally concatenate root-to-leaf instructions. Hermes can progressively discover subdirectory instructions as tools touch those paths. Pi loads context from parent and current directories. OpenClaw does not appear to have the same documented recursive `AGENTS.md` discovery behavior, so the root `AGENTS.md` should explicitly tell OpenClaw to check the nearest nested `AGENTS.md` before editing a subdirectory. ([OpenAI Developers][1])

For Claude Code, Monorepo should optionally render matching `CLAUDE.md` files in important subprojects:

```text
apps/web/CLAUDE.md
apps/api/CLAUDE.md
packages/db/CLAUDE.md
```

But do not create hundreds of them by default.

---

# Sync strategy

There are two kinds of sync:

1. **Same-machine filesystem sync**
2. **Cross-device sync**

On the VPS, all agents read the same files from the same filesystem. So you do not need a daemon for same-machine sync. Symlinks and generated adapter files are enough.

Cross-device sync should be handled by Git, not a custom Monorepo daemon.

The normal workflow should be:

```text
ssh user@vps
cd ~/monorepo
scripts/sync.sh
codex / claude / pi / hermes / openclaw
git status
git commit
git push
```

This is intentionally boring. Boring is good.

## `scripts/bootstrap.sh`

Responsibilities:

```text
Create required directories.
Back up existing conflicting files.
Create symlinks.
Render adapter files.
Patch safe config snippets.
Print manual steps for anything risky.
```

It should never silently delete existing files.

If a path exists and is not a symlink, back it up:

```text
~/.claude/skills.bak.20260501-123000
```

Then create the new symlink.

## `scripts/render.sh`

Responsibilities:

```text
Read config/monorepo.yaml.
Read _shared/instructions/*.md.
Generate AGENTS.md.
Generate CLAUDE.md.
Generate SOUL.md.
Generate TOOLS.md.
Generate USER.md.
Generate .pi/APPEND_SYSTEM.md.
Generate _global/*.md.
```

Generated files should include a clear header:

```markdown
<!-- Generated by monorepo/scripts/render.sh. Edit _shared/instructions/*.md instead. -->
```

## `scripts/sync.sh`

Responsibilities:

```text
Run render.sh.
Run link.sh.
Validate skills.
Print changed files.
Optionally run git status.
```

No background process.

No service.

No database.

## `scripts/doctor.sh`

Responsibilities:

```text
Check that ~/monorepo exists.
Check that required symlinks point to valid targets.
Check that every skill has SKILL.md.
Check that every SKILL.md has name and description.
Check that ~/.agents/skills exists.
Check that ~/.claude/skills exists.
Check that ~/.codex/AGENTS.md exists.
Check that ~/.pi/agent/AGENTS.md exists.
Check that Hermes config includes ~/.agents/skills.
Check that OpenClaw workspace points to ~/monorepo.
Warn if OpenClaw skill symlinks resolve outside workspace.
Warn if generated files were manually edited.
```

This script will be more valuable than a complex sync daemon.

---

# Minimal `config/monorepo.yaml`

The project should have one small config file:

```yaml
version: 1

root: ~/monorepo

mode:
  generated_files: true
  symlinks: true
  openclaw_sandbox_safe: true

instructions:
  source_dir: _shared/instructions
  generate:
    agents: true
    claude: true
    soul: true
    tools: true
    user: true
    pi_append_system: true

skills:
  source_dir: _shared/skills
  expose:
    global_agents: true
    project_agents: true
    claude_user: true
    claude_project: true
    pi_project: true
    openclaw_workspace: true
    hermes_external: true

agents:
  claude:
    home: ~/.claude
    project_dir: .claude

  codex:
    home: ~/.codex
    project_dir: .codex

  pi:
    home: ~/.pi/agent
    project_dir: .pi

  hermes:
    home: ~/.hermes
    external_skill_dirs:
      - ~/.agents/skills

  openclaw:
    home: ~/.openclaw
    workspace: ~/monorepo
```

This gives users control without forcing them into a framework.

---

# The cleanest install flow

The open-source README should advertise something like this:

```bash
git clone https://github.com/<user>/monorepo.git ~/monorepo
cd ~/monorepo
./scripts/bootstrap.sh
./scripts/doctor.sh
```

Then:

```bash
cd ~/monorepo
codex
claude
pi
hermes
openclaw
```

The exact OpenClaw command can vary by setup, but the important point is that OpenClaw’s workspace should be `~/monorepo`.

---

# What the default README should promise

The README should be very clear.

Monorepo should promise:

```text
One workspace for many AI agents.
Shared AGENTS.md instructions.
Shared SKILL.md skills.
Claude Code compatibility through CLAUDE.md.
OpenClaw compatibility through workspace files.
Hermes compatibility through AGENTS.md, SOUL.md, and external skills.
Codex compatibility through AGENTS.md and .agents/skills.
Pi compatibility through AGENTS.md, APPEND_SYSTEM.md, and skills.
VPS-first workflow.
No daemon required.
No proprietary service required.
No opinionated project layout required.
```

It should **not** promise:

```text
Identical behavior across agents.
Full hidden system prompt control.
Guaranteed prompt parity.
Automatic conflict-free edits.
Secret management.
Cloud sync.
A replacement for each agent’s config system.
```

That honesty will make the project stronger.

---

# Main sharp edges

## 1. Claude does not use `AGENTS.md` natively

Monorepo must generate `CLAUDE.md`.

Do not pretend `AGENTS.md` alone is enough for Claude Code.

## 2. OpenClaw sandboxing can break external symlinks

Keep OpenClaw-relevant symlink targets inside the workspace, or copy files instead of linking them.

This matters especially for:

```text
skills/
AGENTS.md
SOUL.md
TOOLS.md
USER.md
```

OpenClaw’s sandbox seed behavior ignores symlinks that resolve outside the source workspace. ([OpenClaw][8])

## 3. Pi can replace the system prompt, but Monorepo should not do that by default

Use `APPEND_SYSTEM.md`, not `SYSTEM.md`, unless the user explicitly wants full replacement.

## 4. Do not put secrets in Monorepo

Keep these out of the repo:

```text
~/.hermes/.env
~/.hermes/auth.json
~/.openclaw/openclaw.json credentials
~/.claude auth/session files
~/.codex auth files
API keys
SSH keys
tokens
cookies
```

The docs for OpenClaw explicitly separate config/state/auth from workspace files. Claude also keeps application data, transcripts, history, snapshots, caches, and logs outside the project-facing `.claude` files. ([OpenClaw][8])

## 5. Do not overload startup context

The whole reason skills exist is progressive disclosure.

Keep `AGENTS.md` short enough to be useful. Put detailed procedures into skills.

Good:

```text
AGENTS.md says: “For deployments, use the deploy-check skill.”
```

Bad:

```text
AGENTS.md contains 4,000 words of deployment procedure.
```

Codex, Pi, Claude, Hermes, and OpenClaw all have mechanisms that list skill summaries first and load full skill bodies later. ([OpenAI Developers][15])

---

# The best default architecture in one sentence

**Monorepo should be a portable VPS workspace where `AGENTS.md` is the canonical instruction layer, `_shared/skills/*/SKILL.md` is the canonical skill layer, and small scripts render/link the exact files each agent already expects.**

That is the elegant version.

Not a new agent.

Not a custom runtime.

Not a prompt framework.

Just a filesystem compatibility layer for the current agent ecosystem.

---

# Concrete MVP scope

The first public version should include only this:

```text
AGENTS.md
CLAUDE.md
SOUL.md
TOOLS.md
USER.md
_shared/instructions/
_shared/skills/example-skill/SKILL.md
.agents/skills -> _shared/skills
.claude/skills -> _shared/skills
.pi/skills -> _shared/skills
skills -> _shared/skills
scripts/bootstrap.sh
scripts/render.sh
scripts/sync.sh
scripts/doctor.sh
config/monorepo.yaml
README.md
```

That is enough to be useful.

Everything else can be optional.

The best MVP tagline:

```text
Monorepo: one VPS workspace, many AI agents.
```

The best technical principle:

```text
Prefer native agent discovery over custom abstraction.
```

The best default behavior:

```text
Generate files.
Link skills.
Do not overwrite secrets.
Do not run a daemon.
Do not replace system prompts unless explicitly configured.
```

That is the project I would build.

[1]: https://developers.openai.com/codex/guides/agents-md "Custom instructions with AGENTS.md – Codex | OpenAI Developers"
[2]: https://code.claude.com/docs/en/skills "Extend Claude with skills - Claude Code Docs"
[3]: https://hermes-agent.nousresearch.com/docs/user-guide/configuration "Configuration | Hermes Agent"
[4]: https://hermes-agent.nousresearch.com/docs/user-guide/features/context-files "Context Files | Hermes Agent"
[5]: https://hermes-agent.nousresearch.com/docs/user-guide/features/skills "Skills System | Hermes Agent"
[6]: https://docs.openclaw.ai/concepts/system-prompt "System prompt - OpenClaw"
[7]: https://docs.openclaw.ai/concepts/agent "Agent runtime - OpenClaw"
[8]: https://docs.openclaw.ai/concepts/agent-workspace "Agent Workspace - OpenClaw"
[9]: https://github.com/openclaw/openclaw/blob/main/docs/tools/skills.md "openclaw/docs/tools/skills.md at main · openclaw/openclaw · GitHub"
[10]: https://github.com/nousresearch/hermes-agent "GitHub - NousResearch/hermes-agent: The agent that grows with you · GitHub"
[11]: https://code.claude.com/docs/en/claude-directory "Explore the .claude directory - Claude Code Docs"
[12]: https://code.claude.com/docs/en/settings "Claude Code settings - Claude Code Docs"
[13]: https://code.claude.com/docs/en/sub-agents "Create custom subagents - Claude Code Docs"
[14]: https://developers.openai.com/codex/config-reference "Configuration Reference – Codex | OpenAI Developers"
[15]: https://developers.openai.com/codex/skills "Agent Skills – Codex | OpenAI Developers"
[16]: https://pi.dev/ "Pi Coding Agent"
[17]: https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/README.md "pi-mono/packages/coding-agent/README.md at main · badlogic/pi-mono · GitHub"
[18]: https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/docs/skills.md "pi-mono/packages/coding-agent/docs/skills.md at main · badlogic/pi-mono · GitHub"
[19]: https://docs.openclaw.ai/gateway/configuration "Configuration - OpenClaw"
[20]: https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/docs/settings.md "pi-mono/packages/coding-agent/docs/settings.md at main · badlogic/pi-mono · GitHub"

