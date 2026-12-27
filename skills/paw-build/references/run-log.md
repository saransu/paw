# Run log

One file per build run. It records how far each contract got, so an interrupted run continues instead of rebuilding. Contract `status` stays the only record of approval and `done`; the log never replaces it.

- Path: `{vault}/output/builds/{YYYY-MM-DD}-{NN}.md`, `{NN}` incremented per day. Resolve `{vault}` with the `paw-workspace` skill.
- Written only by the session that coordinates the run, never by a subagent.
- Update it at every stage change, before starting the next action.
- Never record secrets or personal data.

## File

```markdown
---
status: active
started: 2026-01-15
---

## Repos
| Service | Path | Base commit | Uncommitted files at start |
|---|---|---|---|

## Contracts
| Contract | Wave | Batch | Model | Early review | Stage | Fix rounds | File set | Changed files |
|---|---|---|---|---|---|---|---|---|

## Live check
| Business AC | Result | Evidence |
|---|---|---|

## Notes
- {contract ID or repo}: {user decision, approved exception, accepted failing check, blocker, new token or dependency, out-of-scope finding}
```

`status` is `active` until the run's final report, then `finished`. It stays `active` while a contract is left to resume.

## Stages

| Stage | Meaning |
|---|---|
| `planned` | Not started. |
| `implementing` | An implementer is working on it, or fixing findings. |
| `blocked` | Stopped; the reason is in Notes. |
| `implemented` | Its implementer reported `implemented`. |
| `checked` | Its wave check passed. |
| `reviewed` | An independent review left no blocking findings. |
| `done` | The user confirmed it; the contract's `status` is `done`. |

Any code change to a `checked` or `reviewed` contract returns it to `implementing`.

## Resume

1. Compare the log with each repo: `git status`, and the diff from the base commit. If logged changed files are missing or unlogged files changed, show the difference and ask the user how to proceed.
2. Continue each contract from its stage. An `implementing` contract may have partial changes; its new implementer must be told so.
