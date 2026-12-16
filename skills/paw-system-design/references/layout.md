# Design tree layout

The design tree holds the current-state UI, API spec, events, and data model. It is the source people read to understand the running system, including when something goes wrong in production. Contracts record changes; the design tree records the result.

## Tree

```
{vault}/design/
├── _global/
│   ├── api.md                   # project-wide API conventions
│   ├── data-model.md            # project-wide data conventions
│   └── events.md                # project-wide event conventions
└── ORD-order/                   # same directory name as {vault}/specs/ORD-order
    ├── README.md                # module design overview
    ├── ui/
    │   ├── README.md            # module UI overview
    │   └── checkout.md          # one page per screen
    ├── api/
    │   ├── README.md            # module API overview
    │   ├── POST-orders.md       # one page per endpoint
    │   └── GET-orders-id.md
    ├── data-model/
    │   ├── README.md            # module ERD
    │   ├── order.md             # one page per entity
    │   └── order-line.md
    └── events/
        ├── README.md            # module events overview
        └── order-created.md     # one page per event
```

- Module directories use the same name as the module's directory in `{vault}/specs`. Module codes and names are owned by the `paw-spec` skill.
- Each `README.md` is the parent page of its directory in Confluence; every other file is a child page.
- Use only Markdown and Mermaid. No sync-tool-specific headers.

## Page types

| Page | Path | Template | Format |
|---|---|---|---|
| API conventions | `_global/api.md` | [global-api.md](../assets/global-api.md) | [conventions.md](conventions.md) |
| Data conventions | `_global/data-model.md` | [global-data-model.md](../assets/global-data-model.md) | [conventions.md](conventions.md) |
| Event conventions | `_global/events.md` | [global-events.md](../assets/global-events.md) | [conventions.md](conventions.md) |
| Module overview | `{module}/README.md` | [module.md](../assets/module.md) | below |
| Module UI overview | `{module}/ui/README.md` | [ui-readme.md](../assets/ui-readme.md) | [ui.md](ui.md) |
| Screen | `{module}/ui/{screen-slug}.md` | [ui.md](../assets/ui.md) | [ui.md](ui.md) |
| Module API overview | `{module}/api/README.md` | [api-readme.md](../assets/api-readme.md) | [api.md](api.md) |
| Endpoint | `{module}/api/{METHOD}-{path-slug}.md` | [endpoint.md](../assets/endpoint.md) | [api.md](api.md) |
| Module ERD | `{module}/data-model/README.md` | [data-model-readme.md](../assets/data-model-readme.md) | [data-model.md](data-model.md) |
| Entity | `{module}/data-model/{entity-slug}.md` | [entity.md](../assets/entity.md) | [data-model.md](data-model.md) |
| Module events overview | `{module}/events/README.md` | [events-readme.md](../assets/events-readme.md) | [events.md](events.md) |
| Event | `{module}/events/{event-slug}.md` | [event.md](../assets/event.md) | [events.md](events.md) |

## Module overview (`{module}/README.md`)

- Title `# {MOD} — {Module name}`.
- `## Overview`: what the module's design covers, linking to its specs module.
- `## Services`: each service that owns endpoints or entities in this module, as named in the workspace's settings (the `paw-workspace` skill).

## Frontmatter

Every page except `README.md` files has frontmatter:

| Field | Pages | Rule |
|---|---|---|
| `title` | all | Matches the page's `#` heading. |
| `status` | all | `draft` or `approved`. |
| `service` | screen, endpoint, entity, event | Owning service (producer, for events), as named in the workspace's settings (the `paw-workspace` skill). |
| `stories` | screen, endpoint, entity, event | Inline list of story IDs that require this page, e.g. `[ORD-01, ORD-03]`. |

Screen, endpoint, and entity pages add their own fields; see [ui.md](ui.md), [api.md](api.md), and [data-model.md](data-model.md).

## Status rules

- New and edited pages are `draft`.
- `approved`: set only on the user's explicit approval, after the validator passes.
- Changing an approved page requires the user's approval of the change. The page stays `approved` after the approved change.
- Contracts may reference only `approved` pages.
- Endpoint, entity, and event pages are designed only after `_global/api.md`, `_global/data-model.md`, or `_global/events.md`, respectively, is `approved`.

## Changes log

Screen, endpoint, entity, and event pages end with `## Changes`: one bullet per implemented change, newest last.

```markdown
## Changes

- 2026-12-16 — api/ORD-01-AC02-create-order-endpoint: created
- 2027-01-08 — api/ORD-04-AC01-order-notes: added `notes` field
```

- Format: `- {YYYY-MM-DD} — {contract ID}: {summary}`.
- Write `None.` until the first contract that implements the page is `done`.
- Add the entry when that contract becomes `done`, so the log shows which change introduced each behavior.
