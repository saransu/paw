---
name: pawspec
description: Turn raw input (vague requirements, meeting summaries, PRDs, example files) into draft paw-spec stories. Extracts candidates with the paw-extractor agent, interviews the user, writes drafts, and reviews them with the paw-spec-reviewer agent.
argument-hint: "[input files or text]"
---

# /pawspec

Turn `$ARGUMENTS` into draft stories in `{vault}/specs`.

## Rules

- Load the `paw-spec` skill first and follow it for every spec decision: format, IDs, interview, status.
- **Never assume.** Ask the user about every conflict, gap, and undecided mapping. Ask with `AskUserQuestion`, at most 4 questions per call.
- Never set `approved`. Never modify `{vault}/input`. Never commit.
- Agents cannot ask the user. Relay their questions; never answer them yourself.

## 1. Resolve input

1. Read `vault` from `## paw` in the project's CLAUDE.md. If missing, follow `paw-spec` Settings.
2. Classify `$ARGUMENTS`:
   - **File paths:** resolve against the current directory, then `{vault}/input`. Stop and report any that do not exist.
   - **Text:** use it as input verbatim.
   - **Empty:** list the files in `{vault}/input` and ask which to use.

## 2. Extract

Spawn the `paw-extractor` agent with: the input file paths, any input text verbatim, and the path `{vault}/specs`.

## 3. Resolve conflicts and gaps

1. Ask the user to resolve every Conflict. A conflict cannot be deferred.
2. Ask about every Gap. The user may answer or defer it; deferred gaps become Open questions in the affected story.
3. Show Not requirements and ask whether any of them is a requirement after all.

## 4. Map to stories

Propose the story list, following `paw-spec` Write stories steps 2–3:

| Story ID | Title | Module | Actor goal | Candidates |
|---|---|---|---|---|

Every candidate must map to a story, or the user must mark it out of scope or dropped. Wait for the user to confirm the list.

## 5. Interview and write

For each story, follow `paw-spec` Write stories steps 4–5. Pre-fill answers from the mapped candidates and show them for confirmation instead of asking again. Carry each candidate's source into Sources.

## 6. Review

1. Spawn the `paw-spec-reviewer` agent with the paths of the stories written in step 5 and the path `{vault}/specs`.
2. Show the findings. Ask the user its questions.
3. Apply only the fixes the user approves, then run the `paw-spec` validator on the changed stories.

## 7. Report

- Stories written: ID, title, path.
- Open questions per story.
- Candidates marked out of scope or dropped.
- Next step: the user reviews and approves each story; approved stories can then be broken into contracts with the `paw-contract` skill.
