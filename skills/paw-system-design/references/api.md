# API spec

Each endpoint page describes the endpoint as it currently behaves. A person debugging production must be able to answer from it: who may call it, what it accepts, what it returns, how it fails, and what it touches.

Every endpoint follows `_global/api.md`. Do not repeat conventions on endpoint pages; state only what is specific to the endpoint.

## Module API overview (`api/README.md`)

- Title `# {MOD} — API`.
- `## Overview`: the resources the module exposes and the owning services.

## Endpoint page

Path: `{module}/api/{METHOD}-{path-slug}.md`.

- `METHOD`: uppercase HTTP method.
- `path-slug`: the path relative to the base URL, lowercase, with `/` replaced by `-` and braces removed. `/orders/{id}/items` → `GET-orders-id-items.md`.

```markdown
---
title: POST /orders
method: POST
path: /orders
service: api
status: draft
stories: [ORD-01]
---

# POST /orders

## Summary
Create an order from the customer's cart. Delivers ORD-01-AC01, ORD-01-AC02.

## Authorization
Signed-in customer. Permission: `orders:create`.

## Request
**Headers**
| Name | Required | Description |
|---|---|---|
| Idempotency-Key | yes | Per `_global/api.md` |

**Body**
| Field | Type | Required | Constraints | Description |
|---|---|---|---|---|
| items | array | yes | 1–50 items | Lines to order |
| items[].productId | string (uuid) | yes | existing product | |
| items[].quantity | integer | yes | 1–99 | |

**Example**
    { "items": [{ "productId": "…", "quantity": 2 }] }

## Responses
| Status | When | Body |
|---|---|---|
| 201 | Order created | Order object; `Location` header |

## Errors
| Status | Code | When | Client action |
|---|---|---|---|
| 409 | OUT_OF_STOCK | An item has insufficient stock | Show the item; let the user change quantity |
| 422 | VALIDATION_FAILED | Body fails a constraint | Fix the listed fields |

## Behavior
- Side effects: empties the cart; emits `order.created`.
- Idempotent per `Idempotency-Key` for 24 hours.

## Data access
| Entity | Access |
|---|---|
| [Order](../data-model/order.md) | insert |
| [Order line](../data-model/order-line.md) | insert |
| Cart (PAY-payment) | read, delete |

## Changes

None.
```

| Frontmatter | Rule |
|---|---|
| `method` | Uppercase HTTP method; matches the filename. |
| `path` | Path relative to the base URL; its slug matches the filename. |

**Rules:**

- Sections are required, in the order above. Write `None.` when empty.
- Every AC the endpoint delivers is named in Summary.
- Every failure path in those ACs has a row in Errors.
- Data access lists every entity read or written, linking its entity page, and every other service or external system called.
- The method matches its semantics in `_global/api.md`.
