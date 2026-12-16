---
name: paw-workspace
description: >-
  Define and resolve the ## paw settings block in a project's CLAUDE.md:
  service, vault (specs, input, output, design), contracts, and services.
  Covers which CLAUDE.md is active, repo mode vs parent-directory mode for
  multi-repo workspaces, mapping service names to repo paths, missing keys,
  and passing paths to subagents. Load it whenever a paw skill, command, or
  agent needs a vault, specs, design, contracts, or service path, or writes
  a ## paw block. Triggers: "where are the specs", "which repo is the api",
  "set up paw settings".
---

# paw-workspace

## The block

```markdown
## paw

- service: api
- vault: ../project-vault
  - specs:  {vault}/specs    # syncable to Confluence
  - input:  {vault}/input    # files the agent reads
  - output: {vault}/output   # files the agent produces
  - design: {vault}/design   # screens, API spec, events, data model; syncable
- contracts: ../project-vault/contracts
  # one dir per service: {contracts}/{service}/
- services:
  - web:      ../web-app
  - worker:   ../worker
```

| Key | Meaning |
|---|---|
| `service` | Name of the service this repo implements. Its contracts live in `{contracts}/{service}/`. Must match the name other repos use for it in their `services`. Repo mode only. |
| `vault` | Knowledge vault root for the project. |
| `vault/specs` | Functional and non-functional specs (the `paw-spec` skill). Syncable to the project's central knowledge base (e.g. Confluence). |
| `vault/input` | Files supplied as input. Read only; never modified. |
| `vault/output` | Files produced by the agent. |
| `vault/design` | Current-state screens, API spec, events, and data model (the `paw-system-design` skill). Syncable alongside specs. |
| `contracts` | Atomic units of work, one directory per service: `{contracts}/{service}/` (the `paw-contract` skill). |
| `services` | Name → repo path. Repo mode: every other service. Parent mode: every repo. |

`specs`, `input`, `output`, and `design` are always these subdirectories of `vault`.

## Find the active settings

1. **Paths from the caller win.** If your caller passed absolute paths (as subagents receive them), use those and do not read any `## paw`.
2. Otherwise, use the `## paw` block in the CLAUDE.md of the session's working directory. If that CLAUDE.md has none, use the nearest ancestor directory's CLAUDE.md that has one. Never read `## paw` from a child repo's CLAUDE.md.
3. Resolve every path relative to the directory containing that CLAUDE.md, and work with the resulting absolute paths.

## Modes

| Mode | Active block | `service` | `services` |
|---|---|---|---|
| Repo | A repo's CLAUDE.md | Required | Every other service |
| Parent | The CLAUDE.md of a directory above several repos | Absent | Every repo |

- A service's repo path: the `services` entry for its name, or in repo mode, the repo itself for `service`.
- In parent mode, work that happens inside one repo (building, running its checks) still uses the parent's settings; the repo's own CLAUDE.md is read only for its project facts (commands, layout, conventions).
- Every repo's `## paw` in a parent workspace must resolve to the same vault and contracts directories as the parent's. If you notice a mismatch, stop and report it.

## Missing keys

If a key the current work needs is missing, stop, resolve it with the `paw-grill` skill, and offer to add it to the active block. Ask only for keys the work needs; `service` is never needed in parent mode.

## Subagents

A subagent never resolves `## paw`. When spawning one, pass the absolute paths it needs: specs, design, contracts, input, and output directories, and the repo path of the service it works on.
