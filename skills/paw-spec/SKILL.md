---
name: paw-spec
description: >-
  Write, change, and validate paw specs: one user story per file, grouped by
  module under {vault}/specs, each with Given/When/Then acceptance criteria and
  stable IDs (ORD-01, ORD-01-AC02). Use when the user wants to write, draft, or
  refine a spec, user story, requirement, PRD, or acceptance criteria; turn
  input documents into stories; change an approved story; add non-functional
  requirements; or check specs for format. Also load it whenever another paw
  skill, command, or agent reads specs or their IDs. Triggers: "write a spec
  for order cancellation", "turn this PRD into stories", "add an AC to
  ORD-01", "validate the specs".
---

# paw-spec

Before reading or writing any spec, load [the format](references/format.md). It defines the layout, IDs, story file, acceptance criteria, and status rules.

## Hard rules

1. **Never assume.** Every requirement comes from the user or an input document. Resolve everything missing, ambiguous, or conflicting with the `paw-grill` skill; record items the user defers under Open questions. Record every source under Sources.
2. **Every story has a user story and at least one acceptance criterion** in Given/When/Then format.
3. **IDs are permanent.** Never renumber or reuse a module code, story ID, or AC ID.
4. **Approve only on the user's word.** Set `approved` only when the user explicitly approves that story, Open questions is `None.`, and the validator passes.
5. **Write only after approval of the draft.** Show every new or changed file before writing it.

## Settings

Read `vault` from the `## paw` section of the current project's CLAUDE.md; specs live in `{vault}/specs`. If it is missing, stop, ask the user for the value, and offer to add it to `## paw`.

## Write stories

1. Gather input: the user's request, any files the user names in `{vault}/input`, and the existing module pages and stories the request touches. Read `{vault}/input` only; never modify it.
2. Determine the module. For an existing module, use its code. For a new module, derive the code by the module-code rules, then confirm the module name and code with the user.
3. Split the request into stories: one actor goal per story. Confirm the story list with the user.
4. For each story, interview the user with the `paw-grill` skill, using [the checklist](references/interview.md) as the item list, until every item is resolved or deferred. Propose ACs in Given/When/Then form; the user confirms or corrects each. Record the input file and location, or `User, {date}`, for each answer under Sources.
5. Show each draft: story files from [the story template](assets/story.md), and for a new module its page from [the module template](assets/module.md). Write after the user approves, with `status: draft`.
6. Validate (below) and report: files written, open questions remaining.

## Change an approved story

1. Show the change as a diff. Apply it only after the user approves.
2. Keep IDs stable. A new AC gets the next unused number. A removed AC keeps its heading with ` (Removed)` and a `Removed: {reason}.` line.
3. Search `{contracts}` (from `## paw`, if set) for contracts that reference the changed or removed AC IDs, and list them in the report so they can be superseded.

## Validate specs

1. Run [the validator](scripts/validate.sh) from this skill's directory:

   ```bash
   scripts/validate.sh <specs_dir> [story.md ...]
   ```

   With no files, it checks every module and story. Relative file paths may be given from `<specs_dir>`. It checks layout, module codes, filenames, frontmatter, section order, the user story sentence, AC headings and Given/When/Then order, and that approved stories have no open questions.
2. Check what the script cannot:
   - Each AC tests one behavior with concrete, observable values and no implementation details.
   - Failure paths from [the checklist](references/interview.md) are covered or explicitly out of scope.
   - Referenced story IDs and NFR IDs exist.
3. Report each error with its story or AC ID. Propose fixes; apply only those the user approves.
