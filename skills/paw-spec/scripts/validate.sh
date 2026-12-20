#!/usr/bin/env bash
# Validate paw specs against references/format.md.
# Usage: validate.sh <specs_dir> [story.md ...]
#   With no files, validates every module and story under <specs_dir>.
#   Relative file paths resolve against the current directory, then <specs_dir>.
# Exit status: 0 = pass, 1 = errors found, 2 = usage error.

set -u

if [ $# -lt 1 ] || [ ! -d "$1" ]; then
  echo "usage: validate.sh <specs_dir> [story.md ...]" >&2
  exit 2
fi

SPECS="$(cd "$1" && pwd)"
shift

errors=0
checked=0
SECTIONS="User story|Business acceptance criteria|Acceptance criteria|Business rules|Out of scope|Dependencies|Non-functional requirements|Open questions|Sources"

err() {
  printf 'ERROR %s: %s\n' "${1#"$SPECS"/}" "$2"
  errors=$((errors + 1))
}

# Report each line printed by a check as an error for the file.
report() {
  local file="$1" line
  while IFS= read -r line; do
    [ -n "$line" ] && err "$file" "$line"
  done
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

# Print the body lines of a `## <name>` section (excluding blank lines).
section_body() {
  awk -v name="$2" '
    /^## / { insec = ($0 == "## " name); next }
    insec && NF { print }' "$1"
}

check_module() {
  local dir="$1" name code
  name="$(basename "$dir")"
  if ! printf '%s' "$name" | grep -Eq '^[A-Z]{3}-[a-z0-9]+(-[a-z0-9]+)*$'; then
    err "$dir" "module directory must match {MOD}-{module-slug} (e.g. ORD-order)"
    return
  fi
  code="${name:0:3}"
  if [ ! -f "$dir/README.md" ]; then
    err "$dir" "missing README.md (module page)"
  else
    grep -q "^# $code — " "$dir/README.md" || err "$dir/README.md" "title must be '# $code — {Module name}'"
    for s in "Purpose" "Non-functional requirements"; do
      grep -q "^## $s[[:space:]]*$" "$dir/README.md" || err "$dir/README.md" "missing '## $s' section"
    done
  fi
}

check_story() {
  local file="$1" rel dir module code base id title status sections
  rel="${file#"$SPECS"/}"
  checked=$((checked + 1))

  case "$rel" in
    */*/*) err "$file" "must be exactly {specs}/{module}/{story}.md"; return ;;
    */*) ;;
    *) err "$file" "must be inside a module directory"; return ;;
  esac
  module="${rel%%/*}"
  code="${module:0:3}"
  base="$(basename "$file" .md)"

  if ! printf '%s' "$base" | grep -Eq "^$code-[0-9]{2}-[a-z0-9]+(-[a-z0-9]+)*$"; then
    err "$file" "filename must match $code-{NN}-{slug}.md"
    return
  fi
  id="${base:0:6}"

  if ! has_frontmatter "$file"; then
    err "$file" "missing or unclosed frontmatter"
    return
  fi

  [ "$(field "$file" id)" = "$id" ] || err "$file" "id must be '$id'"
  title="$(field "$file" title)"
  [ -n "$title" ] || err "$file" "title is empty or missing"
  [ -n "$(field "$file" module)" ] || err "$file" "module is empty or missing"
  status="$(field "$file" status)"
  case "$status" in
    draft | approved) ;;
    *) err "$file" "status '$status' must be draft or approved" ;;
  esac

  grep -qx "# $id — $title" "$file" || err "$file" "heading must be '# $id — $title'"

  # Sections: all present, in order, each non-empty.
  sections="$(grep -E '^## ' "$file" | sed 's/^## //; s/[[:space:]]*$//' | paste -sd '|' -)"
  [ "$sections" = "$SECTIONS" ] || err "$file" "sections must be exactly, in order: ${SECTIONS//|/, }"
  local s
  while IFS= read -r s; do
    if grep -qx "## $s" "$file" && [ -z "$(section_body "$file" "$s")" ]; then
      err "$file" "section '$s' is empty (write 'None.')"
    fi
  done < <(printf '%s\n' "$SECTIONS" | tr '|' '\n')

  # User story sentence.
  section_body "$file" "User story" | grep -Eq '^As an? .+, I want .+, so that .+\.$' \
    || err "$file" "user story must be 'As a <role>, I want <capability>, so that <benefit>.'"

  # Business acceptance criteria and acceptance criteria.
  report "$file" < <(awk -v sid="$id" '
    function finish() {
      if (cur != "" && !removed) {
        if (state < 3) print cur ": must have Given, When, and Then in that order"
        if (kind == "AC" && sup == "") print cur ": must start with \"Supports: " sid "-BAC{NN}\""
      }
      if (cur != "" && removed && !reason) print cur ": removed " kind " must state \"Removed: {reason}.\""
      cur = ""
    }
    /^## / {
      finish()
      kind = ""
      if ($0 == "## Business acceptance criteria") kind = "BAC"
      else if ($0 == "## Acceptance criteria") kind = "AC"
      next
    }
    kind == "" || !NF { next }
    /^### / {
      finish()
      if ($0 !~ ("^### " sid "-" kind "[0-9][0-9] — .+")) { print kind " heading must be \"### " sid "-" kind "{NN} — {Title}\": " $0; next }
      cur = substr($0, 5, length(sid) + length(kind) + 3)
      removed = ($0 ~ /\(Removed\)[ \t]*$/); reason = 0; state = 0; sup = ""
      if (seen[cur]++) print cur ": duplicate " kind " ID"
      if (cur <= last[kind]) print cur ": " kind " IDs must be in ascending order"
      last[kind] = cur
      if (!removed) {
        active[kind]++
        if (kind == "BAC") bac[cur] = 1
      } else if (kind == "BAC") gone[cur] = 1
      next
    }
    cur == "" { print "content before the first " kind " heading: " $0; next }
    removed { if ($0 ~ /^Removed: .+\.$/) reason = 1; next }
    kind == "AC" && /^Supports: / {
      if (state != 0 || sup != "") { print cur ": Supports must come once, before Given"; sup = "x"; next }
      sup = substr($0, 11); sub(/[ \t]+$/, "", sup)
      if (sup !~ ("^" sid "-BAC[0-9][0-9]$")) print cur ": Supports must name one business AC of " sid ": " $0
      else { ref[cur] = sup; order[++nref] = cur }
      next
    }
    /^- \*\*(Given|When|Then|And)\*\* / {
      kw = $0; sub(/^- \*\*/, "", kw); sub(/\*\*.*/, "", kw)
      if (kw == "Given") { if (state != 0) print cur ": Given must come first, once"; state = 1 }
      else if (kw == "When") { if (state != 1) print cur ": When must follow Given, once"; state = 2 }
      else if (kw == "Then") { if (state != 2) print cur ": Then must follow When, once"; state = 3 }
      else if (state == 0) print cur ": And must follow Given, When, or Then"
      next
    }
    { print cur ": lines must start with " (kind == "AC" ? "Supports:, " : "") "- **Given**, **When**, **Then**, or **And**: " $0 }
    END {
      finish()
      if (!active["BAC"]) print "must have at least one business acceptance criterion"
      if (!active["AC"]) print "must have at least one acceptance criterion"
      for (i = 1; i <= nref; i++) {
        a = order[i]; b = ref[a]
        if (b in gone) print a ": supports removed business AC " b
        else if (!(b in bac)) print a ": supports unknown business AC " b
        else used[b] = 1
      }
      for (b in bac) if (!(b in used)) print b ": no acceptance criterion supports it"
    }
  ' "$file")

  [ "$(section_body "$file" "Sources")" != "None." ] || err "$file" "Sources must list at least one source"

  # Approval requires no open questions.
  if [ "$status" = approved ] && [ "$(section_body "$file" "Open questions")" != "None." ]; then
    err "$file" "approved story must have 'None.' under Open questions"
  fi
}

# Module directories and duplicate codes.
codes=""
for dir in "$SPECS"/*/; do
  [ -d "$dir" ] || continue
  dir="${dir%/}"
  [ "$(basename "$dir")" = "_global" ] && continue
  check_module "$dir"
  codes="$codes$(basename "$dir" | cut -c1-3)"$'\n'
done
for dup in $(printf '%s' "$codes" | grep -v '^$' | sort | uniq -d); do
  err "$SPECS/." "module code $dup is used by more than one module directory"
done

if [ $# -gt 0 ]; then
  for file in "$@"; do
    case "$file" in
      /*) ;;
      *) [ -f "$file" ] || file="$SPECS/$file" ;;
    esac
    if [ ! -f "$file" ]; then
      printf 'ERROR %s: file not found\n' "$file"
      errors=$((errors + 1))
      continue
    fi
    check_story "$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"
  done
else
  while IFS= read -r file; do
    check_story "$file"
  done < <(find "$SPECS" -type f -name '*.md' ! -name README.md ! -path "$SPECS/_global/*" | sort)
fi

if [ "$errors" -gt 0 ]; then
  printf '\nvalidate: %d error(s) in %d story file(s)\n' "$errors" "$checked"
  exit 1
fi
printf 'validate: OK (%d story file(s))\n' "$checked"
