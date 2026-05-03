#!/usr/bin/env bash
set -euo pipefail

monorepo_root() {
  if [ -n "${MONOREPO_ROOT:-}" ]; then
    cd "$MONOREPO_ROOT" && pwd -P
    return
  fi

  local source_dir
  source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
  cd "$source_dir/.." && pwd -P
}

log() {
  printf '%s\n' "$*"
}

warn() {
  printf 'warn: %s\n' "$*" >&2
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

timestamp() {
  date +%Y%m%d-%H%M%S
}

run_cmd() {
  if [ "${APPLY:-1}" = "1" ]; then
    "$@"
  else
    printf 'would:'
    printf ' %q' "$@"
    printf '\n'
  fi
}

ensure_dir() {
  local dir="$1"
  if [ -d "$dir" ]; then
    return
  fi
  run_cmd mkdir -p "$dir"
}

backup_existing() {
  local path="$1"
  local backup="${path}.bak.$(timestamp)"
  if [ "${APPLY:-1}" = "1" ]; then
    mv "$path" "$backup"
    log "backed up: $path -> $backup"
  else
    log "would back up: $path -> $backup"
  fi
}

safe_link() {
  local target="$1"
  local link="$2"

  ensure_dir "$(dirname "$link")"

  if [ -L "$link" ]; then
    local current
    current="$(readlink "$link")"
    if [ "$current" = "$target" ]; then
      log "ok: $link -> $target"
      return
    fi
    backup_existing "$link"
  elif [ -e "$link" ]; then
    backup_existing "$link"
  fi

  if [ "${APPLY:-1}" = "1" ]; then
    ln -s "$target" "$link"
    log "linked: $link -> $target"
  else
    log "would link: $link -> $target"
  fi
}

resolve_link_target() {
  local link="$1"
  local target
  target="$(readlink "$link")"

  case "$target" in
    /*) printf '%s\n' "$target" ;;
    *)
      local base
      base="$(cd "$(dirname "$link")" && pwd -P)"
      cd "$base" && cd "$(dirname "$target")" && printf '%s/%s\n' "$(pwd -P)" "$(basename "$target")"
      ;;
  esac
}

remove_link_if_inside_root() {
  local link="$1"
  local root="$2"

  if [ ! -L "$link" ]; then
    log "skip: $link is not a symlink"
    return
  fi

  local resolved
  resolved="$(resolve_link_target "$link" || true)"
  case "$resolved" in
    "$root"/*)
      if [ "${APPLY:-1}" = "1" ]; then
        rm "$link"
        log "removed: $link"
      else
        log "would remove: $link"
      fi
      ;;
    *)
      warn "not removing $link; it points outside $root"
      ;;
  esac
}

has_command() {
  command -v "$1" >/dev/null 2>&1
}
