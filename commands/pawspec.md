---
name: pawspec
description: Turn raw input (vague requirements, meeting summaries, PRDs, example files) into draft paw-spec stories. Extracts candidates with the paw-extractor agent, interviews the user, writes drafts, and reviews them with the paw-spec-reviewer agent.
argument-hint: "[input files or text]"
---

# /pawspec

Turn `$ARGUMENTS` into draft stories in `{vault}/specs`.

## Rules

- Load the `paw-spec` skill first and follow it for every spec decision: format, IDs, interview, status.
- **Never assume.** Resolve every conflict, gap, and undecided mapping with the `paw-grill` skill.
- Never set `approved`. Never modify `{vault}/input`. Never commit.
- Agents cannot ask the user. Resolve their questions with `paw-grill`; never answer them yourself.

## 1. Resolve input

1. Resolve paths with the `paw-workspace` skill.
2. Classify `$ARGUMENTS`:
   - **File paths:** resolve against the current directory, then `{vault}/input`. Stop and report any that do not exist.
   - **Text:** use it as input verbatim.
   - **Empty:** list the files in `{vault}/input` and ask which to use.

## 2. Extract

Spawn the `paw-extractor` agent with: the absolute input file paths, any input text verbatim, and the absolute specs directory.

## 3. Resolve conflicts and gaps

Resolve these with `paw-grill`, using the extractor's IDs:

1. Every Conflict. A conflict cannot be deferred.
2. Every Gap. The user may answer or defer it; deferred gaps become Open questions in the affected story.
3. Every Not requirements item: is any of them a requirement after all?

## 4. Map to stories

Propose the story list, following `paw-spec` Write stories steps 2–3:

| Story ID | Title | Module | Actor goal | Candidates |
|---|---|---|---|---|

Every candidate must map to a story, or the user must mark it out of scope or dropped. Wait for the user to confirm the list.

## 5. Interview and write

For each story, follow `paw-spec` Write stories steps 4–5: the user confirms the business ACs one by one, then skims the derived ACs. Pre-fill answers from the mapped candidates and show them for confirmation instead of asking again. Carry each candidate's source into Sources.

## 6. Review

1. Spawn the `paw-spec-reviewer` agent with the absolute paths of the stories written in step 5 and the absolute specs directory.
2. Show the findings. Resolve its questions with `paw-grill`.
3. Apply only the fixes the user approves, then run the `paw-spec` validator on the changed stories.

## 7. Report

- Stories written: ID, title, path, and counts of business ACs and ACs.
- Open questions per story.
- Candidates marked out of scope or dropped.
- Next step: the user reviews and approves each story, then plans approved stories with `/pawplan`.
