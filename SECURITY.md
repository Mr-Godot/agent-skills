# Security policy

`herdr-operator` orchestrates local coding agents inside a single named Herdr terminal session. Its security model rests on four hard boundaries:

1. **Single-session isolation (Rule 0a)**: `herdr-operator up` refuses to target a different session when invoked from inside an active `$HERDR_SESSION`, preventing prompt-injected or confused agents from spawning processes in neighboring projects.
2. **Input validation**: project and area names are strictly regex-validated to prevent path traversal (`..`), shell injection, and profile escape.
3. **No auto-approval of security dialogs**: `SKILL.md` forbids operators from answering login, folder-trust, hooks, OS grant, or command-escalation prompts on a user's behalf.
4. **Approval-gated harnesses**: `require_approval_kinds` in `profile.json` prevents automated startup of agent harnesses that require explicit human review (for example non-ZDR providers).

## Reporting a vulnerability

If you discover a security bug (such as a session-isolation bypass, path traversal, or unsafe command construction in `bin/herdr-operator` or `install.sh`), please open a GitHub Security Advisory on `Mr-Godot/herdr-operator` or report it privately before disclosing publicly.
