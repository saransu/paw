# Events

Each event page describes an event as it is currently published. A person debugging production must be able to answer from it: what triggers it, what it carries, who consumes it, and how delivery behaves.

Every event follows `_global/events.md`. Do not repeat conventions on event pages; state only what is specific to the event.

## Module events overview (`events/README.md`)

- Title `# {MOD} — Events`.
- `## Overview`: the events the module publishes and their producing services.

## Event page

Path: `{module}/events/{event-slug}.md`, where `event-slug` is the event name with `.` replaced by `-` (`order.created` → `order-created.md`).

```markdown
---
title: order.created
service: api
status: draft
stories: [ORD-01]
---

# order.created

## Summary
An order was created. Delivers ORD-01-AC03.

## Trigger
Published after the order and its lines are committed by [POST /orders](../api/POST-orders.md).

## Payload
| Field | Type | Required | Description |
|---|---|---|---|
| orderId | string (uuid) | yes | Created order |
| totalAmount | string (decimal) | yes | Per `_global/api.md` money format |

**Example**
    { "orderId": "…", "totalAmount": "120.00" }

## Consumers
| Service | Action | On failure |
|---|---|---|
| worker | Sends the confirmation email | Retries per `_global/events.md`; then dead-letter |

## Delivery
- Ordering key: `orderId`.
- Consumers deduplicate by event ID.

## Changes

None.
```

**Rules:**

- The event name is a past-tense fact in the form set by `_global/events.md`; `title` is the event name.
- `service` is the producing service.
- Sections are required, in the order above. Write `None.` when empty.
- Every consumer is listed with what it does and what happens when it fails.
