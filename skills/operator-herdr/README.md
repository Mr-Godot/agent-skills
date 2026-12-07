# `/operator-herdr`: Herdr project session operator

**Part of [`Mr-Godot/agent-skills`](../../README.md).** Multi-agent project session operator skill, field manual, and CLI for [Herdr](https://herdr.dev).

Turn any AI coding harness (Claude Code, Codex, Antigravity, Gemini CLI, Grok CLI, OpenCode, Cursor, `oh-my-pi`, and more) into a disciplined session operator that coordinates specialist agents inside one named Herdr session, isolates parallel edits in Git worktrees, triages stuck or blocked panes, and refuses cross-session leaks.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](../../LICENSE)
[![Herdr](https://img.shields.io/badge/herdr-0.9.5%2B-green.svg)](https://herdr.dev)
[![Python](https://img.shields.io/badge/python-3.9%2B%20stdlib%20only-yellow.svg)](bin/herdr-operator)

---

## Why herdr-operator?

Running 3 to 6 AI coding agents in parallel across repos breaks in predictable ways:

- **Cross-session leaks**: an agent accidentally targets a pane or session belonging to another project.
- **File and stash collisions**: two builders edit the same working tree or run `git stash pop` across sibling worktrees.
- **Silent startup stalls**: Herdr reports `idle` while a folder-trust or hooks dialog waits unseen on screen.
- **Blind prompt retries**: a `--timeout` triggers a duplicate prompt even though the specialist is actively working.
- **Lost institutional memory**: every session re-discovers the same sandbox, auth, and triage traps.

`herdr-operator` solves these with three lightweight pieces:

1. **[`SKILL.md`](SKILL.md)**: a harness-agnostic `/operator` skill with a 9-state triage matrix, 3-tier ownership model, escalation ladder, worktree discipline, and hard single-session isolation.
2. **[`LESSONS.md`](LESSONS.md)**: 21 battle-tested Herdr multi-agent failure modes and exact fixes.
3. **[`bin/herdr-operator`](bin/herdr-operator)**: a zero-dependency Python 3 CLI that scaffolds profiles, launches idempotent workspace layouts, enforces session isolation and approval gates, and audits setup health (`status` / `doctor`).

```mermaid
flowchart TD
    User["Human (sets objective and approves gates)"] --> Op["Operator Agent (/operator)<br/>Owns $HERDR_SESSION only"]
    Op --> Profile["Profile Store<br/>profile.json + OPERATOR.md + decisions.md"]
    Op --> Guard["herdr-operator CLI<br/>Session guard + approval gates + doctor"]
    Op --> S1["Specialist 1 (Workspace A)<br/>e.g. backend (Codex / worktree)"]
    Op --> S2["Specialist 2 (Workspace B)<br/>e.g. web (Claude Code / worktree)"]
    Op --> S3["Specialist 3 (Workspace C)<br/>e.g. docs or qa (Gemini / OpenCode)"]
    S1 -.-> Handoff["File Handoffs + Git Diffs<br/>Verified by observable effect"]
    S2 -.-> Handoff
    S3 -.-> Handoff
    Handoff --> Op
```

## Quickstart

Requirements: [Herdr](https://herdr.dev) (`herdr` on `PATH`, tested on `0.9.5+`) and Python 3.9+ (stdlib only, no pip packages).

```bash
git clone https://github.com/Mr-Godot/agent-skills.git
cd agent-skills
./install.sh --skill operator-herdr
```

Initialize a project profile, verify it, and launch its Herdr session:

```bash
herdr-operator init acme-app --root ~/code/acme-api --area backend --kind claude
herdr-operator area add acme-app web --cwd ~/code/acme-web --kind codex
herdr-operator doctor acme-app
herdr-operator up acme-app
```

Inside the operator pane, invoke `/operator-herdr` (or tell your agent to read `SKILL.md`). It verifies `HERDR_ENV=1`, inspects `$HERDR_SESSION`, reports area status and dirty git state, and waits for your objective.

## Works with any AI harness

`SKILL.md` uses zero harness-specific tool names. Install into one or all local skill directories with `./install.sh`:

| # | Harness | Skill directory | Install flag |
|---|---|---|---|
| 1 | Claude Code | `~/.claude/skills/operator-herdr` | `./install.sh --skill operator-herdr --harness claude` |
| 2 | Codex CLI | `~/.codex/skills/operator-herdr` | `./install.sh --skill operator-herdr --harness codex` |
| 3 | Antigravity (`agy`) / Gemini CLI | `~/.gemini/config/skills/operator-herdr` | `./install.sh --skill operator-herdr --harness gemini` |
| 4 | Shared agent standard (`.agents`) | `~/.agents/skills/operator-herdr` | `./install.sh --skill operator-herdr --harness agents` |
| 5 | All detected harnesses (default) | All existing directories above | `./install.sh --skill operator-herdr` |

Want copies instead of symlinks? Add `--copy`. Preview first with `--dry-run`. Remove cleanly with `./install.sh --uninstall`.

See [docs/HARNESS-GUIDES.md](docs/HARNESS-GUIDES.md) for per-harness tips (Claude Code, Codex, Antigravity, Gemini CLI, Grok CLI, OpenCode, Cursor, `oh-my-pi`).

## CLI reference (`herdr-operator`)

| # | Command | What it does |
|---|---|---|
| 1 | `herdr-operator init <project> --root <dir>` | Scaffold `profile.json`, `OPERATOR.md`, `decisions.md`, and harness entry stubs |
| 2 | `herdr-operator area add <project> <area> --cwd <dir> --kind <kind>` | Add or update a named work area in `profile.json` |
| 3 | `herdr-operator area rm <project> <area>` | Remove a work area from `profile.json` (leaves running agents untouched) |
| 4 | `herdr-operator up <project> [--start <area>] [--layout-only] [--detach]` | Ensure the Herdr session server, workspaces, operator, and optional specialist |
| 5 | `herdr-operator status <project> [--json]` | Compare configured areas against live `herdr workspace list` and `herdr agent list` |
| 6 | `herdr-operator doctor [project] [--json]` | Validate `herdr` binary, profile JSON, area paths, duplicate labels, and policy gates |
| 7 | `herdr-operator list [--json]` | List all configured project profiles under `$HERDR_OPERATOR_HOME` |

Profiles live in `$HERDR_OPERATOR_HOME/profiles/<project>/` (defaults to `~/.config/herdr-operator`).

## Safety model

1. **Hard single-session isolation (Rule 0a)**: when invoked inside an active `$HERDR_SESSION`, `herdr-operator up` refuses to touch any other session unless a human explicitly passes `--allow-cross-session`.
2. **Three-tier ownership**: the operator observes every agent in its session, acts only on agents it started or adopted, and asks before steering unadopted panes.
3. **Never auto-approve security dialogs**: login, folder-trust, hooks, and command-approval prompts always escalate verbatim to the user.
4. **Configurable approval gates**: any harness listed in `profile.json`'s `require_approval_kinds` (for example non-ZDR providers) is refused by non-interactive launcher starts.
5. **Worktree and stash discipline**: parallel builders targeting one repo get separate Git worktrees and never run `git stash`.
6. **Verify by observable effect**: diffs, test exit codes, and file state are the ground truth, never a specialist's verbal summary.

## State triage at a glance

Herdr's 5 lifecycle states (`idle`, `working`, `done`, `blocked`, `unknown`) combine with live pane evidence (`herdr agent read --source recent-unwrapped --lines 60`) into 9 unambiguous classifications:

| # | State | Meaning | Operator action |
|---|---|---|---|
| 1 | `READY` | Clean prompt, waiting for work | Assign next bounded brief |
| 2 | `ACTIVE` | Actively producing output | Wait in background (`herdr agent wait <name>`) |
| 3 | `WAITING_BG` | Prompt quiet, background shell/subagent active | Healthy wait; re-check later |
| 4 | `FINISHED_ASK` | Done and asking a question | Answer if in approved scope; else escalate |
| 5 | `STALE` | Reports an already-fixed blocker | Confirm fix, run one check, resume |
| 6 | `STUCK` | No progress across reads or error loop | Send `esc`, request status, or restart in pane |
| 7 | `BLOCKED_QUESTION` | Non-security question panel | Answer if in scope; else escalate |
| 8 | `BLOCKED_DIALOG` | Trust, login, hooks, or approval prompt | Stop immediately; escalate exact text |
| 9 | `UNKNOWN` | Unclassified or blank read | Run `herdr agent explain <name> --json` and read session log |

Full runbooks live in [docs/STATE-MACHINE.md](docs/STATE-MACHINE.md).

## Documentation

| # | Document | Contents |
|---|---|---|
| 1 | [SKILL.md](SKILL.md) | Complete `/operator` skill specification |
| 2 | [LESSONS.md](LESSONS.md) | 21 field-tested failure modes and fixes |
| 3 | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Session isolation, ownership tiers, worktrees, and optional adapters |
| 4 | [docs/STATE-MACHINE.md](docs/STATE-MACHINE.md) | Detailed triage rules, recovery playbooks, and session log inspection |
| 5 | [docs/PROFILE-SCHEMA.md](docs/PROFILE-SCHEMA.md) | `profile.json`, `OPERATOR.md`, `decisions.md`, and `handoff.md` specs |
| 6 | [docs/HARNESS-GUIDES.md](docs/HARNESS-GUIDES.md) | Setup and sandboxing tips per AI coding harness |
| 7 | [examples/acme-app/](examples/acme-app/README.md) | Complete multi-area example profile |

## Development and tests

Run the unit test suite (Python 3.9+, stdlib only):

```bash
python3 -m unittest discover -s skills/operator-herdr/tests -v
```

Contributions are welcome. Read [CONTRIBUTING.md](../../CONTRIBUTING.md) and [SECURITY.md](../../SECURITY.md) before opening a pull request.

## License

MIT. See [LICENSE](../../LICENSE).
