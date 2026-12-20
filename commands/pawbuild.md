---
name: pawbuild
description: Implement approved paw contracts — readiness check, waves in dependency order with parallel paw-implementer agents (model sized per contract), one independent paw-code-reviewer pass per wave with full checks, fix loop, and a done gate with evidence for the user to confirm.
argument-hint: "[story IDs or contract IDs]"
---

# /pawbuild

Implement the contracts in `$ARGUMENTS` until each is `done`.

## Rules

- Load the `paw-build` and `paw-contract` skills first and follow them; their readiness check and definition of done are this command's gates.
- **Never assume.** Ask every question an agent returns with the `paw-grill` skill. Never answer an agent's question yourself.
- **Parallel across repos, sequential within one.** Contracts for different repos may run at the same time; contracts for the same repo run one after another, so implementers never edit the same working tree at once.
- Only the user approves exceptions, new dependencies, and `done`.
- Never commit.

## 1. Resolve the contracts

1. Resolve paths with the `paw-workspace` skill. In parent mode, the parent's `## paw` applies to every repo.
2. Resolve `$ARGUMENTS`: story IDs expand to all their contracts in every service. If empty, list `approved` contracts that are not `done` and ask which to build.
3. Run the `paw-build` readiness check on each contract. A `depends_on` contract that is in this run counts as ready-later. If any check fails, stop and list what is missing; planning is finished with `/pawplan` first.

## 2. Plan the waves

Order the contracts into waves by `depends_on`. Choose a model for each:

- **sonnet:** small and fully specified — a single migration, an endpoint or screen that follows an existing pattern closely, a small change to existing code.
- **opus:** everything else — new patterns, business rules spanning several entities, concurrency, complex UI state, or any contract that touches several layers.

Show the plan and confirm it with the user:

| Wave | Contract | Repo | Model | Why this model |
|---|---|---|---|---|

## 3. Implement a wave

1. Spawn one `paw-implementer` per contract in the wave, in a single message, with the chosen model: contract ID and the absolute contracts, specs, and design directories and repo path, resolved per `paw-workspace`. Contracts for the same repo go in separate, sequential spawns. Implementers run only their own tests; the full checks run once in the wave review.
2. For each report:
   - **Questions:** ask the user, then send the answers to the same implementer and let it continue.
   - **Blockers:** readiness or drift stops that contract. Report it to the user; drift is fixed in the spec, design, or contract with its owning skill before the contract is resumed.

## 4. Review the wave

Start once every implementer in the wave has reported `implemented` or been stopped by a blocker.

1. Spawn one `paw-code-reviewer` for the whole wave with the absolute contracts, specs, and design directories and, for each implemented contract, its ID, repo path, and changed files.
2. Send each blocking finding to the implementer of the contract it names. A finding that names no contract (such as a failed repo-wide check) goes to the implementer of the contract that changed the failing code; if that is unclear, ask the user. Implementers in the same repo fix one after another.
3. Review again with a new `paw-code-reviewer` given only the contracts that changed in the fix, plus the full checks of their repos. After 3 rounds with blocking findings left, stop and ask the user how to proceed.
4. Show suggestions to the user; send only the approved ones to the matching implementer.
5. Ask the user the reviewer's questions.

## 5. Done gate

For each contract with no blocking findings:

1. Present the `paw-build` definition-of-done evidence from the implementer's report and the wave review: tests, lint, type check, and build come from the reviewer's full checks, plus new tokens, new dependencies, and out-of-scope findings.
2. When the user confirms, set the contract to `done` (the `paw-contract` skill) and record it in its design pages (the `paw-system-design` skill: Record a done contract).

Start the next wave once every contract its contracts depend on is `done`.

## 6. Report

- Contracts done, and contracts stopped with their blockers.
- Design pages updated.
- Out-of-scope findings, for the user to plan separately.
- Per repo, the changed files and a proposed Conventional Commits message citing the contract IDs. The user commits.
