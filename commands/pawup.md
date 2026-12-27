---
name: pawup
description: Set up a workspace for paw — write or audit CLAUDE.md (project facts plus the ## paw settings block) and create the vault and contract directories. Works in a single repo or in a parent directory of several repos.
argument-hint: "[path]"
---

# /pawup

Set up the workspace at `$ARGUMENTS` (default: the current directory) so agents can work in it using the paw workflow.

## Rules

- **Never assume.** Record only facts verified from files. Resolve anything you cannot verify with the `paw-grill` skill. Never write a guessed value, including `## paw` paths.
- **Approve before writing.** Show every CLAUDE.md draft or diff and every directory to create; write only after the user approves.
- Write only CLAUDE.md files and approved directories. Never modify `.gitignore`, source code, or other config.
- Never commit.
- Ask every question through `paw-grill`. Offer detected candidates as options (e.g. an existing `docs/` or `vault/` directory).

## 1. Resolve the target and mode

1. Resolve the target path. If it does not exist, stop and report.
2. Determine the mode:
   - **Repo mode:** the target is a git repo root, or contains a project manifest (`package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml`, `pubspec.yaml`, `pom.xml`, `build.gradle`, etc.).
   - **Parent mode:** the target is not a repo and contains two or more child directories that are repos.
   - Otherwise, or if both match, ask the user which mode applies.
3. In parent mode, list the child repos found and ask the user to confirm which ones are in scope.

## 2. Discover

For each repo in scope, read the files that exist and record:

| Fact | Sources |
|---|---|
| Stack, language versions, package manager | manifests, lockfiles, `.tool-versions`, `.nvmrc`, `Dockerfile` |
| Build, test, lint, format, run commands | manifest scripts, `Makefile`, `justfile`, `Taskfile`, CI config (`.github/workflows`, `.gitlab-ci.yml`) |
| Directory layout and entry points | top two levels of the tree, framework conventions |
| Code conventions | linter/formatter configs, `.editorconfig`, existing docs |
| Commit convention | `git log --oneline -20` |
| Environment setup | `.env.example`, `docker-compose.yml`, README setup steps |
| Existing agent instructions | `CLAUDE.md`, `.claude/`, `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md` |
| Candidate paw paths | directories named like `vault`, `docs`, `specs`, `contracts`, sibling repos |

A command is verified only if it is defined in a file you read. Do not run build or test commands.

## 3. Resolve what is not derivable

Resolve these with `paw-grill`. Items the user defers are listed under open items in the report:

- Project purpose and the domain terms an agent must know.
- Guardrails: things an agent must never do in this project.
- Facts discovery left uncertain or contradictory.
- `## paw` values, as defined by the `paw-workspace` skill: `service` (this repo's service name), `vault`, `contracts`, and `services` (name and path of every other service). Always ask, even when a candidate exists; offer candidates as options. In parent mode, ask for each repo's `service` name once and reuse it as that repo's name in every other `services` list.
- Live check settings, as defined by the live check reference of the `paw-build` skill, so built stories can be checked in the running app. The user may defer them.
- In parent mode: what each repo is responsible for and how the repos interact (APIs, events, shared databases).

## 4. Draft CLAUDE.md

**Repo mode** — one CLAUDE.md at the repo root:

```markdown
# <Project name>

<One-paragraph purpose.>

## Commands

| Task | Command |
|---|---|

## Layout

<Key directories and entry points.>

## Conventions

<Code style, commit convention, patterns to follow.>

## Guardrails

<What an agent must never do here.>

## Live check

<The section defined by the `paw-build` skill.>

## paw

<The block defined by the `paw-workspace` skill, in repo mode.>
```

**Parent mode** — one CLAUDE.md per in-scope repo (as above), plus one at the parent:

- `# <System name>`, purpose, a table of repos (name, path, responsibility), how the repos interact, and the shared `## paw` block. The parent block is the `paw-workspace` block in parent mode: no `service`, every in-scope repo under `services`.
- `## Live check` goes in the parent's CLAUDE.md for the system as a whole, and in a repo's own only if the repo can be checked alone.
- Paths in each `## paw` block are relative to the directory containing that CLAUDE.md. The parent and every repo must resolve to the same vault and contracts directories (the `paw-workspace` skill).

Omit any section you have no verified content for. Keep every line specific to this project; leave out generic advice.

## 5. Audit an existing CLAUDE.md

If a CLAUDE.md already exists, do not rewrite it. Compare it against the discovered facts and the draft structure, then report:

- Missing sections, including `## Live check`, or missing `## paw` keys.
- Stale facts: commands, paths, or tools that no longer exist.
- Contradictions with the code.

Propose the changes as a diff. Apply only the changes the user approves.

## 6. Create directories

From the approved `## paw` values, list each directory that does not exist:

- `{vault}/specs`, `{vault}/input`, `{vault}/output`, `{vault}/design`
- `{contracts}/{service}/` for `service` and for every service in `services`

Create them after the user approves. Never create a directory outside the approved paths.

## 7. Report

Finish with:

- Files written or changed.
- Directories created.
- Open items the user deferred or left unanswered.
