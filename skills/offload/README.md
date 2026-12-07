# `/offload`: Ephemeral Google Colab Offload for Coding Agents

**Part of [`Mr-Godot/agent-skills`](../../README.md).** Offload heavy builds, refactors, audits, test suites, or parallel repo tasks to ephemeral Google Colab VMs using your subscription OAuth token, pull verified Git bundles back to local disk, and guarantee VM teardown on exit.

```mermaid
flowchart LR
    Local["Local Repo + brief.md"] --> Guard["Confidentiality Gate<br/>Deny patterns + secret exclusions"]
    Guard --> Pack["git bundle / tar.gz"]
    Pack --> VM["Fresh Colab VM<br/>(--high-mem / T4 / L4)"]
    VM --> Agent["Headless Coding Agent<br/>(unprivileged worker user)"]
    Agent --> Pull["Pull result.bundle +<br/>patches.tar.gz + report.md"]
    Pull --> Stop["Guaranteed VM Teardown<br/>(EXIT / INT / TERM trap)"]
```

## Quickstart

Requirements: [google-colab-cli](https://pypi.org/project/google-colab-cli/) (`colab` on `PATH`), Claude Code subscription OAuth token at `~/.config/claude-code/oauth-token` (or `$CLAUDE_OAUTH_TOKEN_FILE`), Git, and Bash.

```bash
# Install skill from repo root
./install.sh --skill offload

# Check current Colab Compute Units and active sessions
bash skills/offload/scripts/colab-usage.sh

# Dry-run first (verifies confidentiality gate and payload size with 0 CU spend)
bash skills/offload/scripts/colab-claude-run.sh \
  demo-job \
  /path/to/repo \
  /path/to/brief.md \
  /tmp/offload-out \
  --dry-run

# Run for real
bash skills/offload/scripts/colab-claude-run.sh \
  demo-job \
  /path/to/repo \
  /path/to/brief.md \
  /tmp/offload-out \
  --model opus --effort high
```

## Safety guarantees

1. **Confidentiality gate**: set `OFFLOAD_DENY_PATTERNS="private-repo:client-data:secrets"` (colon-separated) to refuse matching paths with exit code `3`. Non-git tarballs automatically strip `.env`, `.env.*`, `*.pem`, `*.key`, `id_rsa`, and `id_ed25519`.
2. **No API-key billing surprises**: uses subscription OAuth (`CLAUDE_CODE_OAUTH_TOKEN`), deletes the uploaded token immediately after loading into a `0600` worker file, and deletes that file once sourced.
3. **Guaranteed VM teardown**: `trap cleanup EXIT INT TERM` always stops the Colab session on success, failure, or interrupt.
4. **No remote push**: remote agents commit only on a local Git branch inside the VM and return `result.bundle` + `patches.tar.gz` for local review before you ever push.

## Options

| # | Flag / Env | Default | Purpose |
|---|---|---|---|
| 1 | `--std-mem` / `--gpu T4` / `--gpu L4` | `--high-mem` | Colab runtime shape (falls back to T4 then L4 automatically) |
| 2 | `--ref <local>:<remote>` | none | Upload read-only reference files/dirs to `/content/refs/<remote>` (repeatable) |
| 3 | `--model <name>` | `opus` | Model passed to headless Claude Code |
| 4 | `--effort <level>` | `high` | Reasoning effort level |
| 5 | `--timeout <sec>` | `7200` | Remote execution timeout in seconds |
| 6 | `--dry-run` | off | Pack and validate safety locally without starting a Colab VM |
| 7 | `OFFLOAD_DENY_PATTERNS` | unset | Colon-separated path patterns refused with exit code `3` |

## Tests

```bash
python3 -m unittest discover -s skills/offload/tests -v
```
