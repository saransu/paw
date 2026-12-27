---
name: paw-build
description: >-
  General rules for implementing a paw contract: readiness checks before
  coding, staying in scope, stopping on spec drift, dependency and secret
  rules, which convention skills to load, and the definition of done with the
  evidence it requires. Use whenever implementing, building, coding, or
  reviewing the implementation of a contract, story, or task in a paw project.
  Also load it whenever another paw skill, command, or agent implements or
  reviews code. Triggers: "implement api/ORD-01-AC02-create-order-endpoint",
  "build ORD-01", "is this contract done", "review this implementation".
---

# paw-build

## Hard rules

1. **Ready inputs only.** Never start from half-finished input. Before writing code, confirm all of these; if any fails, stop and list what is missing:
   - The contract is `approved` and passes the `paw-contract` validator.
   - Every contract in its `depends_on` is `done`, or is built in the same run and has passed its wave check, plus its early review if it was marked for one. In a subagent, the caller states which ones.
   - Every story it delivers is `approved` with Open questions `None.`.
   - Every design page under its `## Design` is `approved`.
2. **Contract before code.** Implement only what an approved contract describes. No contract, no code.
3. **Stay in scope.** Change only what the contract requires. Report problems found outside its scope; do not fix them.
4. **Stop on drift.** If implementing shows the spec, a design page, or the contract is wrong or incomplete, stop and report it. Never deviate silently; the fix goes through the spec, design, or contract first.
5. **Never assume.** Resolve every undecided point with the `paw-grill` skill. In a subagent, return the questions to the caller.
6. **New dependencies need approval.** Ask before adding any library, package, or service; state why existing ones do not suffice.
7. **No secrets or personal data in code or logs.** Read secrets and environment-specific values from configuration. Never log secrets, tokens, or personal data.
8. **Existing code vs conventions.** When existing code contradicts a convention skill, ask which to follow, each time.
9. **Brief comments only.** A comment is at most 2 lines; never a paragraph. Comment only what the code cannot say itself. Where a change alters or breaks existing behavior, a comment at that point is acceptable and must cite the contract ID that made the change, e.g. `// api/ORD-04-AC01-order-notes: notes is now required`.
10. **Build to the interface's definition.** When an interface's other side is not built yet, implement and test against its approved design page. Stubs and fixtures match the page exactly: fields, types, and every error. Never guess or add to it; a gap is drift (rule 4).
11. **Never commit.**

## Conventions to load

Load the convention skills for the code the contract touches:

| Code | Skills |
|---|---|
| User interface | `paw-design`, `paw-frontend` |
| Server, workers, database | `paw-backend` |
| Design pages under `## Design` | `paw-system-design` |

If it is unclear which applies, ask.

## Build runs

- When coordinating a run of several contracts, or resuming one, load [the run log](references/run-log.md).
- When checking built stories against the running app, or writing a `## Live check` section, load [the live check](references/live-check.md).

## Definition of done

A contract is done only when all of these hold, each with evidence:

| Check | Evidence |
|---|---|
| Every `## Verification` item passes | The test or check that proves each acceptance criterion, and its result |
| Tests, lint, type check, and build pass | Each command run (from the project's CLAUDE.md) and its result |
| Convention skills are satisfied | Each convention skill's checks, with any exception the user approved |
| No blocking review findings | The independent review's result |
| Business acceptance criteria hold in the running app | The live check's result, or why it was not run |
| Every contract in `depends_on` is `done` | Their status |
| Design pages match the code | Pages updated and Changes entries added per `paw-system-design` |
| New tokens and dependencies reported | Each, with the reason |

Present the evidence to the user. Set the contract `done` only after the user confirms.
