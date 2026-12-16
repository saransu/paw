#!/usr/bin/env bash
# Symlink every skill, agent, command, and workflow into a Claude config directory.
# See CLAUDE.md → Installation.
# Usage: scripts/link.sh [claude_dir]    (default: ~/.claude)
# Exit status: 0 = all linked, 1 = claude_dir missing or conflicts found.

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE_DIR="${1:-$HOME/.claude}"
case "$CLAUDE_DIR" in '~'*) CLAUDE_DIR="$HOME${CLAUDE_DIR#\~}" ;; esac
CLAUDE_DIR="${CLAUDE_DIR%/}"

if [ ! -d "$CLAUDE_DIR" ]; then
  printf 'ERROR: Claude directory not found: %s\n' "$CLAUDE_DIR" >&2
  exit 1
fi

linked=0
unchanged=0
conflicts=0

# Link one source into its target, never overwriting anything outside this repo.
link() {
  local src="$1" dest="$2" current

  if [ -L "$dest" ]; then
    current="$(readlink "$dest")"
    if [ "$current" = "$src" ]; then
      unchanged=$((unchanged + 1))
      return
    fi
    case "$current" in
      "$ROOT"/*) ;;  # stale link into this repo: safe to replace
      *)
        printf 'CONFLICT %s -> %s (symlink points outside this repo)\n' "$dest" "$current"
        conflicts=$((conflicts + 1))
        return
        ;;
    esac
  elif [ -e "$dest" ]; then
    printf 'CONFLICT %s (existing file or directory)\n' "$dest"
    conflicts=$((conflicts + 1))
    return
  fi

  ln -sfn "$src" "$dest"
  printf 'linked   %s -> %s\n' "$dest" "$src"
  linked=$((linked + 1))
}

# Link every match of a glob under $ROOT/<kind> into $CLAUDE_DIR/<kind>.
link_kind() {
  local kind="$1" pattern="$2" src
  [ -d "$ROOT/$kind" ] || return
  for src in "$ROOT/$kind"/$pattern; do
    [ -e "$src" ] || continue
    src="${src%/}"
    mkdir -p "$CLAUDE_DIR/$kind"
    link "$src" "$CLAUDE_DIR/$kind/$(basename "$src")"
  done
}

link_kind skills '*/'
link_kind agents '*.md'
link_kind commands '*.md'
link_kind workflows '*.js'

printf '\nlink: %d linked, %d unchanged, %d conflict(s) in %s\n' \
  "$linked" "$unchanged" "$conflicts" "$CLAUDE_DIR"
[ "$conflicts" -eq 0 ]
