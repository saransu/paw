# Data model

Understand the business before designing a table. Every entity's behavior is decided by the user, not inferred.

## Business interview

Resolve these with the `paw-grill` skill for each entity, before drafting its page. Use the stories' ACs and business rules to propose options.

**What it is**

- Which real-world thing or event does it record? Who creates it, and who changes it?
- **Classification:** `master` (describes something that exists: customer, product), `transactional` (records an event at a point in time: order, invoice, payment), `reference` (rarely changing lookup: country, currency), or `log` (append-only record of what happened).

**Point-in-time truth** (transactional entities)

- Which values must stay as they were when the event happened, even if their source changes later (price, tax rate, name, address, exchange rate)? Each becomes a snapshot column with its source recorded.
- After creation, which fields may change, and through which states?

**History and audit**

- Is an audit trail required: who changed what, when? For which fields? For how long?
- Should changes be append-only (new rows, never updates) instead of updates in place?

**Scale and access**

- Expected volume: rows per day and total rows after one year.
- Read/write pattern: the queries the application runs, with their filters and sort order. Each becomes an index candidate.
- Concurrency: can two users change the same row at once? How are conflicts resolved (optimistic locking, last write wins, rejection)?

**Lifecycle**

- Deletion: soft or hard; what happens to dependent rows.
- Retention: how long rows are kept; legal requirements.
- Personal data: which fields hold personal or sensitive data.

## Module ERD (`data-model/README.md`)

- Title `# {MOD} — Data model`.
- `## ERD`: one Mermaid `erDiagram` with every entity in the module and its relationships to entities in other modules.

## Entity page

Path: `{module}/data-model/{entity-slug}.md`, where `entity-slug` is the kebab-case entity name (`order-line.md`).

```markdown
---
title: Order line
table: order_lines
service: api
status: draft
stories: [ORD-01]
---

# Order line

## Purpose
One product line within an order, priced at the time the order was placed.

## Behavior
| Aspect | Decision |
|---|---|
| Classification | transactional |
| Snapshot | `unit_price`, `product_name` from `products` at order time |
| Mutability | immutable after the order is `confirmed` |
| Write pattern | updates in place |
| Audit | none |
| Deletion | deleted with its order (cascade) |
| Volume | ~5,000 rows/day; ~2M rows after one year |
| Concurrency | not edited concurrently |
| Retention | 10 years (tax law) |
| Personal data | none |

## Fields
| Column | Type | Null | Default | Description | Source |
|---|---|---|---|---|---|
| id | uuid | no | | Primary key | |
| order_id | uuid | no | | Owning order | |
| unit_price | numeric(19,4) | no | | Price per unit at order time | `products.price` at order time |

## Constraints
| Name | Type | Definition |
|---|---|---|
| order_lines_pkey | primary key | (id) |
| order_lines_order_id_fkey | foreign key | (order_id) → orders(id), on delete cascade |

## Indexes
| Name | Columns | Query it serves |
|---|---|---|
| order_lines_order_id_idx | (order_id) | Load lines of an order |

## Relationships
- Belongs to [Order](order.md).

## Changes

None.
```

| Frontmatter | Rule |
|---|---|
| `table` | Physical table name, following `_global/data-model.md` naming. |

**Rules:**

- Sections are required, in the order above. Write `None.` when empty.
- Every Behavior aspect in the example has a row, decided in the business interview.
- Types are physical types of the database in `_global/data-model.md`.
- Every snapshot column names its source in the Source column.
- Every index names the query it serves. Every query from the business interview is served by an index or noted as not needing one.
- Migrations are implementation, not design; their rules belong to the implementing skill.
