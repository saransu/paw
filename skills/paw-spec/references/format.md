# Spec format

Specs define what the system must do. They are plain Markdown, one file per Confluence page, so the tree can be synced to the project's knowledge base without restructuring.

## Layout

```
{vault}/specs/
├── _global/
│   └── non-functional.md        # system-wide NFRs
├── ORD-order/                   # one directory per module
│   ├── README.md                # module page: purpose + module NFRs
│   ├── ORD-01-create-order.md   # one file per story
│   └── ORD-02-cancel-order.md
└── PAY-payment/
    ├── README.md
    └── PAY-01-pay-by-card.md
```

- Module directory: `{MOD}-{module-slug}`, e.g. `ORD-order`, `SAL-sale-order`.
- Story file: `{storyID}-{slug}.md`, e.g. `ORD-01-create-order.md`.
- Slugs are kebab-case (`a-z`, `0-9`, `-`).
- Confluence mapping: each directory's `README.md` is the parent page; each story file is a child page.
- Use only Markdown and Mermaid. No sync-tool-specific headers.

## IDs

| ID | Format | Example |
|---|---|---|
| Module code | `{MOD}`: three uppercase letters. | `ORD` |
| Story | `{MOD}-{NN}`: two digits, incremented per module. | `ORD-01` |
| Business acceptance criterion | `{storyID}-BAC{NN}`: two digits, incremented per story. | `ORD-01-BAC01` |
| Acceptance criterion | `{storyID}-AC{NN}`: two digits, incremented per story. | `ORD-01-AC02` |
| Global NFR | `NFR-{NN}` | `NFR-03` |
| Module NFR | `{MOD}-NFR-{NN}` | `ORD-NFR-01` |

**Module codes:**

- Take the first three letters of the module name, ignoring spaces and punctuation (`Sale Order` → `SAL`).
- A module keeps its code permanently. Before assigning a code to a new module, collect the codes already used by module directories in `{vault}/specs`. If the new module's first three letters are taken, keep its first two letters and replace the third with each following letter of its name, in order, until the code is unused (`Payout` after `Payment` → `PAO`). If every option is taken, ask the user for a code.

**Numbering:**

- Assign the next unused number. Never renumber or reuse an ID, including IDs of removed business and granular acceptance criteria.
- When a module reaches story `99`, split the module into smaller modules, each with its own code. Never widen `NN` to three digits.

## Story file

Copy [the story template](../assets/story.md).

```markdown
---
id: ORD-01
title: Create order
module: Order
status: draft
---

# ORD-01 — Create order

## User story

As a signed-in customer, I want to place an order for the items in my cart, so that I can buy them in one checkout.

## Business acceptance criteria

### ORD-01-BAC01 — Customer checks out the cart

- **Given** a signed-in customer with items in the cart
- **When** the customer places the order
- **Then** the order is recorded and the cart is ready for the next purchase

## Acceptance criteria

### ORD-01-AC01 — Create order with valid items

Supports: ORD-01-BAC01

- **Given** a signed-in customer with 2 items in the cart
- **And** every item is in stock
- **When** the customer submits the order
- **Then** an order is created with status `pending`
- **And** the cart is emptied

### ORD-01-AC02 — Reject out-of-stock items (Removed)

Removed: stock is now checked in ORD-03.

## Business rules

- An order holds at most 50 line items.

## Out of scope

- Guest checkout.

## Dependencies

- PAY-01: payment is taken after the order is created.

## Non-functional requirements

- NFR-02, ORD-NFR-01

## Open questions

None.

## Sources

- `{vault}/input/kickoff-notes.md` — "Checkout" section
- User, 2026-12-16
```

| Field | Rule |
|---|---|
| `id` | Equals the story ID in the filename. |
| `title` | Short summary; matches the `#` heading after the ID. |
| `module` | Module name, as in the module page title. |
| `status` | `draft` or `approved`. |

**Sections** — all required, in this order. Write `None.` when a section has no content.

| Section | Content |
|---|---|
| `## User story` | One sentence: `As a <role>, I want <capability>, so that <benefit>.` |
| `## Business acceptance criteria` | Business ACs for human readers, in the format below. |
| `## Acceptance criteria` | Granular ACs that agents build and test against, in the format below. |
| `## Business rules` | Rules that apply across ACs: limits, calculations, permissions. |
| `## Out of scope` | What this story explicitly does not cover. |
| `## Dependencies` | Story IDs, modules, or external systems this story relies on. |
| `## Non-functional requirements` | IDs of the global and module NFRs that apply. |
| `## Open questions` | Unresolved items, one per bullet. Must be `None.` before approval. |
| `## Sources` | Where the requirements came from, one per bullet: an input file with its location (heading, line range, or timestamp), or `User, YYYY-MM-DD` for answers given in conversation. Never `None.` |

## Two layers of acceptance criteria

A story has two layers:

| Layer | Section | For | Size |
|---|---|---|---|
| Business ACs | `## Business acceptance criteria` | Humans: the outcomes the business signs off | Aim for 4–6 per story |
| Granular ACs | `## Acceptance criteria` | Agents: what contracts, design pages, and tests deliver | As many as the behavior needs |

- Every granular AC supports exactly one business AC. Every active business AC is supported by at least one active granular AC.
- The granular ACs of a business AC together cover it completely, including its failure paths.
- Contracts, design pages, and code reference granular AC IDs only. Business AC IDs never appear outside the specs.

## Business acceptance criteria

```markdown
### {storyID}-BAC{NN} — {Title}

- **Given** {business situation}
- **When** {what the actor or system does}
- **Then** {business outcome}
```

- The same Given/When/Then rules as granular ACs (below), written at business level: an outcome a stakeholder can confirm without reading code or the granular ACs.
- No exact values, status codes, field names, or technical terms. Those belong in granular ACs.
- Aim for 4–6 per story. Fewer is fine for a small story; more than 6 usually means the story should be split.
- To remove a business AC, follow the same rule as a granular AC. Every granular AC that supported it must first be moved to another business AC or removed.

## Acceptance criteria

```markdown
### {storyID}-AC{NN} — {Title}

Supports: {storyID}-BAC{NN}

- **Given** {precondition}
- **And** {more precondition}
- **When** {single action or event}
- **Then** {observable outcome}
- **And** {more outcome}
```

- A `Supports:` line naming one active business AC of the same story comes first, before `Given`.
- Exactly one `Given`, one `When`, and one `Then`, in that order. `And` extends the clause before it.
- Each AC tests one behavior. Split an AC that needs two `When`s.
- Use concrete, observable values (`status pending`, `HTTP 409`, `2 items`). No implementation details (tables, classes, frameworks).
- Cover failure paths as their own ACs: invalid input, missing permission, conflicts, limits, empty states.
- To remove an AC, keep its heading, append ` (Removed)`, and replace its body, including `Supports:`, with `Removed: {reason}.` Contracts that reference it must still resolve.

## Module page (`README.md`)

Copy [the module template](../assets/module.md). Sections:

| Section | Content |
|---|---|
| `# {MOD} — {Module name}` | Title. |
| `## Purpose` | What the module is responsible for. |
| `## Non-functional requirements` | Module NFRs as `### {MOD}-NFR-{NN} — {Title}` with a measurable requirement, or `None.` |

## Global NFRs (`_global/non-functional.md`)

Title `# Non-functional requirements`, then each NFR as `### NFR-{NN} — {Title}` with a measurable requirement (e.g. "p95 response time under 300 ms at 100 requests/s").

## Status rules

- New and edited stories are `draft`.
- A story without business ACs fails validation. Add them, through Change an approved story, the next time the story is touched.
- `approved`: set only on the user's explicit approval, when Open questions is `None.` and the validator passes.
- Changing an approved story requires the user's approval of the change. IDs stay stable; the story stays `approved` after the approved change.
