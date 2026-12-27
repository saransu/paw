# Contract format

A contract is one atomic task for one service: small enough to implement and verify in one pass. It is not a living interface document.

- Specs define what the system must do.
- Contracts are the ordered changes that deliver it.
- The design tree in `{vault}/design` (the `paw-system-design` skill) is the current state of the API, events, and data model. Never read the current interface from contracts.

## IDs

Story and acceptance criterion IDs are defined by the `paw-spec` skill (e.g. story `ORD-01`, acceptance criterion `ORD-01-AC02`). Load it for the ID rules; never assign spec IDs here.

| ID | Format | Example |
|---|---|---|
| Contract | `{service}/{storyID}-{acID}-{slug}`: the contract's path under `{contracts}` without `.md`, where `{acID}` is the `AC{NN}` part of the acceptance criterion ID. | `api/ORD-01-AC02-create-order-endpoint` |

- Reference contracts only by contract ID.

## Path

`{contracts}/{service}/{storyID}-{acID}-{slug}.md`

- `{service}`: the service that implements the task, as named in the workspace's settings (the `paw-workspace` skill).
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

## Design
The approved design pages this task implements or changes, by path, and what changes on each.

## Interface
Exact schema of an interface with no design page (e.g. a file format or a third-party webhook), including errors.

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
| `depends_on` | Inline list of contract IDs (any service) that must be built first. The `paw-build` skill defines when one is ready to build on. `[]` if none. |
| `supersedes` | Inline list of `done` contract IDs whose interface this contract changes. `[]` if none. |

Sections `## Goal`, `## Implementation`, and `## Verification` are required. `## Design` is present only when the task implements or changes an API endpoint, event, or entity in `{vault}/design`; each page it lists must be `approved`. `## Interface` is present only when the task changes an interface another service uses that has no design page.

## Rules

1. **One service, one task.** A story or AC that spans services gets one contract per service.
2. **Every contract traces to a story.** For internal work (migrations, refactors) with no user-facing story, a technical story with acceptance criteria is added to the spec first.
3. **Interfaces are defined once.** API endpoints, events, and entities are defined on their design pages; other interfaces in the provider's contract. Consumer contracts reference them; they never copy the interface.
4. **Depend only on what must exist first.** A consumer contract does not list the provider's contract in `depends_on` when the interface has an approved design page: both sides build against the page and can run at the same time. List the provider's contract when either holds:
   - The interface has no design page.
   - A `## Verification` item needs the provider running (e.g. an end-to-end test).

   Dependencies on code in the same service (e.g. an endpoint on its migration) are always listed.
5. **Status flow:** `draft` → `approved` → `done`.
   - `approved`: set only on the user's explicit approval of that contract.
   - `done`: set only when the `paw-build` definition of done holds and the user confirms.
   - Readiness for implementation is defined by the `paw-build` skill.
6. **`done` is immutable.** To change what a done contract delivered, write a new contract that lists it in `supersedes`. The superseded contract stays unchanged.
