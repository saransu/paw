---
name: paw-contract
description: >-
  Write and validate paw contracts: atomic, per-service units of work named
  {storyID}-{acID}-{slug}.md under {contracts}/{service}/, each delivering
  acceptance criteria from a spec story. Use when breaking a story into
  per-service tasks, drafting contracts from a spec, checking contracts for
  format or consistency, or changing what a done contract delivered. Also load
  it whenever another paw skill, command, or agent reads or writes contracts.
  Triggers: "write contracts for ORD-01", "break this story into tasks",
  "validate the contracts", "what does the api need to build for this story".
---

# paw-contract

Before reading or writing any contract, load [the format](references/format.md). It defines IDs, paths, fields, sections, and rules.

## Hard rules

1. **Never assume.** Resolve every missing or ambiguous story, acceptance criterion, service owner, or interface detail with the `paw-grill` skill before writing.
2. **Never invent IDs.** Story and acceptance criterion IDs come from the spec (format: the `paw-spec` skill). If the spec lacks them or they do not match the format, stop and ask the user to fix the spec.
3. **Status changes need evidence.** Set `approved` only when the user explicitly approves that contract. Set `done` only when the `paw-build` definition of done holds and the user confirms.
4. **Never edit a `done` contract.** Supersede it instead.

## Settings

Read the `## paw` section of the current project's CLAUDE.md: `service`, `contracts`, `services`, and `vault` (for `{vault}/specs` and `{vault}/design`). If a needed key is missing, stop, ask the user for the value, and offer to add it to `## paw`.

## Write contracts

1. Read the story and its acceptance criteria in `{vault}/specs`.
2. Read existing contracts for that story under `{contracts}/*/`, and any contract they depend on. Do not duplicate work already covered.
3. For each acceptance criterion, determine which services must change. Read those services' code (paths from `services`) when needed to decide.
4. For each API endpoint, event, or entity involved, find its page in `{vault}/design`. It must be `approved`; if it is missing or not approved, stop and report that the design is needed first. For an interface with no design page, identify the provider service; its contract defines the interface. Consumer contracts depend on the provider's contract.
5. Propose the contract list before writing any file:

   | Contract ID | Title | Acceptance criteria | Depends on | Design pages / Interface |
   |---|---|---|---|---|

   Resolve every undecided point (owner, interface shape, error cases, ordering) with the `paw-grill` skill. A contract cannot be written with a deferred item; leave it out of the list instead. Wait for the user's approval of the list.
6. Write each approved contract from [the template](assets/contract.md) with `status: draft`.
7. Validate the written contracts (below) and report.

## Validate contracts

1. Run [the validator](scripts/validate.sh) from this skill's directory:

   ```bash
   scripts/validate.sh <contracts_dir> [contract.md ...]
   ```

   With no files, it checks every contract. Relative file paths may be given from `<contracts_dir>`. It checks paths, IDs, fields, list references, required sections, and that contracts `done` at git `HEAD` are unchanged.
2. Check what the script cannot:
   - Each contract is one task for one service.
   - Each design page listed under Design exists and is `approved`.
   - Each interface without a design page is defined only in the provider's contract; consumers reference it by ID.
   - Every acceptance criterion listed is covered in Goal and mapped in Verification.
   - Contract content matches the current spec.
3. Report each error with its contract ID. Propose fixes; apply only those the user approves.

## Supersede a done contract

1. Confirm with the user what must change and why.
2. Write a new contract for the acceptance criteria that drive the change, listing the old contract ID in `supersedes`.
3. Leave the old contract unchanged.
