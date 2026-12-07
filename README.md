# Mr-Godot Agent Skills (`Mr-Godot/agent-skills`)

Open-source, cross-harness AI agent skills, field manuals, validators, and zero-dependency CLIs for Claude Code, Codex CLI, Antigravity (`agy`), Gemini CLI, Grok CLI, OpenCode, Cursor, and `oh-my-pi`.

Maintained by [@Mr_Godot](https://x.com/Mr_Godot). Every skill under `skills/<name>/` is self-contained, follows the standard `SKILL.md` format, avoids vendor-locked tool names, and ships with automated tests and documentation.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-6-cyan.svg)](#skills-catalog)
[![Tests](https://img.shields.io/badge/tests-Python%20%2B%20Node-green.svg)](#verification)

---

## Skills catalog

| # | Skill | Command | Companion Tools | Purpose | Docs |
|---|---|---|---|---|---|
| 1 | `operator` | `/operator` | `herdr-operator` CLI | Multi-agent project session operator for [Herdr](https://herdr.dev): single-session isolation (Rule 0a), 9-state triage matrix, Git worktree discipline, and 21 field lessons | [README](skills/operator/README.md) / [SKILL.md](skills/operator/SKILL.md) |
| 2 | `offload` | `/offload` | `colab-claude-run.sh`, `colab-usage.sh` | Offload parallel builds, refactors, and tests to ephemeral Google Colab VMs via subscription OAuth with confidentiality gates, `--dry-run`, and guaranteed VM teardown | [README](skills/offload/README.md) / [SKILL.md](skills/offload/SKILL.md) |
| 3 | `visual-html-report` | `/visual-html-report` | `validate-report.py`, live demo HTML | Low-density, visual-first dark HTML reports with interactive SVG/Canvas diagrams, 10 to 16 word cards, Wrong vs Fixed visuals, and folded `<details>` drawers | [README](skills/visual-html-report/README.md) / [SKILL.md](skills/visual-html-report/SKILL.md) |
| 4 | `x-playbook` | `/x-playbook` | `lint-draft.py` | Scored 0 to 100 X (Twitter) posting and launch playbook grounded in live `xai-org/x-algorithm` production weights (`param.rs`) with deterministic pre-flight draft linter | [README](skills/x-playbook/README.md) / [SKILL.md](skills/x-playbook/SKILL.md) |
| 5 | `audit-before-run` | `/audit-before-run` | `verify-install.sh` | Source-first security audit, `build.rs`/lockfile supply-chain review, minimal patching, and SHA-256 verified local install for third-party desktop/CLI apps | [README](skills/audit-before-run/README.md) / [SKILL.md](skills/audit-before-run/SKILL.md) |
| 6 | `security-audit` | `/security-audit` | `validate-findings.cjs`, `validate-coverage-ledger.cjs` (65 tests) | Defensive, source-first security audit and pen-test workflow: guidance mode vs 6-phase audit mode, strict write isolation, deterministic coverage ledger, and 10 domain guides | [README](skills/security-audit/README.md) / [SKILL.md](skills/security-audit/SKILL.md) |

## Quickstart

Clone once and install all skills (or pick individual skills):

```bash
git clone https://github.com/Mr-Godot/agent-skills.git
cd agent-skills

# List available skills
./install.sh --list

# Install all skills into detected local harness directories
./install.sh

# Or install selected skills only
./install.sh --skill operator --skill visual-html-report
```

Preview without modifying files using `--dry-run`, copy instead of symlinking with `--copy`, or remove cleanly with `--uninstall`.

## Supported AI harnesses

| # | Harness | Default skill directory | Install flag |
|---|---|---|---|
| 1 | Claude Code | `~/.claude/skills/<skill>` | `./install.sh --harness claude` |
| 2 | Codex CLI | `~/.codex/skills/<skill>` | `./install.sh --harness codex` |
| 3 | Antigravity (`agy`) / Gemini CLI | `~/.gemini/config/skills/<skill>` | `./install.sh --harness gemini` |
| 4 | Shared agent standard (`.agents`) | `~/.agents/skills/<skill>` | `./install.sh --harness agents` |
| 5 | All detected harnesses (default) | All existing directories above | `./install.sh` |

## Repository layout

```text
agent-skills/
├── README.md                    # Skill catalog and install guide
├── install.sh                   # Multi-skill, multi-harness installer
├── scripts/check.sh             # Repo-wide test, frontmatter, JSON, and syntax verifier
└── skills/
    ├── audit-before-run/        # Source-first third-party app audit and verified install
    ├── offload/                 # Ephemeral Google Colab VM offload runner
    ├── operator/                # Named Herdr project session operator + CLI
    ├── security-audit/          # 6-phase source-first security audit + 10 domain guides
    ├── visual-html-report/      # Visual-first dark HTML reports + validator + live demo
    └── x-playbook/              # Code-grounded X/Twitter playbook + draft linter
```

## Verification

Run every check across all 6 skills (frontmatter, JSON schemas, Python unit tests, 65 Node.js `security-audit` tests, and shell syntax):

```bash
./scripts/check.sh
```

## Contributing and security

- Add or improve skills by following [CONTRIBUTING.md](CONTRIBUTING.md).
- Read [SECURITY.md](SECURITY.md) for security invariants and vulnerability reporting.
- Release notes live in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. Copyright (c) 2026 [Mr-Godot](https://x.com/Mr_Godot). See [LICENSE](LICENSE).
