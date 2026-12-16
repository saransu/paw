# UI

Each UI page records the approved design of one screen: the UX decisions behind it, the chosen mockup, what was rejected and why, the components and tokens it uses, and the data it needs. Implementers and reviewers check the built screen against it; API design reads its data needs.

## Module UI overview (`ui/README.md`)

- Title `# {MOD} — UI`.
- `## Overview`: the module's screens and the frontend services that own them.

## Screen page

Path: `{module}/ui/{screen-slug}.md`, where `screen-slug` is the kebab-case screen name (`checkout.md`, `order-detail.md`).

```markdown
---
title: Checkout
service: web
status: draft
stories: [ORD-01]
mockup: https://claude.ai/artifact/…
---

# Checkout

## Summary
Review the cart and place the order. Delivers ORD-01-AC01, ORD-01-AC02.

## UX
| Aspect | Decision |
|---|---|
| Users | Signed-in customers; occasional; desktop and mobile |
| Primary task | Confirm the cart and place the order in under a minute |
| Data and input size | 1–5 lines typical, 50 max; product names up to 120 characters |
| At a glance | Order total and the Place order button |
| Feedback and safety | Removing a line is undoable for 5 seconds; no confirmation dialog |

## Mockup
Option B, "Single column with sticky summary". Chosen because the order summary stays visible while editing quantities.

## Rejected options
- Option A, "Two-step wizard": an extra step for a short form.
- Option C, "Split view": cramped below 1280px.

## Components
| Component | Source | Status |
|---|---|---|
| Button | `src/components/Button.tsx` | reused |
| CartLine | — | new |

## Tokens
None.

## Data needs
| Data / action | Fields | For AC |
|---|---|---|
| Cart lines | product name, unit price, quantity, line total | ORD-01-AC01 |
| Place order | items (productId, quantity) | ORD-01-AC01 |

## Changes

None.
```

| Frontmatter | Rule |
|---|---|
| `service` | Frontend service that owns the screen, as named in the workspace's settings (the `paw-workspace` skill). |
| `mockup` | URL of the approved mockup artifact. |

**Rules:**

- Sections are required, in the order above. Write `None.` when empty.
- UX has one row per aspect in the example, each decided in the `paw-mockup` UX interview.
- Tokens lists every token added to the theme for this screen: name, value, and why no existing token fits.
- Data needs lists every piece of data the screen shows and every action it takes. Every row is served by an endpoint page once the API is designed.
