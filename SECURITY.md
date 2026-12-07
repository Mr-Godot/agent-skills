# Security policy

Skills and companion CLIs in `Mr-Godot/agent-skills` orchestrate local coding agents and developer tools. Every skill in this repository follows four hard security boundaries:

1. **Strict scope and session isolation**: skills that control multiplexers or external sessions (such as `/operator` with Rule 0a) refuse cross-session targets by default so a confused or prompt-injected agent cannot spawn processes in neighboring projects.
2. **Input validation**: names, paths, and identifiers in companion CLIs are strictly validated to prevent path traversal (`..`) and shell injection.
3. **No auto-approval of security dialogs**: skills must never answer login, folder-trust, hooks, OS permission, or command-escalation prompts on a user's behalf.
4. **Zero silent telemetry**: skills and CLIs never phone home, collect analytics, or exfiltrate user data.

## Reporting a vulnerability

If you discover a security bug (such as a session-isolation bypass, path traversal, or unsafe command construction in any skill or `install.sh`), please open a GitHub Security Advisory on `Mr-Godot/agent-skills` or report it privately before public disclosure.
