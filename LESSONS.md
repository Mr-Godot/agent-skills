# Operator field manual (`LESSONS.md`)

Battle-tested failure modes from real multi-agent [Herdr](https://herdr.dev) sessions. Keep this file next to `SKILL.md`, read it at startup, and append every repeatable fix you discover using the format: **Title.** Problem / Signal / Fix.

## 1. Startup, auth, and trust dialogs

1. **Startup hooks or trust dialog misreported as `idle`.**
   - Problem: Herdr can classify an unfamiliar startup hooks or trust prompt as `idle` instead of `blocked`.
   - Signal: `herdr agent list` shows `idle`, while `herdr agent read` displays "Hooks need review" or a folder trust menu.
   - Fix: Always run `herdr agent read <name> --source recent-unwrapped --lines 40` right after `herdr agent start`, before sending any prompt. Escalate the exact dialog text to the user; never answer it yourself.

2. **Trust prompt blocks unattended startup in a new folder.**
   - Problem: Starting a coding agent in a newly created or untrusted repository stops at a folder-trust dialog while the user is away.
   - Signal: `herdr agent start` returns `agent_not_ready ... blocked during startup`; `herdr agent wait` times out.
   - Fix: Never press Enter or bypass trust prompts. Initialize and start new-repo specialists while the user is present to approve once. If the user is away and the task is bounded/read-only, close the workspace you created first (so a delayed click cannot launch a duplicate run) and run an in-harness subagent instead.

3. **Auth failure on agent launch.**
   - Problem: A specialist opens into an OAuth login screen or expired-token error.
   - Signal: Pane shows an auth error instead of the harness's normal status footer.
   - Fix: Ask the user to re-authenticate. Confirm the active model appears in the footer before dispatching work.

4. **Configured model disappears or becomes unsupported mid-plan.**
   - Problem: A provider deprecates or restricts a model slug on subscription auth, shifting the interactive `/model` picker.
   - Signal: Agent drops to `done` right after a prompt with an unsupported-model error.
   - Fix: Never send blind number keys into a model picker (scroll state persists and picks wrong entries). Read the pane first, select a listed model deliberately or route work to another approved harness, update `decisions.md`, and notify the user.

5. **Manually started agent has no name.**
   - Problem: An agent launched by hand inside a pane has no registered Herdr name.
   - Signal: `herdr agent list` shows `None` (or empty) for the name.
   - Fix: Assign a clear name with `herdr agent rename <pane-id> <area-name>` so prompts and waits target it cleanly.

## 2. Prompting, waiting, and state detection

6. **`agent prompt --wait --timeout` returns `timeout` while the agent is actively working.**
   - Problem: Submission succeeded, but the specialist's turn takes longer than `--timeout`.
   - Signal: Command exits with `timeout`, yet `herdr agent get <name>` reports `working`.
   - Fix: Do not resend the prompt. Switch to a background `herdr agent wait <name>` (omitting `--until` matches `idle`, `done`, and `blocked`).

7. **`herdr agent prompt --timeout` without `--wait` fails.**
   - Problem: Passing `--timeout` without `--wait` is rejected by the CLI.
   - Signal: CLI exits with status 2.
   - Fix: Always pair `--wait --timeout <ms>`, or omit `--timeout`.

8. **`herdr agent read` returns blank output for a finished (`done`) agent.**
   - Problem: Alternate-screen clearing or buffer rollover can leave both `agent read` and `pane read` empty once a turn ends.
   - Signal: Status is `done` or `unknown`, read output is empty.
   - Fix: Run `herdr agent explain <name> --json`, then inspect the harness's local session log directly (for example Claude Code under `~/.claude/projects/<encoded-cwd>/<session-id>.jsonl` or Codex under `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`; timestamps are UTC).

9. **`idle` or `done` while a background shell or subagent is still running.**
   - Problem: Some harnesses settle to `idle` or `done` while waiting on their own background tasks.
   - Signal: Status shows `idle` or `done`, while the pane footer says a background shell or subagent is still running.
   - Fix: Treat as `WAITING_BG` (healthy wait), not `FINISHED` or `STUCK`. Re-read twice a few minutes apart and check observable output files before nudging.

10. **Interactive question panel (`blocked`, non-security).**
    - Problem: A specialist opens an in-TUI clarification prompt (for example a Codex question panel) asking the operator a routine design or scope question.
    - Signal: Status is `blocked`; `herdr agent prompt` fails with `requires interactive input`.
    - Fix: Inspect with `herdr agent read <name> --source visible`. Confirm it is NOT a security/trust/permission dialog. If it is inside approved scope, navigate with `herdr agent send-keys <name> shift+left`, send the answer via `herdr pane send-text <pane> "<answer>"`, confirm with `herdr agent send-keys <name> enter` (twice if the first only commits text), and verify with `agent read --source visible`.

11. **Stale agent view of external state.**
    - Problem: A specialist believes it is waiting on a build, test run, or batch that already finished.
    - Signal: Agent says "waiting for X" while files, commits, or database counts prove X is done.
    - Fix: Verify observable state yourself first, then send the agent the exact facts and tell it not to repeat completed work.

12. **Headless child CLI hangs on open stdin.**
    - Problem: A non-interactive CLI invoked in the background (such as `codex exec`) blocks forever waiting for additional stdin.
    - Signal: `ps` shows the child process at 0% CPU for 10+ minutes with a tiny log reading "Reading additional input from stdin...".
    - Fix: Prefer visible Herdr panes for interactive specialists. When running headless CLI commands, always redirect `< /dev/null`.

## 3. Sandbox, Git, and worktrees

13. **Sandboxed `workspace-write` agents cannot reach network, local sockets, or write `.git/index.lock`.**
    - Problem: Sandboxed builders fail on SSH, local APIs, git commits, or OS tools outside their workspace boundary.
    - Signal: `Connection refused` or `Unable to create .git/index.lock: Operation not permitted`.
    - Fix: Pre-collect external context into files inside the specialist's working directory before prompting. Tell the specialist upfront that it cannot commit; the operator reviews the diff and creates scoped commits after verification.

14. **Sandboxed builder stalls overnight on an escalation approval prompt.**
    - Problem: A `workspace-write` agent invokes `ps`, `lsof`, `ssh`, or another restricted command and blocks indefinitely waiting for approval.
    - Signal: `herdr agent list` shows `blocked` with "Would you like to run the following command?".
    - Fix: Never auto-approve. Pre-collect needed system reads into files, and include this rule in every sandboxed brief: "Never request command escalation; write `OPERATOR READ NEEDED: <command>` and stop." If already wedged, close the workspace you created and start fresh with that rule.

15. **`git stash` crosses Git worktrees.**
    - Problem: Git's stash stack is shared across all worktrees of a repository.
    - Signal: A specialist runs `git stash pop` and pulls in unrelated edits from a sibling worktree.
    - Fix: Forbid `git stash` in multi-worktree repositories. Capture baselines with `git show <base>:<path>` or copy snapshots into scratch files.

16. **Validation agent aborts on the first failed check repeatedly.**
    - Problem: A validator or migration agent stops at check 1 of N, forcing slow serial fix cycles.
    - Signal: One error per turn with no full summary.
    - Fix: Require a complete dry-run pass that collects every failure without mutating state, fix all failures together, then apply in one verified pass.

17. **Subagent or builder push to `main` blocked by permission policy.**
    - Problem: A builder passes all tests and checks, then gets denied when attempting `git push`.
    - Signal: Specialist reports push denied after all gates are green.
    - Fix: Builders stop before pushing. Once all acceptance gates are verified and the user has approved landing the work, the operator runs the fast-forward push and removes merged worktrees itself. Never force-push or amend without approval.

18. **Orphaned shell wait loops (`while pgrep -f ...`).**
    - Problem: `pgrep -f "<pattern>"` matches the waiting shell's own command line, keeping the loop alive for days after the job finishes and blocking worktree cleanup.
    - Signal: `lsof -d cwd` shows lingering shell/`sleep` processes holding a removed directory.
    - Fix: Always use `herdr agent wait` or harness background notifications instead of shell polling loops. If waiting on a raw process is unavoidable, wait on an explicit PID (`wait $pid` or `kill -0 $pid`). Check `lsof -d cwd` before removing worktrees.

19. **Deny-list scan does not gate a public publish command.**
    - Problem: A hygiene check prints matches but exits 0 or runs unchained, allowing sensitive text to be published.
    - Signal: Private paths, hostnames, or tokens appear in a public repo or issue history.
    - Fix: Every hygiene/privacy scanner must exit nonzero on any hit and gate the publish command with `&&` (or run and verify zero hits before creating the remote). Remember that public Git history and GitHub issue edit history retain earlier revisions.

## 4. Multi-session isolation and shared daemons

20. **Cross-session contamination (starting agents in the wrong Herdr session).**
    - Problem: An operator reuses an old pane ID or passes another project's session name, spawning stray agents in a neighboring session.
    - Signal: Unexpected workspace labels or agents appear in another project's `herdr agent list`.
    - Fix: Enforce `SKILL.md` section 0a strictly and use `herdr-operator`, which refuses cross-session starts whenever `$HERDR_SESSION` differs from the target project. Always derive pane and workspace IDs from the current session's live list.

21. **Multiple agents sharing one computer-use or browser MCP daemon.**
    - Problem: Launching duplicate OS-level GUI/browser daemons breaks permission grants and causes focus collisions.
    - Signal: MCP disconnects or agents type into each other's windows.
    - Fix: Run one shared daemon per machine, connect each specialist via its own MCP client process, give each specialist a unique session label (its agent name), and never let two agents drive the same application window concurrently.
