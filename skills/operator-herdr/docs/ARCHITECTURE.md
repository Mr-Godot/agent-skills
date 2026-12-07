# Architecture

`herdr-operator` is an operating discipline and lightweight control wrapper for running multiple AI coding agents inside one named [Herdr](https://herdr.dev) session.

## Core invariants

### 1. One session, one operator (Rule 0a)

Herdr isolates terminals per named server (`herdr --session <name>`). When an agent runs inside a managed pane, Herdr injects `$HERDR_ENV=1` and `$HERDR_SESSION`.

An operator never reaches across session boundaries:

- All discovery (`herdr workspace list`, `herdr agent list`) uses the inherited session context.
- Every pane, workspace, and agent ID is read from live JSON output in that session, never reused from stale logs or notes.
- `herdr-operator up <project>` checks `$HERDR_ENV` and `$HERDR_SESSION`; if invoked from inside a different session, it aborts before touching the remote socket unless `--allow-cross-session` is passed explicitly.

### 2. Three-tier ownership model

Operators frequently join sessions where the user already has running agents. Ownership avoids accidental interference while still keeping the session visible:

| # | Tier | Applies to | Permitted actions |
|---|---|---|---|
| 1 | Observe | Every agent and workspace in `$HERDR_SESSION` | `list`, `get`, `read`, `explain`, report status |
| 2 | Act | Agents started by the operator or explicitly handed off by the user | `prompt`, `wait`, `send-keys`, restart in same pane, worktree cleanup after merge |
| 3 | Protected | Unadopted agents or workspaces created by the user | Report only; ask before steering; never close |

### 3. Worktree isolation and file handoffs

Concurrent edits to the same working directory create silent overwrites and broken builds.

- **Different repositories**: each specialist gets its own Herdr workspace rooted at its repository.
- **Same repository, parallel tasks**: the operator creates a dedicated Git worktree (`herdr worktree create` or `git worktree add`) for each additional builder.
- **No `git stash` in worktree repos**: Git shares a single stash list across all worktrees of a repository. Specialists capture baselines using `git show <base>:<path>` or temporary scratch files.
- **File handoffs**: when output from Area A feeds Area B, write a handoff document (`templates/handoff.md`) containing verified facts, changed interfaces, test commands, and open failures.

### 4. Separation of execution and verification

A specialist's final message is a claim, not proof. The operator owns integration review:

1. Inspect `git status` and `git diff` across modified areas.
2. Run project tests, linters, or build checks directly (or confirm exit status and output from a clean test pane).
3. Record lasting architectural or routing decisions in `decisions.md`.
4. Clean up merged worktrees and report once to the user.

### 5. Security and policy gates

- **Zero auto-approvals**: login screens, folder-trust prompts, hook reviews, OS permission dialogs, and command escalation prompts always go verbatim to the user.
- **Approval-gated harnesses**: any kind listed in `profile.json`'s `require_approval_kinds` (for example harnesses backed by non-ZDR providers) is rejected by `herdr-operator up` so an automated run cannot launch them silently.
- **Privacy boundary**: keep secrets, `.env` files, credentials, and private customer data restricted to approved, trusted harnesses.

## Profile layout

By default profiles live in `~/.config/herdr-operator/profiles/<project>/` (override with `$HERDR_OPERATOR_HOME` or `$XDG_CONFIG_HOME`):

```text
~/.config/herdr-operator/
├── profiles/
│   └── acme-app/
│       ├── profile.json      # Work areas, agent kinds, policy gates
│       ├── OPERATOR.md       # Project scope, ownership, contracts
│       ├── decisions.md      # Running decisions and model/quota routing
│       ├── CLAUDE.md         # Entry stub pointing to OPERATOR.md
│       ├── AGENTS.md         # Entry stub for Codex / OpenCode / pi / omp
│       └── GEMINI.md         # Entry stub for Gemini CLI / Antigravity
└── runtime/
    └── acme-app/
        └── server.log        # Detached Herdr server log when started by CLI
```

## Optional ecosystem adapters

`herdr-operator` stays intentionally small and self-contained. Teams with existing infrastructure can add adapter sections directly in `OPERATOR.md`:

| # | Adapter | Recommended integration pattern |
|---|---|---|
| 1 | Knowledge base / wiki | Query project context during startup (section 2) and write lasting architectural decisions alongside `decisions.md`. |
| 2 | Issue / task tracker | Search for duplicates before filing issues, claim tasks before specialist dispatch, and attach deliverable paths on completion. |
| 3 | Shared GUI / browser MCP daemon | Run one daemon per machine, connect each agent via its own MCP client process, assign a unique session label per agent, and never drive one window from two agents at once. |
