---
name: paw-backend
description: >-
  Backend coding conventions for paw projects: adapter pattern for every
  external system, layered separation of concerns (controllers, services,
  repositories, adapters), 100% unit test coverage, validation at the
  boundary, one error format, idempotency, transaction boundaries, structured
  logging, and safe database migrations. Use when writing, refactoring, or
  reviewing server, worker, or database code: endpoints, business logic,
  persistence, integrations, event handlers, or migrations. Triggers: "build
  the create order endpoint", "add a migration", "integrate the payment
  provider", "review the backend code".
---

# paw-backend

Endpoints, events, and entities are implemented exactly as their approved pages in `{vault}/design` describe (the `paw-system-design` skill). Load [the migration rules](references/migrations.md) before writing or reviewing any migration.

## Hard rules

1. **Adapters for every external system.** Database, HTTP APIs, queues, file storage, email, payment providers, and the clock are reached only through an interface the service layer defines. Adapters implement those interfaces; services never import a client, driver, or SDK directly.
2. **Layers with one job each.** Dependencies point inward: controllers → services → repository and adapter interfaces.

   | Layer | Does | Never |
   |---|---|---|
   | Controllers (handlers, consumers) | Parse and validate input, call one service operation, map results and errors to responses | Business rules, persistence |
   | Services | Business rules and orchestration; own transaction boundaries | Transport details (HTTP status, headers), SQL or driver calls |
   | Repositories | Persistence of entities | Business rules |
   | Adapters | Talk to one external system | Business rules |

   Use the project's names for these layers.
3. **100% unit test coverage.** 100% statement coverage, as Go's `go test -cover` reports it; in other languages, the equivalent statement or line metric of the project's coverage tool. Exclude generated code only. Adapters are covered by unit tests with their client or driver mocked.
4. **Never assume.** Resolve every undecided point with the `paw-grill` skill. When existing code contradicts these rules, ask which to follow, each time.

## Requests and errors

- **Validate at the boundary.** Controllers validate every input against the endpoint page's Request constraints before calling a service, and reject invalid input with the project's validation error.
- **One error format.** Services raise domain errors; controllers map each to the status and code in the endpoint page's Errors table, in the format from `_global/api.md`. Never expose internals: stack traces, SQL, or driver messages.
- **Idempotency.** Create and payment operations implement the mechanism in `_global/api.md`.

## Transactions

- A service operation that writes more than one record does so in one transaction.
- Never call an external system (HTTP, queue, email) inside a database transaction. Publish events after the commit; if publishing must not be lost, use the mechanism the project uses for it (e.g. a transactional outbox), or ask.
- Concurrency handling follows the entity page's Concurrency decision.

## Logging

- Structured logs only (key-value or JSON), at levels the project defines.
- Every log line carries the request ID. Propagate it to downstream calls and published events.
- Log what is needed to debug from the design pages: operation, entity IDs, outcome, duration. Secrets and personal data follow `paw-build`.

## Check

Before reporting backend work as done, confirm each rule above, report coverage, and list any exception the user approved.
