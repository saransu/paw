# Project conventions (`_global/`)

Three pages hold the conventions every endpoint, entity, and event page follows. They are decided once per project, with the user, before any endpoint, entity, or event is designed.

- **Fixed rules** apply to every project. Write them into the page as stated; do not ask.
- **Project decisions** are resolved with the `paw-grill` skill. Offer the listed options; recommend one only with evidence from the project (existing code, framework defaults, the user's earlier projects).
- If the project has existing code that contradicts a fixed rule or a decision, ask the user which to follow, each time.

## `_global/api.md`

Sections, in order:

| Section | Fixed rules | Project decisions |
|---|---|---|
| `## Base URL and versioning` | — | Base path; versioning scheme (URL prefix `/v1`, header, none); what counts as a breaking change. |
| `## Authentication` | Tokens are sent in the `Authorization` header. | Scheme (e.g. `Bearer` JWT); token lifetime and refresh; how permissions are expressed. |
| `## Methods and status codes` | `GET` reads; `POST` creates; `PUT` replaces; `PATCH` partially updates; `DELETE` deletes. `GET` never changes state. | Status codes per outcome (e.g. `201` + `Location` on create, `204` on delete). |
| `## Naming` | Paths use plural nouns for collections. | Path casing (kebab-case recommended); JSON field casing (camelCase or snake_case). |
| `## Data formats` | Dates and times are ISO 8601 in UTC. Money is never a floating-point number. | Money format (integer minor units or decimal string, plus currency field); ID format in URLs and bodies. |
| `## Pagination, filtering, and sorting` | Every list endpoint is paginated. | Pagination style (cursor or offset/limit), defaults and maximums; filter and sort parameter syntax. |
| `## Errors` | One error body format for every endpoint. | Format (RFC 9457 problem details recommended); error code naming; validation error shape. |
| `## Idempotency` | Create and payment endpoints are safe to retry. | Mechanism (e.g. `Idempotency-Key` header), key lifetime, response on replay. |

## `_global/data-model.md`

Sections, in order:

| Section | Fixed rules | Project decisions |
|---|---|---|
| `## Database` | — | Engine and version (field types in entity pages use this engine's physical types). |
| `## Naming` | One convention for tables, columns, indexes, and constraints. | Table naming (plural or singular, case); column case; index and constraint name patterns. |
| `## Primary keys` | Every table has a primary key. | Type (UUID v7, bigint identity, …); exposure in APIs. |
| `## Timestamps` | Stored in UTC. | Standard columns (e.g. `created_at`, `updated_at`); type. |
| `## Money` | Never a floating-point type. | Type and precision (e.g. `numeric(19,4)` or integer minor units); currency column convention. |
| `## Deletion` | — | Default policy (soft or hard); soft-delete column convention. Entities may override with the user's approval. |
| `## Audit` | — | Mechanism when an entity requires audit (audit table, history table, triggers, application events); retention. |
| `## Enums` | — | Representation (native enum, text with check constraint, lookup table). |

## `_global/events.md`

Needed only when the project publishes events. Sections, in order:

| Section | Fixed rules | Project decisions |
|---|---|---|
| `## Transport` | — | Broker or transport; topics or channels per module. |
| `## Naming` | Event names are past-tense facts. | Name format (e.g. `{entity}.{past-tense-verb}`). |
| `## Envelope` | Every event carries a unique ID, its name, its schema version, and when it occurred (ISO 8601, UTC). | Envelope fields and format (e.g. CloudEvents). |
| `## Delivery` | Consumers are idempotent. | Delivery guarantee (at-least-once, …); retry policy; dead-letter handling. |
| `## Ordering` | — | Ordering guarantees; ordering key convention. |
| `## Versioning` | A breaking payload change publishes a new schema version. | Versioning scheme; how long old versions are published. |
