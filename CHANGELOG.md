# Changelog

All notable changes to `Mr-Godot/agent-skills` are documented here.

## [1.0.0] - 2026-12-07

### Added
- Multi-skill repository structure under `skills/<name>/` with auto-discovering `./install.sh` and `./scripts/check.sh`.
- **`/operator`** (`skills/operator/`):
  - Harness-agnostic `/operator` skill (`SKILL.md`) aligned with Herdr `0.9.5+` (all 24 agent kinds, `herdr agent explain`, canonical `esc` keys, bare `herdr agent wait`, and Git worktree isolation).
  - Nine-state agent triage matrix (`READY`, `ACTIVE`, `WAITING_BG`, `FINISHED_ASK`, `STALE`, `STUCK`, `BLOCKED_QUESTION`, `BLOCKED_DIALOG`, `UNKNOWN`) and three-tier ownership model.
  - Field manual (`LESSONS.md`) documenting 21 real-world multi-agent failure modes and fixes.
  - Zero-dependency Python 3 CLI (`bin/herdr-operator`) with `init`, `area add/rm`, `up`, `status`, `doctor`, and `list`, plus built-in Rule 0a cross-session protection and `require_approval_kinds` policy gates.
  - Full documentation (`docs/`), templates (`templates/`), `examples/acme-app/`, and unit test suite (`tests/`).
