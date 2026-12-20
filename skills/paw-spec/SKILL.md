---
name: paw-spec
description: >-
  Write, change, and validate paw specs: one user story per file, grouped by
  module under {vault}/specs, each with two layers of Given/When/Then
  acceptance criteria — 4–6 business ACs for humans and granular ACs for
  agents to build against — and stable IDs (ORD-01, ORD-01-BAC01,
  ORD-01-AC02). Use when the user wants to write, draft, or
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
2. **Every story has a user story, business ACs, and granular ACs**, all in Given/When/Then format. Every granular AC supports exactly one business AC.
3. **IDs are permanent.** Never renumber or reuse a module code, story ID, business AC ID, or AC ID.
4. **The user decides business ACs; sources decide granular values.** The user confirms each business AC. You may derive granular ACs, but every value in them (limits, states, messages, error outcomes) must come from a source. Ask for any value you would otherwise choose.
5. **Approve only on the user's word.** Set `approved` only when the user explicitly approves that story, Open questions is `None.`, and the validator passes.
6. **Write only after approval of the draft.** Show every new or changed file before writing it.

## Settings

Resolve paths with the `paw-workspace` skill. This skill needs `vault` (for `{vault}/specs`) and `contracts` (if set).

## Write stories

1. Gather input: the user's request, any files the user names in `{vault}/input`, and the existing module pages and stories the request touches. Read `{vault}/input` only; never modify it.
2. Determine the module. For an existing module, use its code. For a new module, derive the code by the module-code rules, then confirm the module name and code with the user.
3. Split the request into stories: one actor goal per story. Confirm the story list with the user.
4. For each story, interview the user with the `paw-grill` skill, using [the checklist](references/interview.md) as the item list, until every item is resolved or deferred. Record the input file and location, or `User, {date}`, for each answer under Sources.
   1. **Business ACs:** propose 4–6 in Given/When/Then form. The user confirms or corrects each.
   2. **Granular ACs:** derive them from the confirmed business ACs, the sources, and the checklist's failure paths. Ask the user for every value no source gives. Show them as one compact table per business AC (`AC ID | Title | Given / When / Then in one line`) for the user to skim, and apply the corrections the user gives.
5. Show each draft: story files from [the story template](assets/story.md), and for a new module its page from [the module template](assets/module.md). Write after the user approves, with `status: draft`.
6. Validate (below) and report: files written, open questions remaining.

## Change an approved story

1. Show the change as a diff. Apply it only after the user approves.
2. Keep IDs stable. A new business AC or AC gets the next unused number. A removed one keeps its heading with ` (Removed)` and a `Removed: {reason}.` line.
   - A changed or new business AC: re-derive its granular ACs as in Write stories step 4.2, and show the granular changes in the same diff.
   - A story with no business ACs: backfill them first. Propose business ACs that group the existing granular ACs, add a `Supports:` line to each, and get the user's confirmation as in Write stories step 4.1.
3. Search `{contracts}` (if set) for contracts that reference the changed or removed AC IDs, and list them in the report so they can be superseded.

## Validate specs

1. Run [the validator](scripts/validate.sh) from this skill's directory:

   ```bash
   scripts/validate.sh <specs_dir> [story.md ...]
   ```

   With no files, it checks every module and story. Relative file paths may be given from `<specs_dir>`. It checks layout, module codes, filenames, frontmatter, section order, the user story sentence, business AC and AC headings and Given/When/Then order, that every AC supports one active business AC and every business AC is supported, and that approved stories have no open questions.
2. Check what the script cannot:
   - Each business AC states a business outcome a stakeholder can confirm, with no exact values or technical terms.
   - Each AC tests one behavior with concrete, observable values and no implementation details.
   - The granular ACs of each business AC cover it completely, including its failure paths.
   - Failure paths from [the checklist](references/interview.md) are covered or explicitly out of scope.
   - Referenced story IDs and NFR IDs exist.
3. Report each error with its story or AC ID. Propose fixes; apply only those the user approves.
