# Changelog

All notable changes to `Mr-Godot/agent-skills` are documented here.

## [1.1.0] - 2026-12-07

### Added
- **`/offload`** (`skills/offload/`): ephemeral Google Colab VM offload runner (`colab-claude-run.sh`) with `--dry-run`, `--timeout`, safe `job.env` escaping, configurable confidentiality guards, guaranteed VM teardown, and unit tests.
- **`/visual-html-report`** (`skills/visual-html-report/`): low-density, visual-first dark HTML report standard with clickable `@Mr_Godot` footer attribution pill, automated style-gate validator (`validate-report.py`), live self-contained demo HTML, and unit tests.
- **`/x-playbook`** (`skills/x-playbook/`): code-grounded 0 to 100 X (Twitter) posting and launch playbook referencing `xai-org/x-algorithm` production weights (`param.rs`), deterministic pre-flight draft linter (`lint-draft.py`), and unit tests.
- **`/audit-before-run`** (`skills/audit-before-run/`): source-first security audit, `build.rs`/lockfile supply-chain review, minimal patching, report template, SHA-256 backup/install verifier (`verify-install.sh`), and unit tests.
- **`/security-audit`** (`skills/security-audit/`): full source-first defensive security audit skill (guidance mode + 6-phase audit mode, 10 domain companion guides, strict JSON schema and coverage-ledger validators with 65 Node.js tests).

### Changed
- Renamed `skills/operator` to `skills/operator-herdr` (`/operator-herdr`) for immediate clarity when browsing the catalog.
- Upgraded `install.sh` to install complete skill packages (preserving companion scripts, validators, schemas, and docs).
- Upgraded `scripts/check.sh` to run Python `unittest`, Node.js `node --test`, frontmatter validation, JSON validation, and shell syntax checks across all skills.

## [1.0.0] - 2026-12-07

### Added
- Multi-skill repository structure under `skills/<name>/` with auto-discovering `./install.sh` and `./scripts/check.sh`.
- **`/operator`** (`skills/operator/`): harness-agnostic Herdr project session operator skill, 21-entry field manual, zero-dependency `herdr-operator` CLI, full docs, templates, `examples/acme-app/`, and unit tests.
