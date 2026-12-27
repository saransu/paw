# paw — Pan's Agentic Workflow

A [Claude Code](https://claude.com/claude-code) workflow for taking a project from raw requirements to reviewed code: skills, subagents, and slash commands that write specs, design the system, break work into per-service contracts, and implement them with independent review.

paw never assumes. Whenever input is ambiguous or a decision belongs to you, it stops and asks.

## The flow

```
raw input ──/pawspec──▶ specs ──/pawplan──▶ design + contracts ──/pawbuild──▶ reviewed code
```

| Step | Command | What it does | Produces |
|---|---|---|---|
| 0 | `/pawup [path]` | Writes or audits the project's CLAUDE.md, including its `## paw` settings block, and creates the vault and contract directories. Works in one repo or in a parent directory of several repos. | `CLAUDE.md`, vault, contracts dir |
| 1 | `/pawspec [input]` | Extracts requirements from meeting notes, PRDs, or vague requests, interviews you, and writes draft user stories, then reviews them. Each story has two layers of Given/When/Then acceptance criteria: 4–6 business ACs you confirm, and granular ACs the agents derive and build against. | `{vault}/specs/` |
| 2 | `/pawplan [story IDs]` | For approved stories: mockups for UI-heavy screens, data model, API, and events, each independently reviewed, then contracts per service. You approve after every step. | `{vault}/design/`, `{contracts}/{service}/` |
| 3 | `/pawbuild [IDs]` | Implements approved contracts in dependency-ordered waves with parallel implementer agents (also within one repo, when their files do not overlap). A quick automated check runs between waves, and risky contracts are reviewed early. After the last wave, one independent reviewer per repo runs the full checks, then a live check tests the business ACs against the running app when the project's CLAUDE.md has a `## Live check` section. You confirm "done" once, at the end. An interrupted run can be resumed. | Code and tests in each service repo |

## Install

```sh
git clone git@github.com:saransu/paw.git
cd paw
make link                          # symlinks into ~/.claude
make link CLAUDE_DIR=/path/to/dir  # or another Claude config directory
```

`make link` symlinks each skill, agent, command, and workflow into the Claude config directory, so this repo stays the source of truth and `git pull` updates the installed copy. It never overwrites an existing file or a symlink that points outside this repo: it reports each one as a conflict and exits non-zero. Resolve conflicts yourself.

## Set up a project

Run `/pawup` in the project. It records where paw keeps its files in a `## paw` block of the project's CLAUDE.md:

```markdown
## paw

- service: api
- vault: ../project-vault
- contracts: ../project-vault/contracts
- services:
  - web: ../web-app
```

Use it in a single repo (repo mode) or from a directory above several repos (parent mode). The [`paw-workspace`](skills/paw-workspace/SKILL.md) skill defines every key and how the active block is found.

## What's inside

### Commands — `commands/`

You start these. Each one orders the steps of a workflow and owns its approval gates.

| Command | Use it to |
|---|---|
| `/pawup` | Set up or audit a workspace for paw |
| `/pawspec` | Turn raw input into draft stories |
| `/pawplan` | Design approved stories and write contracts |
| `/pawbuild` | Implement and review approved contracts |

### Skills — `skills/`

Claude loads these when your request matches, or when a command or agent needs them. Each owns one artifact or one set of conventions.

| Skill | Owns |
|---|---|
| [`paw-workspace`](skills/paw-workspace/SKILL.md) | The `## paw` settings block and path resolution |
| [`paw-grill`](skills/paw-grill/SKILL.md) | Interviewing the user until every decision is resolved |
| [`paw-spec`](skills/paw-spec/SKILL.md) | Stories, business and granular acceptance criteria, and their IDs (`ORD-01`, `ORD-01-BAC01`, `ORD-01-AC02`) |
| [`paw-mockup`](skills/paw-mockup/SKILL.md) | 2–3 HTML layout options for a new screen, then the approved choice |
| [`paw-system-design`](skills/paw-system-design/SKILL.md) | The `{vault}/design` tree: screens, conventions, data model, API, events |
| [`paw-contract`](skills/paw-contract/SKILL.md) | Per-service units of work that deliver acceptance criteria |
| [`paw-build`](skills/paw-build/SKILL.md) | Rules for implementing a contract, the definition of done, the run log, and the live check |
| [`paw-backend`](skills/paw-backend/SKILL.md) | Backend conventions: layering, adapters, tests, migrations |
| [`paw-frontend`](skills/paw-frontend/SKILL.md) | Frontend conventions: components, logic vs display, tests |
| [`paw-design`](skills/paw-design/SKILL.md) | Visual rules: theme tokens, spacing grid, typography, color |

### Agents — `agents/`

Commands spawn these for isolated work. Reviewers never wrote the work they review, and none of them asks you directly; they return questions to the command.

| Agent | Role |
|---|---|
| `paw-extractor` | Extracts requirement candidates from raw input (read-only) |
| `paw-spec-reviewer` | Reviews draft stories (read-only) |
| `paw-system-design-reviewer` | Reviews design pages against stories and conventions (read-only) |
| `paw-implementer` | Implements exactly one contract, with tests; runs only its own tests |
| `paw-code-reviewer` | Reviews the contracts built in one repo and runs its full checks (read-only) |
| `paw-live-checker` | Checks business ACs against the running app in a local or dev environment (edits no files) |

## Repository layout

```
skills/<name>/SKILL.md          # one skill per folder
skills/<name>/references/*.md   # detail loaded on demand
skills/<name>/scripts/          # validators and other executables
skills/<name>/assets/           # templates the skill copies
agents/<name>.md                # subagent definitions
commands/<name>.md              # slash commands
workflows/<name>.js             # Workflow scripts
scripts/lint.sh                 # repo validation (make lint)
scripts/link.sh                 # symlink installer (make link)
```

## Contributing

Read [CLAUDE.md](CLAUDE.md) first: it holds the authoring rules, the scope of each item kind, and naming (`paw-<noun>` skills, `paw<verb>` commands, `paw-<role>` agents).

Before calling a change done:

1. Run `make lint`. It checks frontmatter, that names match file names, description length, and that every linked reference, script, and asset exists.
2. Try each new or changed item in a real project: one prompt that should trigger it, one nearby prompt that should not, and a full run.

When you rename or delete an item, remove its old symlink from `~/.claude` too; `make link` does not clean them up.
