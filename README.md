# Mr-Godot Agent Skills (`Mr-Godot/agent-skills`)

Open-source, cross-harness AI agent skills, field manuals, and zero-dependency CLIs for Claude Code, Codex CLI, Antigravity (`agy`), Gemini CLI, Grok CLI, OpenCode, Cursor, and `oh-my-pi`.

Every skill in this repository is self-contained under `skills/<name>/`, follows the standard `SKILL.md` format, avoids vendor-locked tool names, and ships with tests and documentation.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/CLI-Python%203.9%2B%20stdlib%20only-yellow.svg)](skills/operator/bin/herdr-operator)

---

## Skills catalog

| # | Skill | Command | Companion CLI | Purpose | Docs |
|---|---|---|---|---|---|
| 1 | `operator` | `/operator` | `herdr-operator` | Multi-agent project session operator for [Herdr](https://herdr.dev): single-session isolation (Rule 0a), 9-state agent triage matrix, Git worktree discipline, 21 field lessons, and profile/doctor CLI | [README](skills/operator/README.md) / [SKILL.md](skills/operator/SKILL.md) |

## Quickstart

Clone once and install all skills (or pick one):

```bash
git clone https://github.com/Mr-Godot/agent-skills.git
cd agent-skills

# List available skills
./install.sh --list

# Install all skills into detected local harness directories
./install.sh

# Or install a single skill
./install.sh --skill operator
```

Preview without changing files using `--dry-run`, copy instead of symlinking with `--copy`, or remove cleanly with `--uninstall`.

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
├── README.md              # Skill catalog and install guide
├── install.sh             # Multi-skill, multi-harness installer
├── scripts/check.sh       # Repo-wide test, frontmatter, JSON, and syntax verifier
└── skills/
    └── operator/          # /operator skill package (self-contained)
        ├── README.md
        ├── SKILL.md
        ├── LESSONS.md
        ├── bin/
        ├── docs/
        ├── templates/
        ├── examples/
        └── tests/
```

## Verification

Run all unit tests, `SKILL.md` frontmatter checks, JSON validations, and shell syntax checks across every skill:

```bash
./scripts/check.sh
```

## Contributing and security

- Add or improve skills by following [CONTRIBUTING.md](CONTRIBUTING.md).
- Read [SECURITY.md](SECURITY.md) for security invariants and vulnerability reporting.
- Release notes live in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. See [LICENSE](LICENSE).
