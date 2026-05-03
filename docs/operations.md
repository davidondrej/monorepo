# Operations

## Render

```bash
scripts/render.sh
```

Regenerates adapter files from `_shared/instructions/`.

## Link

```bash
scripts/link.sh
```

Creates local workspace symlinks.

Use `--dry-run` to preview:

```bash
scripts/link.sh --dry-run
```

## Sync

```bash
scripts/sync.sh
```

Runs render, link, doctor, and prints `git status` if the folder is a git repo.

## Bootstrap

```bash
scripts/bootstrap.sh --dry-run
scripts/bootstrap.sh --apply
```

Creates optional global links under `$HOME`.
The default is dry run.

Conflicting files are backed up with a timestamp before links are created.

## Doctor

```bash
scripts/doctor.sh
scripts/doctor.sh --global
```

Checks generated files, symlinks, and skill frontmatter.

## Unlink

```bash
scripts/unlink.sh --dry-run
scripts/unlink.sh --apply
scripts/unlink.sh --apply --global
```

Only removes symlinks that resolve inside this Monorepo root.

