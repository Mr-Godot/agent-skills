# Decision log: <PROJECT_NAME>

Record lasting architectural, scope, and model/quota routing decisions here. Read this file at startup.

## Active model and quota routing

- **Operator**: `<harness / model>`
- **Heavy builders / test runs**: `<harness / model>`
- **Diff review & release sign-off**: `<harness / model>`
- **Privacy boundary**: never send secrets, `.env`, credentials, or private user/customer data to non-ZDR harnesses.

## Decisions

| # | Date | Decision | Rationale | Owner |
|---|---|---|---|---|
| 1 | YYYY-MM-DD | Example: isolate backend and frontend in separate worktrees | Prevent file and stash collisions | user |
