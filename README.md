<p align="center">
  <img src="assets/banner.svg" alt="Mr-Godot / agent-skills banner" width="100%">
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="#the-skills"><img src="https://img.shields.io/badge/skills-6%20ready-38bdf8.svg" alt="6 Skills"></a>
  <a href="#verify-everything"><img src="https://img.shields.io/badge/automated%20tests-89%20passing-34d399.svg" alt="89 Tests Passing"></a>
  <a href="https://x.com/Mr_Godot"><img src="https://img.shields.io/badge/by-@Mr__Godot-0e1522.svg" alt="by @Mr_Godot"></a>
</p>

## What this repo is

Every skill in this repository started as a real headache from running AI coding agents every day across multiple projects. Instead of repeating the same guardrails in every prompt, I turned the working playbooks into self-contained skills with companion scripts, validators, and unit tests.

They are **cross-harness** (Claude Code, Codex CLI, Antigravity, Gemini CLI, Grok CLI, OpenCode, Cursor, and `oh-my-pi`), **zero-telemetry**, and **MIT licensed**. Install one skill or all six in under 30 seconds.

---

## Pick the skill you need

| # | If you want to... | Skill | Jump to story |
|---|---|---|---|
| 1 | Run 3 to 6 coding agents in parallel inside one terminal session without them stepping on each other | `/operator-herdr` | [Read story](#1-operator-herdr-multi-agent-session-operator-for-herdr) |
| 2 | Run heavy builds, audits, or refactors on Google Colab VMs using your subscription instead of melting your laptop | `/offload` | [Read story](#2-offload-run-heavy-agent-jobs-on-ephemeral-google-colab-vms) |
| 3 | Stop agents from writing 4-page walls of text and get clean, visual dark HTML reports instead | `/visual-html-report` | [Read story](#3-visual-html-report-visual-first-dark-html-reports) |
| 4 | Review X (Twitter) posts and launch plans against the real 2026 algorithm weights instead of recycled 2023 advice | `/x-playbook` | [Read story](#4-x-playbook-code-grounded-x-twitter-strategy-and-draft-linter) |
| 5 | Safely inspect, patch, build, and install an untrusted third-party Rust or CLI app without running its GUI first | `/audit-before-run` | [Read story](#5-audit-before-run-source-first-audit-and-safe-local-install) |
| 6 | Run a real, evidence-first defensive security audit on a codebase without noise or false positives | `/security-audit` | [Read story](#6-security-audit-defensive-source-first-security-audits) |

---

## The skills

### 1. `/operator-herdr`: Multi-Agent Session Operator for [Herdr](https://herdr.dev)

**Why I built it.** Once you run three or four coding agents at the same time (say Codex on a backend, Claude on the frontend, Gemini on docs), the real bottleneck stops being code generation and becomes coordination. Agents silently stall on a folder-trust dialog while looking `idle`. Two agents edit the same repo and corrupt each other with `git stash`. Worst of all, an agent in Project A accidentally spawns or prompts a pane inside Project B.

**What it solves.** `/operator-herdr` turns one agent into a calm session operator scoped strictly to its own `$HERDR_SESSION`. It maps Herdr's raw status plus live terminal output into 9 clear states (`READY`, `ACTIVE`, `WAITING_BG`, `FINISHED_ASK`, `STALE`, `STUCK`, `BLOCKED_QUESTION`, `BLOCKED_DIALOG`, `UNKNOWN`), enforces Git worktrees for parallel edits, never auto-approves security or trust dialogs, and ships with 21 real-world failure modes and fixes (`LESSONS.md`) plus a zero-dependency Python CLI (`herdr-operator`) that blocks cross-session mistakes at the CLI level.

**Try saying:**
> `/operator-herdr`
> "Add a `backend` Codex specialist in a separate worktree, give it the API migration brief, and watch it until tests pass."

**Included:** [README](skills/operator-herdr/README.md) | [SKILL.md](skills/operator-herdr/SKILL.md) | [21 Field Lessons](skills/operator-herdr/LESSONS.md) | [`herdr-operator` CLI](skills/operator-herdr/bin/herdr-operator) | [Architecture & State Machine Docs](skills/operator-herdr/docs/STATE-MACHINE.md)

---

### 2. `/offload`: Run Heavy Agent Jobs on Ephemeral Google Colab VMs

**Why I built it.** Heavy Rust builds, large refactors, and parallel test suites crush a local machine when you try to run several at once. Meanwhile, paying raw API token rates for big autonomous runs burns money fast when you already pay for a coding subscription and have spare Google Colab compute.

**What it solves.** `/offload` packs a repository as a Git bundle (never uploading confidential folders or `.env`/key files), spins up a fresh Google Colab VM (high-mem CPU with automatic T4/L4 fallback), runs headless Claude Code inside an unprivileged worker user via subscription OAuth, pulls back `result.bundle`, `patches.tar.gz`, and `report.md` for local review, and traps `EXIT INT TERM` so the VM is guaranteed to shut down every time. Includes `--dry-run` so you can verify payload size and safety rules before spending a single Compute Unit.

**Try saying:**
> `/offload this repo to Colab: refactor the parser module, run the full test suite, and bring back a clean git bundle on branch feat/parser-v2.`

**Included:** [README](skills/offload/README.md) | [SKILL.md](skills/offload/SKILL.md) | [`colab-claude-run.sh`](skills/offload/scripts/colab-claude-run.sh) | [`colab-usage.sh`](skills/offload/scripts/colab-usage.sh) | [Tests](skills/offload/tests/test_offload.py)

---

### 3. `/visual-html-report`: Visual-First Dark HTML Reports

**Why I built it.** Ask an AI for an architecture plan, hardware brief, or system audit and it almost always hands you a 2,500-word wall of bullet points. Humans do not think in walls of text. One clean diagram, a side-by-side "Wrong vs Fixed" sketch, and three numbers tell you more in ten seconds than five pages of prose.

**What it solves.** `/visual-html-report` enforces a strict, low-density dark HTML format where visuals carry 80% of the explanation. Cards are capped at 10 to 16 plain words, trade-offs appear as side-by-side "Wrong vs Fixed" SVG diagrams, dense tables and BOMs stay folded inside closed `<details>` drawers, and everything compiles into one offline-friendly `.html` file. It includes a live demo and an automated `validate-report.py` script that checks every formatting rule before delivery.

<p align="center">
  <img src="assets/visual-html-report-preview.png" alt="Live preview of a dark visual HTML report generated with /visual-html-report" width="92%">
</p>

**Try saying:**
> `Use /visual-html-report to turn this architecture proposal into a single-file dark HTML brief with an interactive mode diagram and Wrong vs Fixed cards.`

**Included:** [README](skills/visual-html-report/README.md) | [SKILL.md](skills/visual-html-report/SKILL.md) | [Live Demo HTML](skills/visual-html-report/examples/demo-architecture-report.html) | [`validate-report.py`](skills/visual-html-report/scripts/validate-report.py) | [Tests](skills/visual-html-report/tests/test_visual_report.py)

---

### 4. `/x-playbook`: Code-Grounded X (Twitter) Strategy and Draft Linter

**Why I built it.** Almost every "tweet optimizer" prompt and blog post on the internet still repeats leaked 2023 weights (like "Blue verified gets 4x reach" or "reply gets 75x"). When I read the actual 2026 `xai-org/x-algorithm` code (`home-mixer/params/param.rs`), half of those myths were gone and several silent spam traps (like engagement bait or unedited LLM slop labels) could tank an account's non-follower reach for 7 days.

**What it solves.** `/x-playbook` scores every posting action from 0 to 100 directly against the real code weights (share via copy link `20`, mutual reply on root post `20`, report `-234`, negative cliff rules, 2-hour cold-start lift) and lists the exact file and line numbers. It ships with `lint-draft.py`, a deterministic pre-flight checker that blocks engagement bait and URL shorteners and flags hashtags, link-in-reply risks, and LLM punctuation cues before you post by hand.

**Try saying:**
> `Score this launch post with /x-playbook, check for any Section 3 spam blocks, and give me the single highest-leverage edit.`

**Included:** [README](skills/x-playbook/README.md) | [SKILL.md](skills/x-playbook/SKILL.md) | [`lint-draft.py`](skills/x-playbook/scripts/lint-draft.py) | [Tests](skills/x-playbook/tests/test_x_playbook.py)

---

### 5. `/audit-before-run`: Source-First Audit and Safe Local Install

**Why I built it.** You find an awesome open-source desktop app or CLI tool on GitHub and want to run it locally, but blindly downloading a release binary or running `cargo build` trusts both the release pipeline and compile-time hooks (`build.rs`, proc-macros, `postinstall` scripts) with your whole machine.

**What it solves.** `/audit-before-run` gives your coding agent a disciplined, source-first workflow for untrusted third-party apps (Rust-first with full guidance for Go, Node, Python, Swift, and C/C++). It keeps the GUI closed during review, audits `build.rs` and build hooks before compiling anything, runs lockfile vulnerability checks (`cargo-audit`, `cargo-deny`), gates unauthenticated localhost control endpoints behind explicit feature flags, backs up any existing app before replacing it, and verifies SHA-256 hashes and signing status with `verify-install.sh`.

**Try saying:**
> `Use /audit-before-run on ~/src/cool-rust-app: audit build.rs and Cargo.lock, check for localhost listeners, build release, and verify the local install without opening the GUI.`

**Included:** [README](skills/audit-before-run/README.md) | [SKILL.md](skills/audit-before-run/SKILL.md) | [`verify-install.sh`](skills/audit-before-run/scripts/verify-install.sh) | [Report Template](skills/audit-before-run/templates/AUDIT-INSTALL-REPORT.md) | [Tests](skills/audit-before-run/tests/test_audit_before_run.py)

---

### 6. `/security-audit`: Defensive, Source-First Security Audits

**Why I built it.** Most AI "security reviews" produce noisy checklists of generic advice ("consider adding rate limiting") with no proof of exploitability, no structured coverage tracking, and unsafe suggestions to poke live endpoints.

**What it solves.** `/security-audit` is a rigorous, source-first defensive audit framework with two explicit modes: **Guidance Mode** by default (fast, focused security advice without creating files) and **Full 6-Phase Audit Mode** when you explicitly ask for a codebase audit or pen test. Every confirmed finding requires a concrete trust-boundary violation, source evidence, and the smallest effective fix; anything missing from source is marked `needs_validation` with no inflated severity. Ships with 10 domain companion guides (Web/Auth, Client-Side, Local IPC, Protocols/RPC, Cloud, Data Isolation, Memory Safety, DoS, Supply Chain, and AI/LLM) plus strict JSON validators backed by 65 Node.js tests.

**Try saying:**
> `Run /security-audit in guidance mode on our JWT middleware and tell me if there is a real cross-tenant trust boundary bug.`
> `Run a full /security-audit (quick profile) on this repository and write the validated findings report.`

**Included:** [README](skills/security-audit/README.md) | [SKILL.md](skills/security-audit/SKILL.md) | [10 Domain Guides](skills/security-audit/ATTACK-CLASSES.md) | [`report-schema.json`](skills/security-audit/report-schema.json) | [Validators & 65 Tests](skills/security-audit/validate-findings.cjs)

---

## Install in 30 seconds

Clone once and run `./install.sh`. It automatically detects your installed AI coding harnesses and installs either all skills or just the ones you pick.

```bash
git clone https://github.com/Mr-Godot/agent-skills.git
cd agent-skills

# See what is available
./install.sh --list

# Install all 6 skills into every detected harness
./install.sh

# Or install only the skills you want
./install.sh --skill operator-herdr --skill visual-html-report
```

Add `--dry-run` to preview without changing files, `--copy` to copy instead of symlinking, or `--uninstall` to remove cleanly.

### Supported AI harnesses

| # | Harness | Installed path | Target flag |
|---|---|---|---|
| 1 | Claude Code | `~/.claude/skills/<skill>` | `./install.sh --harness claude` |
| 2 | Codex CLI | `~/.codex/skills/<skill>` | `./install.sh --harness codex` |
| 3 | Antigravity (`agy`) / Gemini CLI | `~/.gemini/config/skills/<skill>` | `./install.sh --harness gemini` |
| 4 | Shared `.agents` standard (OpenCode, Cursor, etc.) | `~/.agents/skills/<skill>` | `./install.sh --harness agents` |
| 5 | Auto-detect all installed harnesses (default) | All detected paths above | `./install.sh` |

---

## Verify everything

Every skill is verified by one command (YAML frontmatter checks, JSON schema validation, 24 Python unit tests, 65 Node.js security-audit tests, and shell syntax checks):

```bash
./scripts/check.sh
```

## FAQ

1. **Do any of these skills phone home or collect telemetry?**
   No. Zero analytics, zero hidden network calls. Everything runs locally on your machine (or on your own Google Colab account when you explicitly invoke `/offload`).
2. **Do I have to use Claude Code?**
   No. Every `SKILL.md` is written to be harness-agnostic and works in Claude Code, Codex CLI, Antigravity, Gemini CLI, Grok CLI, OpenCode, Cursor, and `oh-my-pi`.
3. **Can I contribute a skill or a field lesson?**
   Yes. Read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md), run `./scripts/check.sh`, and open a pull request.

## License

MIT. Copyright (c) 2026 [Mr-Godot](https://x.com/Mr_Godot). See [LICENSE](LICENSE) and [CHANGELOG.md](CHANGELOG.md).
