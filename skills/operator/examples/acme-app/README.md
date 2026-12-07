# Example profile: `acme-app`

A realistic multi-area Herdr session with three repositories:

| # | Area | Kind | Role |
|---|---|---|---|
| 1 | `backend` | `codex` | REST API and database migrations |
| 2 | `web` | `claude` | Frontend web app and UI copy |
| 3 | `docs` | `gemini` | User documentation and OpenAPI reference |

## Try it

1. Copy this directory into `~/.config/herdr-operator/profiles/acme-app/`.
2. Update the `cwd` paths in `profile.json` to match folders on your machine.
3. Validate the profile:
   ```bash
   herdr-operator doctor acme-app
   ```
4. Launch the session layout:
   ```bash
   herdr-operator up acme-app
   ```
