#!/usr/bin/env bash
# Validate the paw design tree against references/*.md.
# Usage: validate.sh <design_dir> [specs_dir]
#   With specs_dir, also checks module directories and referenced stories against the specs.
# Exit status: 0 = pass, 1 = errors found, 2 = usage error.

set -u

if [ $# -lt 1 ] || [ ! -d "$1" ]; then
  echo "usage: validate.sh <design_dir> [specs_dir]" >&2
  exit 2
fi

DESIGN="$(cd "$1" && pwd)"
SPECS=""
if [ $# -ge 2 ]; then
  [ -d "$2" ] || { echo "specs_dir not found: $2" >&2; exit 2; }
  SPECS="$(cd "$2" && pwd)"
fi

errors=0
checked=0

GLOBAL_API="Base URL and versioning|Authentication|Methods and status codes|Naming|Data formats|Pagination, filtering, and sorting|Errors|Idempotency"
GLOBAL_DATA="Database|Naming|Primary keys|Timestamps|Money|Deletion|Audit|Enums"
ENDPOINT="Summary|Authorization|Request|Responses|Errors|Behavior|Data access|Changes"
UX_ROWS="Users|Primary task|Data and input size|At a glance|Feedback and safety"
UI="Summary|UX|Mockup|Rejected options|Components|Tokens|Data needs|Changes"
GLOBAL_EVENTS="Transport|Naming|Envelope|Delivery|Ordering|Versioning"
EVENT="Summary|Trigger|Payload|Consumers|Delivery|Changes"
ENTITY="Purpose|Behavior|Fields|Constraints|Indexes|Relationships|Changes"
BEHAVIOR_ROWS="Classification|Snapshot|Mutability|Write pattern|Audit|Deletion|Volume|Concurrency|Retention|Personal data"
CHANGE_RE='^- [0-9]{4}-[0-9]{2}-[0-9]{2} — [a-z0-9-]+/[A-Z]{3}-[0-9]{2}-AC[0-9]{2}-[a-z0-9]+(-[a-z0-9]+)*: .+$'

err() {
  printf 'ERROR %s: %s\n' "${1#"$DESIGN"/}" "$2"
  errors=$((errors + 1))
}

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

has_frontmatter() {
  awk 'NR == 1 { if ($0 != "---") exit 1; next }
       $0 == "---" { closed = 1; exit }
       END { exit !closed }' "$1"
}

section_body() {
  awk -v name="$2" '
    /^## / { insec = ($0 == "## " name); next }
    insec && NF { print }' "$1"
}

# Sections must be exactly the given list, in order, each non-empty.
check_sections() {
  local file="$1" expected="$2" actual s
  actual="$(grep -E '^## ' "$file" | sed 's/^## //; s/[[:space:]]*$//' | paste -sd '|' -)"
  if [ "$actual" != "$expected" ]; then
    err "$file" "sections must be exactly, in order: ${expected//|/, }"
    return
  fi
  while IFS= read -r s; do
    [ -n "$(section_body "$file" "$s")" ] || err "$file" "section '$s' is empty (write 'None.')"
  done < <(printf '%s\n' "$expected" | tr '|' '\n')
}

check_status() {
  local status
  status="$(field "$1" status)"
  case "$status" in
    draft | approved) ;;
    *) err "$1" "status '$status' must be draft or approved" ;;
  esac
}

# Common frontmatter for endpoint and entity pages; checks title heading and stories.
check_page_common() {
  local file="$1" title raw id story
  if ! has_frontmatter "$file"; then
    err "$file" "missing or unclosed frontmatter"
    return 1
  fi
  title="$(field "$file" title)"
  [ -n "$title" ] || err "$file" "title is empty or missing"
  grep -qxF "# $title" "$file" || err "$file" "heading must be '# $title'"
  check_status "$file"
  [ -n "$(field "$file" service)" ] || err "$file" "service is empty or missing"

  raw="$(field "$file" stories)"
  case "$raw" in
    \[*\]) ;;
    *) err "$file" "stories must be an inline list, e.g. [ORD-01]"; return 0 ;;
  esac
  raw="${raw#[}"; raw="${raw%]}"
  [ -n "$(printf '%s' "$raw" | tr -d ' ')" ] || err "$file" "stories must list at least one story ID"
  for id in $(printf '%s' "$raw" | tr ',' ' '); do
    if ! printf '%s' "$id" | grep -Eq '^[A-Z]{3}-[0-9]{2}$'; then
      err "$file" "story ID '$id' must match {MOD}-{NN}"
    elif [ -n "$SPECS" ]; then
      story="$(find "$SPECS" -type f -name "$id-*.md" | head -1)"
      if [ -z "$story" ]; then
        err "$file" "story $id not found in specs"
      elif [ "$(field "$story" status)" != approved ]; then
        err "$file" "story $id is not approved"
      fi
    fi
  done
  return 0
}

check_changes() {
  local file="$1" body line
  body="$(section_body "$file" "Changes")"
  [ "$body" = "None." ] && return
  while IFS= read -r line; do
    printf '%s' "$line" | grep -Eq "$CHANGE_RE" \
      || err "$file" "Changes entry must be '- {YYYY-MM-DD} — {contract ID}: {summary}': $line"
  done <<< "$body"
}

check_global() {
  local file="$1" title="$2" sections="$3"
  checked=$((checked + 1))
  if ! has_frontmatter "$file"; then
    err "$file" "missing or unclosed frontmatter"
    return
  fi
  [ "$(field "$file" title)" = "$title" ] || err "$file" "title must be '$title'"
  grep -qxF "# $title" "$file" || err "$file" "heading must be '# $title'"
  check_status "$file"
  check_sections "$file" "$sections"
}

check_endpoint() {
  local file="$1" base method slug fm_method path expected_slug
  checked=$((checked + 1))
  base="$(basename "$file" .md)"
  if ! printf '%s' "$base" | grep -Eq '^(GET|POST|PUT|PATCH|DELETE)-[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$file" "filename must match {METHOD}-{path-slug}.md (e.g. GET-orders-id.md)"
    return
  fi
  check_page_common "$file" || return
  method="${base%%-*}"
  slug="${base#*-}"
  fm_method="$(field "$file" method)"
  path="$(field "$file" path)"
  [ "$fm_method" = "$method" ] || err "$file" "method '$fm_method' must be '$method' (from filename)"
  case "$path" in
    /*)
      expected_slug="$(printf '%s' "${path#/}" | tr 'A-Z' 'a-z' | tr -d '{}' | tr '/' '-')"
      [ "$expected_slug" = "$slug" ] || err "$file" "path '$path' does not match filename slug '$slug'"
      ;;
    *) err "$file" "path must start with '/'" ;;
  esac
  [ "$(field "$file" title)" = "$method $path" ] || err "$file" "title must be '$method $path'"
  check_sections "$file" "$ENDPOINT"
  check_changes "$file"
}

check_entity() {
  local file="$1" base row
  checked=$((checked + 1))
  base="$(basename "$file" .md)"
  if ! printf '%s' "$base" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$file" "filename must be the kebab-case entity name (e.g. order-line.md)"
    return
  fi
  check_page_common "$file" || return
  [ -n "$(field "$file" table)" ] || err "$file" "table is empty or missing"
  check_sections "$file" "$ENTITY"
  while IFS= read -r row; do
    section_body "$file" "Behavior" | grep -Eq "^\| $row \| .*[^ |].* \|$" \
      || err "$file" "Behavior table must have a filled '$row' row"
  done < <(printf '%s\n' "$BEHAVIOR_ROWS" | tr '|' '\n')
  check_changes "$file"
}

check_ui() {
  local file="$1" base
  checked=$((checked + 1))
  base="$(basename "$file" .md)"
  if ! printf '%s' "$base" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$file" "filename must be the kebab-case screen name (e.g. order-detail.md)"
    return
  fi
  check_page_common "$file" || return
  case "$(field "$file" mockup)" in
    https://*) ;;
    *) err "$file" "mockup must be the approved mockup's https URL" ;;
  esac
  check_sections "$file" "$UI"
  while IFS= read -r row; do
    section_body "$file" "UX" | grep -Eq "^\| $row \| .*[^ |].* \|$" \
      || err "$file" "UX table must have a filled '$row' row"
  done < <(printf '%s\n' "$UX_ROWS" | tr '|' '\n')
  check_changes "$file"
}

check_event() {
  local file="$1" base title
  checked=$((checked + 1))
  base="$(basename "$file" .md)"
  if ! printf '%s' "$base" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)+$'; then
    err "$file" "filename must be the event name with '.' replaced by '-' (e.g. order-created.md)"
    return
  fi
  check_page_common "$file" || return
  title="$(field "$file" title)"
  if ! printf '%s' "$title" | grep -Eq '^[a-z0-9_]+(\.[a-z0-9_]+)+$'; then
    err "$file" "title must be the event name, e.g. order.created"
  elif [ "$(printf '%s' "$title" | tr '._' '--')" != "$base" ]; then
    err "$file" "filename must be '$(printf '%s' "$title" | tr '._' '--').md' for event '$title'"
  fi
  check_sections "$file" "$EVENT"
  check_changes "$file"
}

# Check a README's title and required sections (presence only).
check_readme() {
  local file="$1" title="$2"; shift 2
  local s
  if [ ! -f "$file" ]; then
    err "$file" "missing (parent page)"
    return 1
  fi
  grep -qxF "$title" "$file" || err "$file" "title must be '$title'"
  for s in "$@"; do
    grep -qx "## $s" "$file" || err "$file" "missing '## $s' section"
  done
  return 0
}

check_module() {
  local dir="$1" name code file
  name="$(basename "$dir")"
  if ! printf '%s' "$name" | grep -Eq '^[A-Z]{3}-[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$dir" "module directory must match {MOD}-{module-slug}, as in specs"
    return
  fi
  code="${name:0:3}"
  [ -z "$SPECS" ] || [ -d "$SPECS/$name" ] || err "$dir" "no matching module directory in specs"

  if [ -f "$dir/README.md" ]; then
    grep -Eq "^# $code — .+" "$dir/README.md" || err "$dir/README.md" "title must be '# $code — {Module name}'"
    for s in Overview Services; do
      grep -qx "## $s" "$dir/README.md" || err "$dir/README.md" "missing '## $s' section"
    done
  else
    err "$dir/README.md" "missing (module page)"
  fi

  for file in "$dir"/*; do
    case "$(basename "$file")" in
      README.md | ui | api | data-model | events) ;;
      *) err "$file" "unexpected entry; modules contain only README.md, ui/, api/, data-model/, and events/" ;;
    esac
  done

  if [ -d "$dir/ui" ]; then
    check_readme "$dir/ui/README.md" "# $code — UI" Overview
    for file in "$dir"/ui/*.md; do
      [ -f "$file" ] && [ "$(basename "$file")" != README.md ] && check_ui "$file"
    done
  fi

  if [ -d "$dir/api" ]; then
    check_readme "$dir/api/README.md" "# $code — API" Overview
    for file in "$dir"/api/*.md; do
      [ -f "$file" ] && [ "$(basename "$file")" != README.md ] && check_endpoint "$file"
    done
  fi

  if [ -d "$dir/data-model" ]; then
    if check_readme "$dir/data-model/README.md" "# $code — Data model" ERD; then
      section_body "$dir/data-model/README.md" ERD | grep -q '^erDiagram' \
        || err "$dir/data-model/README.md" "ERD section must contain a Mermaid erDiagram"
    fi
    for file in "$dir"/data-model/*.md; do
      [ -f "$file" ] && [ "$(basename "$file")" != README.md ] && check_entity "$file"
    done
  fi

  if [ -d "$dir/events" ]; then
    has_events=1
    check_readme "$dir/events/README.md" "# $code — Events" Overview
    for file in "$dir"/events/*.md; do
      [ -f "$file" ] && [ "$(basename "$file")" != README.md ] && check_event "$file"
    done
  fi
}

modules=0
has_events=0
for dir in "$DESIGN"/*/; do
  [ -d "$dir" ] || continue
  dir="${dir%/}"
  [ "$(basename "$dir")" = _global ] && continue
  modules=$((modules + 1))
  check_module "$dir"
done

if [ -f "$DESIGN/_global/api.md" ]; then
  check_global "$DESIGN/_global/api.md" "API conventions" "$GLOBAL_API"
elif [ "$modules" -gt 0 ]; then
  err "$DESIGN/_global/api.md" "missing; conventions come before module designs"
fi
if [ -f "$DESIGN/_global/data-model.md" ]; then
  check_global "$DESIGN/_global/data-model.md" "Data conventions" "$GLOBAL_DATA"
elif [ "$modules" -gt 0 ]; then
  err "$DESIGN/_global/data-model.md" "missing; conventions come before module designs"
fi

if [ -f "$DESIGN/_global/events.md" ]; then
  check_global "$DESIGN/_global/events.md" "Event conventions" "$GLOBAL_EVENTS"
elif [ "$has_events" -eq 1 ]; then
  err "$DESIGN/_global/events.md" "missing; conventions come before event pages"
fi

if [ "$errors" -gt 0 ]; then
  printf '\nvalidate: %d error(s) in %d page(s)\n' "$errors" "$checked"
  exit 1
fi
printf 'validate: OK (%d page(s))\n' "$checked"
