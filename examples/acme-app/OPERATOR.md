# Project operator: acme-app

You operate the `acme-app` Herdr session. Read `profile.json` and `decisions.md` before taking action.

## Scope and ownership

- **Backend (`backend`)**: REST API, OpenAPI spec (`openapi.yaml`), database migrations.
- **Web (`web`)**: React frontend consuming the generated OpenAPI client.
- **Docs (`docs`)**: Public guides and changelog synced from `openapi.yaml`.

## Cross-area contract

1. `backend` owns `openapi.yaml`. When an API route changes, `backend` writes a handoff file (`templates/handoff.md`) with the diff and endpoint examples.
2. `web` regenerates its client only after `backend` tests pass.
3. `docs` updates reference pages after `web` confirms end-to-end compatibility.
4. The operator runs final integration tests and reviews every diff before reporting completion.
