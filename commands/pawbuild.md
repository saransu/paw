---
name: pawbuild
description: Implement approved paw contracts — readiness check, waves in dependency order with parallel paw-implementer agents, a quick automated check between waves, early review of risky contracts, one paw-code-reviewer per repo after the last wave, a live check of the running app when possible, and one done gate for the user. Resumes an interrupted run.
argument-hint: "[story IDs or contract IDs]"
---

# /pawbuild

Implement the contracts in `$ARGUMENTS` until each is `done`:

```
plan → waves (implement → wave check → early review) → repo reviews → live check → done gate
```

## Rules

- Load the `paw-build` and `paw-contract` skills first and follow them; their readiness check and definition of done are this command's gates.
- **Never assume.** Ask every question an agent returns with the `paw-grill` skill. Never answer an agent's question yourself.
- **Never two implementers on one file.** Contracts for different repos run in parallel. Contracts for the same repo run in parallel only when step 2 puts them in the same batch, at most 3 at a time per repo. Fixes in the same repo run in parallel only if the files they touch do not overlap.
- **Keep the run log current**, per the `paw-build` run log reference.
- **Do not wait for the user between waves.** Interrupt only for questions, blockers, new dependencies, and exceptions. The user may confirm or reject a contract at any time.
- Only the user approves exceptions, new dependencies, and `done`.
- Never commit.

## Sending work back

Used by every step that returns findings or failures.

1. Send each to the implementer of the contract it names, or, if it names none, of the contract that changed the failing code. If that is unclear, ask the user. If that implementer is no longer available, spawn a new one with the findings and the contract's changed files.
2. After 3 rounds on the same contract in the same step, stop and ask the user how to proceed.
3. **Rejected contract:** stop every contract in the run that depends on it, directly or indirectly. Once it is fixed, have their implementers recheck and rework them.

## 1. Resolve the contracts

1. Resolve paths with the `paw-workspace` skill. In parent mode, the parent's `## paw` applies to every repo.
2. If an `active` run log exists, show its state and ask whether to resume it. To resume, follow the reference's Resume section and continue at the step the stages call for. To abandon it, set it to `finished` with a note.
3. Resolve `$ARGUMENTS`: story IDs expand to all their contracts in every service. If empty, list `approved` contracts that are not `done` and ask which to build.
4. Run the `paw-build` readiness check on each contract. A `depends_on` contract that is in this run counts as ready-later. If any check fails, stop and list what is missing; planning is finished with `/pawplan` first.
5. If a contract that is not `done` has a `depends_on` entry the `paw-contract` dependency rules do not require, list it and ask the user whether to remove it. Remove only the entries the user approves.
6. For a new run, check `git status` in each repo. If there are uncommitted changes, list them and ask the user whether to commit them first or continue; if they continue, those files are recorded in the run log.

## 2. Plan the waves

Order the contracts into waves by `depends_on`.

For each contract, read its Implementation section, its design pages, and the affected code, and list its **file set**: every file or directory it is expected to create or change, tests included. Within a wave, split the contracts of each repo into batches. Two contracts of the same repo go in different batches when any of these holds:

- Their file sets overlap, or a file set cannot be predicted.
- Both change migrations, dependency manifests or lockfiles, generated code, or shared configuration.
- Their tests use a shared resource that cannot serve two runs at once (e.g. one test database or a fixed port).

Mark a contract for **early review** when it changes a migration, authentication, authorization, or payments, or when two or more contracts in the run depend on it.

Choose a model for each contract:

- **sonnet:** small and fully specified — a single migration, an endpoint or screen that follows an existing pattern closely, a small change to existing code.
- **opus:** everything else — new patterns, business rules spanning several entities, concurrency, complex UI state, or any contract that touches several layers.

Show the plan, and whether a live check is possible (the `paw-build` live check reference) with the commands it would run. Confirm both with the user, then write the run log.

| Wave | Batch | Contract | Repo | File set | Early review | Model | Why this model |
|---|---|---|---|---|---|---|---|

## 3. Run each wave

### Implement

1. Spawn one `paw-implementer` per contract in the first batch of every repo, in a single message, with the chosen model. Give each its contract ID, its file set, whether other implementers are working in the same repo, whether partial changes exist from an earlier attempt, which of its `depends_on` contracts are ready through this run, and the absolute contracts, specs, and design directories and repo path, resolved per `paw-workspace`. Start a repo's next batch when its current batch has finished, without waiting for other repos.
2. For each report:
   - **Questions:** ask the user, then send the answers to the same implementer and let it continue.
   - **Blockers:** readiness or drift stops that contract. Report it to the user; drift is fixed in the spec, design, or contract with its owning skill before the contract is resumed. If the fix changes a design page, also stop every contract in this run that references that page, and resume each against the approved new version; one already implemented goes back to its implementer, and one already `done` is superseded per `paw-contract`.
   - **File outside the file set:** if no unfinished contract in the current batch has that file, add it to the set and let the implementer continue. Otherwise resume the implementer once that contract has finished.
   - **Failure in another contract's files:** once the batch has finished, have the implementer re-run its checks.

### Wave check

Once every contract in the wave is implemented or blocked, run the type check, lint, and test commands from each changed repo's CLAUDE.md yourself, repos in parallel. Send failures back and re-run until they pass. Ask the user instead when:

- The failure is in code no contract in this run changed. Record an accepted failure in the run log and do not raise it again.
- The failure comes from a blocked contract's partial changes: ask whether to remove them or resolve the blocker first.

### Early review

If the wave has contracts marked for early review, spawn one `paw-code-reviewer` for them, as in step 4 but with no checks to run. Send blocking findings back, repeat the wave check for the repos that changed, and review the changed contracts again.

### Continue

Show a short summary of the wave, then start the next wave without waiting for a reply. Leave out contracts that depend on a blocked one; add them to a later wave when it is resolved.

## 4. Review each repo

Start once no wave is left to run.

1. Spawn one `paw-code-reviewer` per changed repo, in a single message. Split a repo with more than 8 contracts to review into several reviewers by story. Give each:
   - the absolute contracts, specs, and design directories, the repo path, its base commit, and the files that were uncommitted at the start;
   - the contracts to review: ID and changed files. Leave out contracts already `reviewed`, but list them as context;
   - for each interface these contracts consume, the provider's contract ID and repo path;
   - the checks to run: the repo's full checks, including build and coverage. When a repo is split, give them to one reviewer only;
   - accepted failures from the run log.
2. Ask the user the reviewers' questions. Send blocking findings back.
3. Review again with a new `paw-code-reviewer` per repo that changed, given only the contracts that changed and the repo's full checks.
4. Show suggestions to the user once, together; send back only the approved ones, then repeat item 3 for them.

## 5. Live check

Skip this step if step 2 found it is not possible. Follow the `paw-build` live check reference.

1. Run `setup` and `start`, where set, and wait for `ready`.
2. Spawn one `paw-live-checker` with the absolute specs, design, and contracts directories, the repo paths, the live check settings, and the business acceptance criteria of every story that qualifies.
3. Send failures back. Then review the changed contracts as in step 4 item 3, restart the app, and check only the failed criteria again.
4. Stop the processes you started.

## 6. Done gate

1. Present the `paw-build` definition-of-done evidence for every `reviewed` contract together, grouped by story. Include the live check results or why it did not run, criteria to check by hand, interfaces no review compared on both sides, new tokens and dependencies, and accepted failures.
2. For each contract the user confirms, in dependency order, set it to `done` (the `paw-contract` skill) and record it in its design pages (the `paw-system-design` skill: Record a done contract).
3. Handle each rejected contract per Sending work back, then repeat steps 4–6 for what changed.

## 7. Report

Set the run log to `finished` if no contract is left to resume; otherwise leave it `active`. Then report:

- Contracts done, and contracts stopped with their blockers.
- Design pages updated.
- Business criteria not checked live, and interfaces not yet checked against their other side.
- Out-of-scope findings, for the user to plan separately.
- Per repo, the changed files and a proposed Conventional Commits message citing the contract IDs. The user commits.
