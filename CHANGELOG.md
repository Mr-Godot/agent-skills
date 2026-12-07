# Changelog

All notable changes to `herdr-operator` are documented here.

## [1.0.0] - 2026-12-07

### Added
- Harness-agnostic `/operator` skill (`SKILL.md`) aligned with Herdr `0.9.5+` (all 24 agent kinds, `herdr agent explain`, canonical `esc` keys, bare `herdr agent wait`, and Git worktree isolation).
- Nine-state agent triage matrix (`READY`, `ACTIVE`, `WAITING_BG`, `FINISHED_ASK`, `STALE`, `STUCK`, `BLOCKED_QUESTION`, `BLOCKED_DIALOG`, `UNKNOWN`) and three-tier ownership model.
- Field manual (`LESSONS.md`) documenting 21 real-world multi-agent failure modes and fixes.
- Zero-dependency Python 3 CLI (`bin/herdr-operator`) with `init`, `area add/rm`, `up`, `status`, `doctor`, and `list`, plus built-in Rule 0a cross-session protection and `require_approval_kinds` policy gates.
- Multi-harness installer (`install.sh`) supporting Claude Code, Codex, Antigravity/Gemini CLI, and `~/.agents/skills/`.
- Full documentation (`docs/ARCHITECTURE.md`, `docs/STATE-MACHINE.md`, `docs/PROFILE-SCHEMA.md`, `docs/HARNESS-GUIDES.md`), starter templates, `examples/acme-app/`, `scripts/check.sh`, and unit test suite.
