---
name: offload
description: >
  Offload heavy coding, refactoring, testing, documentation, or parallel build jobs to remote
  Google Colab VMs running headless Claude Code or other CLI harnesses, then pull back verified
  git bundles, patch tarballs, and reports while guaranteeing VM teardown and tracking Compute
  Unit (CU) spend. Use whenever asked to "/offload", "offload to colab", "run this on colab",
  or when fanning out multiple independent repo jobs in parallel. Never upload confidential repos
  or unredacted secrets.
---

# Offload (`/offload`)

Run autonomous engineering, audit, test, or content jobs on ephemeral Google Colab VMs (high-mem CPU, T4, or L4) using subscription OAuth (zero per-token API spend), pull verified Git bundles back to local disk, and tear down every VM automatically on exit.

## Hard safety rules

1. **Confidentiality gate (mandatory)**: Never upload confidential repositories, client private data, `.env` files, credentials, or unredacted PII to Colab. Configure `OFFLOAD_DENY_PATTERNS` (colon-separated path patterns); the runner refuses matching paths with exit code `3` and strips `.env*`, `*.pem`, `*.key`, and SSH private keys from non-git tarballs. Run `gitleaks` or a deny-list scan before staging sensitive projects.
2. **Subscription OAuth only**: Never pass paid API keys unless explicitly authorized. Use the local OAuth token (`~/.config/claude-code/oauth-token` or `$CLAUDE_OAUTH_TOKEN_FILE`).
3. **Guaranteed teardown**: Every run traps `EXIT INT TERM` to stop its Colab session. Always confirm `colab --auth=oauth2 sessions` shows `0` active VMs (`0.00/hr`) after a batch finishes.
4. **Dry-run before risky packs**: Pass `--dry-run` to pack locally, verify confidentiality guards, and inspect payload size without spending Compute Units.
5. **Verify locally before pushing**: Pulling a bundle never auto-pushes to GitHub or production. Inspect `report.md`, fetch into a clean local branch, run local tests and secret scans, then push.

## Workflow

1. **Check Colab balance and active sessions**:
   ```bash
   bash scripts/colab-usage.sh
   ```
2. **Write a crisp self-contained brief** (`/path/to/brief.md`) specifying:
   - Exact branch name to create from base `HEAD`.
   - Scope, acceptance criteria, non-negotiable constraints, and forbidden files.
   - Exact test, build, and lint commands the remote agent must run and pass before committing.
   - Requirement to write a concise summary to `/content/out/report.md`.
3. **Launch one or more parallel runs**:
   ```bash
   bash scripts/colab-claude-run.sh \
     <session-name> \
     <local-repo-dir> \
     <brief-file> \
     <output-dir> \
     [--ref <local>:<remote>] \
     [--std-mem | --gpu T4 | --gpu L4] \
     [--model opus] \
     [--effort high] \
     [--timeout 7200] \
     [--dry-run]
   ```
   - Default shape is `--high-mem` with automatic fallback to `--gpu T4` and `--gpu L4`, plus automatic VM recycle on bad Colab proxy regions.
   - Fan out independent repos or non-overlapping branches in parallel background tasks; do not poll in tight loops.
4. **Collect and integrate outputs** (`<output-dir>/`):
   - `result.bundle`: full Git bundle (`git fetch <output-dir>/result.bundle HEAD:refs/heads/<branch>`).
   - `patches.tar.gz`: `git format-patch` fallback.
   - `report.md`: remote agent summary and test evidence.
   - `commits.txt`, `start_sha.txt`, `end_sha.txt`, `branch.txt`, `git_status.txt`, `uncommitted.patch`, `runner.log`.
5. **Confirm teardown and report Compute Unit spend**:
   ```bash
   bash scripts/colab-usage.sh
   ```
   Record starting CU, spent CU, remaining CU, and active VMs (`0`) in your summary.

## Cross-harness compatibility

Any agent harness (Claude Code, Codex, Antigravity, Gemini CLI, Grok CLI, OpenCode, `oh-my-pi`, or plain shell scripts) invokes the same bash entry point (`scripts/colab-claude-run.sh`). Keep prompts, paths, and outputs file-based so orchestrators stay light on context.
