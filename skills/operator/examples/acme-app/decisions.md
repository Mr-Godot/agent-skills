# Decision log: acme-app

## Active model and quota routing

- **Operator**: `claude` (architecture, diff review, UI copy)
- **Backend builder**: `codex` (implementation, unit tests, migrations)
- **Docs**: `gemini` (long-context API documentation passes)

## Decisions

| # | Date | Decision | Rationale | Owner |
|---|---|---|---|---|
| 1 | 2026-12-01 | `backend` is the single source of truth for `openapi.yaml` | Avoid schema drift between API, web, and docs | engineering |
| 2 | 2026-12-03 | Require Git worktrees for concurrent backend PRs | Eliminate dirty-tree and stash collisions | operator |
