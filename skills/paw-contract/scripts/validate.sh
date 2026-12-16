#!/usr/bin/env bash
# Validate paw contracts against references/format.md.
# Usage: validate.sh <contracts_dir> [contract.md ...]
#   With no files, validates every contract under <contracts_dir>.
#   Relative file paths resolve against the current directory, then <contracts_dir>.
# Exit status: 0 = pass, 1 = errors found, 2 = usage error.

set -u

if [ $# -lt 1 ] || [ ! -d "$1" ]; then
  echo "usage: validate.sh <contracts_dir> [contract.md ...]" >&2
  exit 2
fi

CONTRACTS="$(cd "$1" && pwd)"
shift

errors=0
checked=0

err() {
  printf 'ERROR %s: %s\n' "${1#"$CONTRACTS"/}" "$2"
  errors=$((errors + 1))
}

# Print a frontmatter field's raw value.
field() {
  awk -v key="$2" '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, key ":") == 1 {
      v = substr($0, length(key) + 2)
      sub(/[ \t]+#.*$/, "", v); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
      print v; exit
    }' "$1"
}

# Print each item of an inline list field, one per line. Fails if not an inline list.
list_items() {
  local raw
  raw="$(field "$1" "$2")"
  case "$raw" in
    \[*\]) ;;
    *) return 1 ;;
  esac
  raw="${raw#[}"; raw="${raw%]}"
  printf '%s\n' "$raw" | tr ',' '\n' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' | grep -v '^$'
  return 0
}

has_frontmatter() {
  awk 'NR == 1 { if ($0 != "---") exit 1; next }
       $0 == "---" { closed = 1; exit }
       END { exit !closed }' "$1"
}

ID_RE='^[A-Z]{3}-[0-9]{2}-AC[0-9]{2}-[a-z0-9]+(-[a-z0-9]+)*$'
AC_RE='^[A-Z]{3}-[0-9]{2}-AC[0-9]{2}$'

check() {
  local file="$1" rel service base story ac expected v item lowest status
  rel="${file#"$CONTRACTS"/}"
  checked=$((checked + 1))

  case "$rel" in
    */*/*) err "$file" "must be exactly {contracts}/{service}/{file}.md"; return ;;
    */*) ;;
    *) err "$file" "must be inside a service directory"; return ;;
  esac

  service="${rel%%/*}"
  base="$(basename "$file" .md)"
  expected="$service/$base"

  if ! printf '%s' "$base" | grep -Eq "$ID_RE"; then
    err "$file" "filename must match {MOD}-{NN}-AC{NN}-{slug}.md (e.g. ORD-01-AC02-create-order-endpoint.md)"
    return
  fi
  story="${base:0:6}"
  ac="${base:0:11}"

  if ! has_frontmatter "$file"; then
    err "$file" "missing or unclosed frontmatter"
    return
  fi

  v="$(field "$file" id)"
  [ "$v" = "$expected" ] || err "$file" "id '$v' must be '$expected'"

  [ -n "$(field "$file" title)" ] || err "$file" "title is empty or missing"

  v="$(field "$file" service)"
  [ "$v" = "$service" ] || err "$file" "service '$v' must be '$service'"

  status="$(field "$file" status)"
  case "$status" in
    draft | approved | done) ;;
    *) err "$file" "status '$status' must be draft, approved, or done" ;;
  esac

  # acceptance_criteria
  if ! items="$(list_items "$file" acceptance_criteria)"; then
    err "$file" "acceptance_criteria must be an inline list, e.g. [$ac]"
  elif [ -z "$items" ]; then
    err "$file" "acceptance_criteria must list at least one ID"
  else
    lowest="$(printf '%s\n' "$items" | grep "^$story-AC" | sort | head -1)"
    while IFS= read -r item; do
      if ! printf '%s' "$item" | grep -Eq "$AC_RE"; then
        err "$file" "acceptance criterion '$item' must match {MOD}-{NN}-AC{NN}"
      elif [ "${item:0:6}" != "$story" ]; then
        err "$file" "acceptance criterion '$item' is not from story $story"
      fi
    done <<< "$items"
    printf '%s\n' "$items" | grep -qx "$ac" || err "$file" "acceptance_criteria must include $ac (from the filename)"
    [ "$lowest" = "$ac" ] || err "$file" "filename must use the lowest acceptance criterion ($lowest)"
  fi

  # depends_on and supersedes
  for key in depends_on supersedes; do
    if ! items="$(list_items "$file" "$key")"; then
      err "$file" "$key must be an inline list ([] if none)"
      continue
    fi
    [ -n "$items" ] || continue
    while IFS= read -r item; do
      if [ "$item" = "$expected" ]; then
        err "$file" "$key must not reference itself"
      elif [ ! -f "$CONTRACTS/$item.md" ]; then
        err "$file" "$key references missing contract '$item'"
      elif [ "$key" = supersedes ] && [ "$(field "$CONTRACTS/$item.md" status)" != done ]; then
        err "$file" "supersedes '$item', which is not done"
      fi
    done <<< "$items"
  done

  # Required sections
  for section in Goal Implementation Verification; do
    grep -q "^## $section[[:space:]]*$" "$file" || err "$file" "missing '## $section' section"
  done

  # A contract that was done at HEAD must not change.
  if git -C "$(dirname "$file")" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local head
    head="$(git -C "$(dirname "$file")" show "HEAD:./$(basename "$file")" 2>/dev/null)" || return
    if printf '%s\n' "$head" | awk 'NR==1&&$0!="---"{exit 1} NR>1&&$0=="---"{exit 1} /^status:[[:space:]]*done([[:space:]]|$)/{f=1;exit} END{exit !f}'; then
      if ! git -C "$(dirname "$file")" diff --quiet HEAD -- "$(basename "$file")"; then
        err "$file" "contract is done at HEAD and must not be edited; write a new contract that supersedes it"
      fi
    fi
  fi
}

if [ $# -gt 0 ]; then
  for file in "$@"; do
    # Relative paths resolve against the current directory, then <contracts_dir>.
    case "$file" in
      /*) ;;
      *) [ -f "$file" ] || file="$CONTRACTS/$file" ;;
    esac
    if [ ! -f "$file" ]; then
      printf 'ERROR %s: file not found\n' "$file"
      errors=$((errors + 1))
      continue
    fi
    check "$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"
  done
else
  while IFS= read -r file; do
    check "$file"
  done < <(find "$CONTRACTS" -type f -name '*.md' | sort)
fi

if [ "$errors" -gt 0 ]; then
  printf '\nvalidate: %d error(s) in %d contract(s)\n' "$errors" "$checked"
  exit 1
fi
printf 'validate: OK (%d contract(s))\n' "$checked"
