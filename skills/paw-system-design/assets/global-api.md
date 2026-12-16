---
title: API conventions
status: draft
---

# API conventions

## Base URL and versioning

{Base path; versioning scheme; what counts as a breaking change.}

## Authentication

Tokens are sent in the `Authorization` header. {Scheme; token lifetime and refresh; permissions.}

## Methods and status codes

`GET` reads; `POST` creates; `PUT` replaces; `PATCH` partially updates; `DELETE` deletes. `GET` never changes state. {Status codes per outcome.}

## Naming

Paths use plural nouns for collections. {Path casing; JSON field casing.}

## Data formats

Dates and times are ISO 8601 in UTC. Money is never a floating-point number. {Money format; ID format.}

## Pagination, filtering, and sorting

Every list endpoint is paginated. {Style; defaults and maximums; filter and sort syntax.}

## Errors

One error body format for every endpoint. {Format; error code naming; validation error shape.}

## Idempotency

Create and payment endpoints are safe to retry. {Mechanism; key lifetime; response on replay.}
