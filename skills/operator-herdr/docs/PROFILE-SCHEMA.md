# Profile schema (`profile.json` and companion files)

Each named Herdr project session has one profile directory under `$HERDR_OPERATOR_HOME/profiles/<project>/` (default `~/.config/herdr-operator/profiles/<project>/`).

## `profile.json`

```json
{
  "schema_version": 1,
  "name": "acme-app",
  "operator": "claude",
  "operator_name": "operator",
  "require_approval_kinds": ["hermes"],
  "areas": {
    "backend": {
      "cwd": "~/code/acme-api",
      "kind": "codex",
      "label": "Backend",
      "args": []
    },
    "web": {
      "cwd": "~/code/acme-web",
      "kind": "claude",
      "label": "Web",
      "args": []
    },
    "docs": {
      "cwd": "~/code/acme-docs",
      "kind": "gemini",
      "args": []
    }
  }
}
```

### Field reference

| # | Field | Type | Required | Description |
|---|---|---|---|---|
| 1 | `schema_version` | integer | no | Schema version (currently `1`). |
| 2 | `name` | string | yes | Herdr session name (`[A-Za-z0-9][A-Za-z0-9._-]{0,63}`, no `..`). |
| 3 | `operator` | string | no | Default Herdr agent kind for the operator pane (default `claude`; legacy `coordinator` key is also read). |
| 4 | `operator_name` | string | no | Herdr agent name for the operator (default `operator`). |
| 5 | `require_approval_kinds` | string[] | no | Agent kinds refused by automated `herdr-operator up` starts (default `["hermes"]`). |
| 6 | `areas` | object | yes | Map of area names (`[a-z][a-z0-9_-]{0,31}`) to area specs. |
| 7 | `areas.<name>.cwd` | string | yes | Working directory (`~` expansion and home-relative paths supported). |
| 8 | `areas.<name>.kind` | string | yes | Any Herdr agent kind (`herdr agent start --help`). |
| 9 | `areas.<name>.label` | string | no | Optional workspace label (defaults to `area.title()`). Must be unique across areas. |
| 10 | `areas.<name>.args` | string[] | no | Optional native CLI arguments passed after `--` to `herdr agent start`. |

Validate any profile with:

```bash
herdr-operator doctor <project>
```

## Companion files

### `OPERATOR.md`
Holds project-specific rules read at startup:
- Repository and folder ownership (who owns code, docs, releases, marketing).
- Cross-area contracts (shared API schemas, build order, shared packages).
- Project-specific gates (required test commands, deploy rules, privacy boundaries).
- Optional pointers to neighboring sessions when areas have been split off.

(Legacy profiles using `COORDINATOR.md` remain supported by both `SKILL.md` and `herdr-operator doctor`.)

### `decisions.md`
Living record of:
- Active model and quota routing policy (keeps decaying model slugs out of `SKILL.md`).
- Dated project decisions with rationale and decision owner.
- Open questions or blockers carried across session rollovers.

### `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`
One-line entry stubs created by `herdr-operator init` so whichever harness runs inside the Operator workspace reads `OPERATOR.md`, `profile.json`, and `decisions.md` automatically.
