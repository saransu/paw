# paw — Pan's Agentic Workflow

A Claude Code workflow for implementing projects: skills, subagents, slash commands, and workflow scripts. Targets Claude Code only; content may reference Claude Code tools (`Agent`, `Skill`, `AskUserQuestion`, `Workflow`) by name.

## Layout

```
skills/<name>/SKILL.md          # one skill per folder
skills/<name>/references/*.md   # detail loaded on demand
skills/<name>/scripts/          # optional executables the skill runs
skills/<name>/assets/           # optional templates/files the skill copies
agents/<name>.md                # subagent definitions
commands/<name>.md              # slash commands
workflows/<name>.js             # Workflow scripts
scripts/lint.sh                 # repo validation (make lint)
scripts/link.sh                 # symlink installer (make link)
Makefile
```

## Installation

Each item is symlinked into `~/.claude/`; this repo is the source of truth.

| Source | Symlink target |
|---|---|
| `skills/<name>/` | `~/.claude/skills/<name>` |
| `agents/<name>.md` | `~/.claude/agents/<name>.md` |
| `commands/<name>.md` | `~/.claude/commands/<name>.md` |
| `workflows/<name>.js` | `~/.claude/workflows/<name>.js` |

- Install with `make link`. Override the directory with `make link CLAUDE_DIR=/path`. It exits with an error if the directory does not exist.
- `make link` never overwrites an existing file or a symlink that points outside this repo; it reports each as a conflict and exits non-zero. Report conflicts to the user; never resolve them by deleting the target.
- `make link` does not remove symlinks for deleted or renamed items. When deleting or renaming an item, remove its old symlink in the same change.

## Authoring rules

- Folder or file name must equal the `name:` in frontmatter. Use kebab-case.
- `description` is the only text Claude sees when deciding to activate an item. State what it does and when to use it, and include the trigger phrases a user would actually say.
- Keep `SKILL.md` to the workflow and its rules. Move detail, examples, and templates into `references/`, and link each reference from `SKILL.md` with the condition for loading it.
- Write instructions as imperatives. State hard rules once, near the top.
- Skills never assume. When input is ambiguous or a decision belongs to the user, the skill must stop and ask.

## Target-project settings

Skills read project settings from a `## paw` section in the target project's `CLAUDE.md`:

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
| `service` | Name of the service this repo implements. Its contracts live in `{contracts}/{service}/`. Must match the name other repos use for it in their `services`. Omitted in a parent-directory CLAUDE.md. |
| `vault` | Knowledge vault root for the project. |
| `vault/specs` | Functional and non-functional specs, one directory per module. Must stay syncable to the project's central knowledge base (e.g. Confluence). Format, layout, and IDs: the `paw-spec` skill. |
| `vault/input` | Files supplied as input, e.g. source material for a PRD or inputs for a task. Skills read from here and never modify it. |
| `vault/output` | Files produced by the agent. |
| `vault/design` | Current-state screens, API spec, events, and data model, one directory per module, plus project-wide conventions. Must stay syncable alongside specs. Format: the `paw-system-design` skill. |
| `contracts` | Atomic units of work the agent builds against, with one directory per service: `{contracts}/{service}/`. Format and rules: the `paw-contract` skill. |
| `services` | Name → path of every other service the project interacts with. Excludes `service`, except in a parent-directory CLAUDE.md, where it lists every repo. |

- Paths are relative to the directory containing the CLAUDE.md.
- If a required setting is missing, the skill must stop, ask the user for the value, and then offer to add it to the target project's `## paw` section. Never fall back to a guessed default.
- Any change to these keys or their meaning must be applied to every skill that reads them in the same change.
- Any skill, command, or agent that reads or writes specs must load the `paw-spec` skill.
- Any skill, command, or agent that reads or writes `{vault}/design` must load the `paw-system-design` skill.
- Any skill, command, or agent that reads or writes contracts must load the `paw-contract` skill.

## Verification

Run both checks before reporting a change as done.

1. **Lint:** `make lint` must pass. It checks that:
   - each `SKILL.md`, agent, and command has frontmatter with non-empty `name` and `description`;
   - `name` matches the folder or file name;
   - `description` is within the length limit;
   - every relative link to `references/`, `scripts/`, or `assets/` resolves to an existing file.
2. **Manual trial:** the user runs these in a real project. For each new or changed item, give the user:
   - one natural prompt that should trigger it, without naming the item;
   - one nearby prompt that should not trigger it;
   - the observable behaviors to confirm on a full run (e.g. "stops and asks before choosing X").

## Git

- **Never commit, push, or create branches.** The user commits manually.
- When a change is ready, propose a Conventional Commits message with the item name as scope, e.g. `feat(implement-task): add contract step`.
