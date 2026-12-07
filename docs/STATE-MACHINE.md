# Agent state machine and triage runbooks

Herdr exposes five detection states (`idle`, `working`, `done`, `blocked`, `unknown`). In real multi-agent sessions, lifecycle status alone is not enough because:

- Some harnesses render trust or hook dialogs that Herdr still classifies as `idle`.
- Some harnesses settle to `idle` or `done` while waiting on a background shell or subagent.
- Alternate-screen clearing can leave `agent read` blank after a turn finishes.

Always combine `herdr agent list` with `herdr agent read <name> --source recent-unwrapped --lines 60`.

## State diagram

```mermaid
stateDiagram-v2
    [*] --> READY: agent start + clean pane read
    [*] --> BLOCKED_DIALOG: trust / hooks / auth dialog
    READY --> ACTIVE: agent prompt
    ACTIVE --> WAITING_BG: prompt quiet, bg job running
    ACTIVE --> FINISHED_ASK: turn ended with question
    ACTIVE --> READY: turn completed cleanly
    ACTIVE --> STUCK: no output across 2 reads / loop
    ACTIVE --> BLOCKED_QUESTION: interactive question panel
    ACTIVE --> BLOCKED_DIALOG: permission / escalation dialog
    ACTIVE --> UNKNOWN: unclassified or blank read
    WAITING_BG --> READY: bg job finishes
    WAITING_BG --> STUCK: bg job stalled
    FINISHED_ASK --> ACTIVE: operator or user answers
    STALE --> ACTIVE: operator clears blocker + verify
    STUCK --> ACTIVE: esc + status prompt or restart
    BLOCKED_QUESTION --> ACTIVE: operator answers in scope
    BLOCKED_DIALOG --> READY: human resolves dialog
    UNKNOWN --> READY: explain + session log verified
```

## Nine classifications and recovery playbooks

### 1. `READY`
- **Signal**: `idle` or `done`; clean interactive prompt; no pending question, error, or dialog.
- **Action**: Dispatch the next bounded assignment.

### 2. `ACTIVE`
- **Signal**: `working`; pane output advances across consecutive reads.
- **Action**: Do not interrupt. Wait in the background using `herdr agent wait <name>` (omitting `--until` matches `idle`, `done`, and `blocked`).

### 3. `WAITING_BG`
- **Signal**: `idle` or `done`; footer or last lines indicate a running background shell, subagent, or child CLI.
- **Action**: Healthy wait. Re-read after a few minutes and inspect target files/logs on disk. Do not treat as finished or stuck unless the underlying process stops making progress.

### 4. `FINISHED_ASK`
- **Signal**: `idle` or `done`; last message ends with a question or asks for permission to proceed.
- **Action**: If the question falls inside the user's already-approved objective, answer concisely via `herdr agent prompt`. If it involves scope change, spending, external sends, or destructive deletes, escalate one crisp recommendation to the user.

### 5. `STALE`
- **Signal**: `idle` or `done`; agent still reports an earlier blocker (for example a stopped service or missing file) that has since been resolved.
- **Action**: Tell the agent the blocker is fixed, ask it to run one quick check confirming the fix, and resume its brief.

### 6. `STUCK`
- **Signal**: `working` with identical output across two reads spaced several minutes apart, a repeated error loop, or a hung wait command.
- **Action**:
  1. Send canonical escape: `herdr agent send-keys <name> esc`.
  2. Read the pane (`herdr agent read <name> --source recent-unwrapped --lines 40`).
  3. Prompt the agent to report what failed and resume cleanly.
  4. If still wedged, restart the agent in the same pane with a fresh copy of its bounded brief (plus any facts already written to disk).

### 7. `BLOCKED_QUESTION`
- **Signal**: `blocked`; `herdr agent read <name> --source visible` shows a non-security clarification prompt (such as an interactive question panel).
- **Action**: Verify it is NOT a trust, login, or command-approval dialog. If inside approved scope, open and answer via `herdr agent send-keys` / `herdr pane send-text`, then verify with `agent read --source visible`.

### 8. `BLOCKED_DIALOG`
- **Signal**: `blocked`, OR `idle` while `agent read` shows "Trust this folder?", "Hooks need review", OAuth login, OS permissions, or "Would you like to run the following command?".
- **Action**: Stop immediately. Never send Enter or answer on the user's behalf. Quote the exact dialog text to the user and wait.

### 9. `UNKNOWN`
- **Signal**: `unknown` status, or blank output from `agent read` and `pane read` after a finished turn.
- **Action**:
  1. Run `herdr agent explain <name> --json` to inspect why detection failed.
  2. Check the harness's local session log on disk (UTC timestamps):
     - Claude Code: `~/.claude/projects/<encoded-cwd>/<session-id>.jsonl`
     - Codex: `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`
  3. Inspect observable filesystem state (`git status`, expected output files) before nudging.
