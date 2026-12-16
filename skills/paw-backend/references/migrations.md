# Migration rules

A migration changes the database to match approved entity pages. It must never leave the database in a half-applied state.

## Rules

1. **One transaction.** Each migration runs inside a single transaction, so it applies fully or not at all. If a statement cannot run in a transaction on the project's database (e.g. PostgreSQL `CREATE INDEX CONCURRENTLY`), stop and ask how to handle it.
2. **Safe to rerun.** Running a migration twice has the same result as running it once: guard schema changes (`IF NOT EXISTS`, `IF EXISTS`) and make data updates idempotent (update only rows not yet migrated).
3. **Safe to roll back.** Every migration has a rollback that restores the previous schema and data. If a change cannot be reversed without data loss (dropping a column with data), stop and ask before writing it.
4. **Never edit an applied migration.** Once a migration may have run in any environment, fix forward with a new migration.
5. **Expand, then contract.** A breaking schema change (rename, type change, dropping a column still in use) is split across contracts so running code never breaks:
   1. Expand: add the new structure; write to both.
   2. Migrate: backfill existing data.
   3. Switch: read from the new structure.
   4. Contract: remove the old structure, in a later contract after the switch is `done`.
6. **Match the entity pages.** The resulting schema matches the approved entity pages exactly: types, nullability, defaults, constraints, and indexes.
7. **Size data changes to the volume.** For tables whose entity page states high volume, batch data updates and avoid long locks; state the expected run time.

## Check

Before reporting a migration as done, run it, roll it back, and run it again on a sandboxed database created only for this check (e.g. a throwaway container), loaded with the current schema. Never run the check against a development, shared, or production database. Report each result.
