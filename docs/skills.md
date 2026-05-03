# Skills

Skills live in `_shared/skills/<name>/SKILL.md`.

Each skill should be small, focused, and useful only when its trigger condition applies.

## Required Shape

```markdown
---
name: repo-map
description: Use when you need to understand the repository structure before editing.
---

# Repo Map

Instructions go here.
```

## Guidelines

- Use a clear action-oriented description.
- Keep startup context small by putting detailed workflows in skills, not `AGENTS.md`.
- Add scripts only when they remove real repetition.
- Do not put secrets in skills.
- Prefer portable shell commands.
- Keep each `SKILL.md` under 300 lines.

## Validation

```bash
scripts/doctor.sh
```

The doctor checks that each shared skill has a `name` and `description`.

