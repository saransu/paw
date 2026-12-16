---
title: {Entity name}
table: {table_name}
service: {service}
status: draft
stories: [{storyID}]
---

# {Entity name}

## Purpose

{What real-world thing or event it records.}

## Behavior

| Aspect | Decision |
|---|---|
| Classification | {master / transactional / reference / log} |
| Snapshot | {columns and sources, or none} |
| Mutability | {what may change after creation} |
| Write pattern | {updates in place / append-only} |
| Audit | {none, or fields and mechanism} |
| Deletion | {soft / hard; dependent rows} |
| Volume | {rows per day; rows after one year} |
| Concurrency | {conflict handling} |
| Retention | {period and reason} |
| Personal data | {fields, or none} |

## Fields

| Column | Type | Null | Default | Description | Source |
|---|---|---|---|---|---|

## Constraints

| Name | Type | Definition |
|---|---|---|

## Indexes

| Name | Columns | Query it serves |
|---|---|---|

## Relationships

{Links to related entity pages.}

## Changes

None.
