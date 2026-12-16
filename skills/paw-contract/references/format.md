# Contract format

A contract is one atomic task for one service: small enough to implement and verify in one pass. It is not a living interface document.

- Specs define what the system must do.
- Contracts are the ordered changes that deliver it.
- The code is the source of truth for the current state. For the current interface, read the code or its schema (e.g. OpenAPI), not the contracts.

## IDs

IDs are assigned in the spec and used everywhere.

| ID | Format | Example |
|---|---|---|
| Story | `{MOD}-{NN}`: `MOD` is the first three letters of the module name, uppercase; `NN` is two digits, incremented per module. | `ORD-01` |
| Acceptance criterion | `AC{NN}`: two digits, numbered per story. Written in full as `{storyID}-AC{NN}`. | `ORD-01-AC02` |
| Contract | `{service}/{storyID}-{acID}-{slug}`: the contract's path under `{contracts}` without `.md`. | `api/ORD-01-AC02-create-order-endpoint` |

- Module codes use the letters of the module name only, ignoring spaces and punctuation (`Sale Order` → `SAL`).
- A module keeps its code permanently. Before assigning a code to a new module, collect the codes already used by story IDs in `{vault}/specs`. If the new module's first three letters are taken, keep its first two letters and replace the third with each following letter of its name, in order, until the code is unused (`Payout` after `Payment` → `PAO`). If every option is taken, ask the user for a code.
- When a module reaches story `99`, split the module into smaller modules, each with its own code. Never widen `NN` to three digits.
- Reference contracts only by contract ID.

## Path

`{contracts}/{service}/{storyID}-{acID}-{slug}.md`

- `{service}`: the service that implements the task, as named in `## paw`.
- `{acID}`: the acceptance criterion the contract delivers. If it delivers several from the same story, use the lowest and list all in `acceptance_criteria`. A contract never spans stories.
- `{slug}`: kebab-case summary (`a-z`, `0-9`, `-`). Contracts for the same AC in the same service are distinguished by slug only; order them with `depends_on`.

## File

Copy [the template](../assets/contract.md).

```markdown
---
id: api/ORD-01-AC02-create-order-endpoint
title: Create order endpoint
service: api
status: draft
acceptance_criteria: [ORD-01-AC02]
depends_on: [api/ORD-01-AC01-add-orders-table]
supersedes: []
---

## Goal
What this task delivers toward its acceptance criteria.

## Interface
Exact request/response, event payload, or schema, including errors.

## Implementation
What to build in this service.

## Verification
Tests or checks that confirm it is done, each mapped to an acceptance criterion ID.
```

| Field | Rule |
|---|---|
| `id` | Equals the contract ID derived from the path. |
| `title` | Short imperative summary. |
| `service` | Equals the `{service}` directory. |
| `status` | `draft`, `approved`, or `done`. |
| `acceptance_criteria` | Inline list, at least one. All from the filename's story; includes the filename's AC, which is the lowest. |
| `depends_on` | Inline list of contract IDs (any service) that must be `done` first. `[]` if none. |
| `supersedes` | Inline list of `done` contract IDs whose interface this contract changes. `[]` if none. |

Sections `## Goal`, `## Implementation`, and `## Verification` are required. `## Interface` is present only when the task changes an interface another service uses.

## Rules

1. **One service, one task.** A story or AC that spans services gets one contract per service.
2. **Every contract traces to a story.** For internal work (migrations, refactors) with no user-facing story, a technical story with acceptance criteria is added to the spec first.
3. **Interfaces are defined once, by the provider.** Consumer contracts reference the provider's contract by ID and list it in `depends_on`; they never copy the interface.
4. **Status flow:** `draft` → `approved` → `done`.
   - `approved`: set only on the user's explicit approval of that contract.
   - `done`: set only after the contract's Verification passes.
   - Implement only `approved` contracts whose `depends_on` are all `done`.
5. **`done` is immutable.** To change what a done contract delivered, write a new contract that lists it in `supersedes`. The superseded contract stays unchanged.
