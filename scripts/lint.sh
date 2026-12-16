#!/usr/bin/env bash
# Validate skills, agents, and commands in this repo. See CLAUDE.md → Verification.
# Usage: scripts/lint.sh    Exit status: 0 = pass, 1 = errors found.

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAX_DESCRIPTION=1024
errors=0
checked=0

err() {
  printf 'ERROR %s: %s\n' "${1#"$ROOT"/}" "$2"
  errors=$((errors + 1))
}

# Exit 0 if the file opens with a closed `---` frontmatter block.
has_frontmatter() {
  awk 'NR == 1 { if ($0 != "---") exit 1; next }
       $0 == "---" { closed = 1; exit }
       END { exit !closed }' "$1"
}

# Print a top-level frontmatter field. Handles plain, quoted, and block (> | >- |-) values.
fm_field() {
  awk -v key="$2" '
    NR == 1 { next }
    $0 == "---" { exit }
    collecting {
      if ($0 ~ /^[ \t]/ || $0 == "") {
        line = $0; sub(/^[ \t]+/, "", line)
        if (line != "") val = (val == "" ? line : val " " line)
        next
      }
      exit
    }
    index($0, key ":") == 1 {
      v = substr($0, length(key) + 2)
      sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
      if (v ~ /^[>|][-+]?$/) { collecting = 1; next }
      if (v ~ /^".*"$/ || v ~ /^\047.*\047$/) v = substr(v, 2, length(v) - 2)
      val = v
      exit
    }
    END { print val }
  ' "$1"
}

# Check frontmatter of one item against its expected name.
check_frontmatter() {
  local file="$1" expected="$2" name description
  checked=$((checked + 1))

  if ! has_frontmatter "$file"; then
    err "$file" "missing or unclosed frontmatter (must start with a '---' line and close with '---')"
    return
  fi

  name="$(fm_field "$file" name)"
  description="$(fm_field "$file" description)"

  if [ -z "$name" ]; then
    err "$file" "frontmatter 'name' is empty or missing"
  elif [ "$name" != "$expected" ]; then
    err "$file" "name '$name' does not match '$expected'"
  fi

  if [ -z "$description" ]; then
    err "$file" "frontmatter 'description' is empty or missing"
  elif [ "${#description}" -gt "$MAX_DESCRIPTION" ]; then
    err "$file" "description is ${#description} chars (max $MAX_DESCRIPTION)"
  fi
}

# Check that links to references/, scripts/, assets/ inside a skill resolve.
# A target is accepted if it exists relative to the linking file or to the skill root.
check_links() {
  local skill_dir="$1" file target path dir

  while IFS= read -r file; do
    dir="$(dirname "$file")"
    {
      grep -oE '\]\([^)]+\)' "$file" | sed -E 's/^\]\(//; s/\)$//; s/[[:space:]].*$//'
      grep -oE '`[^`]*(references|scripts|assets)/[^`]*`' "$file" | tr -d '`'
    } | while IFS= read -r target; do
      path="${target%%#*}"
      case "$path" in
        '' | http://* | https://* | mailto:* | /* | '~'*) continue ;;
        *'<'* | *'{'* | *'*'* | *'...'*) continue ;;  # placeholders and globs
        references/* | scripts/* | assets/* | */references/* | */scripts/* | */assets/*) ;;
        *) continue ;;
      esac
      if [ ! -e "$dir/$path" ] && [ ! -e "$skill_dir/$path" ]; then
        err "$file" "link target not found: $target"
        echo x >> "$link_errors"
      fi
    done
  done < <(find "$skill_dir" -type f -name '*.md')
}

link_errors="$(mktemp)"
trap 'rm -f "$link_errors"' EXIT

# Skills
if [ -d "$ROOT/skills" ]; then
  for skill_dir in "$ROOT"/skills/*/; do
    [ -d "$skill_dir" ] || continue
    skill_dir="${skill_dir%/}"
    skill="$(basename "$skill_dir")"
    if [ ! -f "$skill_dir/SKILL.md" ]; then
      err "$skill_dir" "missing SKILL.md"
      continue
    fi
    check_frontmatter "$skill_dir/SKILL.md" "$skill"
    check_links "$skill_dir"
  done
fi

# Agents and commands
for kind in agents commands; do
  [ -d "$ROOT/$kind" ] || continue
  for file in "$ROOT/$kind"/*.md; do
    [ -f "$file" ] || continue
    check_frontmatter "$file" "$(basename "$file" .md)"
  done
done

# Link errors are counted in a subshell pipeline, so add them here.
errors=$((errors + $(wc -l < "$link_errors")))

if [ "$errors" -gt 0 ]; then
  printf '\nlint: %d error(s) in %d item(s) checked\n' "$errors" "$checked"
  exit 1
fi
printf 'lint: OK (%d item(s) checked)\n' "$checked"
