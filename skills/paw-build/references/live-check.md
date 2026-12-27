# Live check

Proves each story's business acceptance criteria against the running app, after review.

## Project settings

The CLAUDE.md that holds the active `## paw` block (the `paw-workspace` skill) may have this section:

```markdown
## Live check

- environment: local
- setup: `make db-migrate db-seed`
- start: `make dev`
- ready: http://localhost:3000/health
- urls: http://localhost:3000 (web), http://localhost:8080 (api)
- e2e: `npm run e2e`
- accounts: test users in `.env.test`
```

| Key | Meaning |
|---|---|
| `environment` | `local` or `dev`. Required. |
| `setup` | Commands to run before starting, e.g. migrations and seed data. |
| `start` | Command that starts the app from the code just built. Omit only if `e2e` starts it. |
| `ready` | URL that responds once the app is up. |
| `urls` | Base URLs the check may call. |
| `e2e` | End-to-end test command. |
| `accounts` | Where test credentials are found. Never the credentials themselves. |

A live check is possible when `environment` is set and there is either an `e2e` command that starts the app itself, or `start` with `urls` or `e2e`. Otherwise skip it and report it as not run, with the reason. Never guess a missing value.

## Rules

1. **Local or dev only.** Never run against staging, production, or shared customer data. If a URL or command may reach one, stop and ask.
2. Run only the commands and call only the URLs in the section.
3. Stop only processes this check started. If a needed port is already in use, ask.
4. Check a story only when all its contracts are `done` or reviewed; report the others as not checked.
5. A criterion passes only on observed behavior: a response, or a passing end-to-end test that asserts it. Reading code is not evidence.
6. A criterion that can only be seen in a browser and has no end-to-end test is `not checked`, with short steps for the user to check it by hand.
