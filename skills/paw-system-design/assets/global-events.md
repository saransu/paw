---
title: Event conventions
status: draft
---

# Event conventions

## Transport

{Broker or transport; topics or channels per module.}

## Naming

Event names are past-tense facts. {Name format, e.g. `{entity}.{past-tense-verb}`.}

## Envelope

Every event carries a unique ID, its name, its schema version, and when it occurred (ISO 8601, UTC). {Envelope fields and format.}

## Delivery

Consumers are idempotent. {Delivery guarantee; retry policy; dead-letter handling.}

## Ordering

{Ordering guarantees; ordering key convention.}

## Versioning

A breaking payload change publishes a new schema version. {Versioning scheme; how long old versions are published.}
