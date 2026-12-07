# Harness guides

`herdr-operator` works across all 24 agent kinds recognized by Herdr `0.9.5+` (`herdr agent start --help`). Any harness can serve as the Operator, and you can mix different harnesses across specialist workspaces in the same session.

## Supported Herdr kinds (v0.9.5)

`agy`, `amp`, `claude`, `cline`, `codex`, `copilot`, `cursor`, `devin`, `droid`, `gemini`, `grok`, `hermes`, `kilo`, `kimi`, `kiro`, `letta`, `maki`, `mastracode`, `muse`, `omp`, `opencode`, `pi`, `qodercli`, `qwen`.

## Practical notes by harness

| # | Harness (`--kind`) | Strength in a team | Watch-outs and operator tips |
|---|---|---|---|
| 1 | Claude Code (`claude`) | Strong operator, architecture review, nuanced copy/design, diff review | New folders prompt "Is this a project you created or one you trust?"; start while user is present. Session logs live in `~/.claude/projects/<encoded-cwd>/<id>.jsonl`. |
| 2 | Codex CLI (`codex`) | Heavy implementation, test suites, refactors, audits | Check `agent read` after startup for hooks/trust prompts even when Herdr reports `idle`. In `workspace-write`, Codex has no network and cannot commit; tell it upfront and instruct it to write `OPERATOR READ NEEDED: <cmd>` instead of triggering an approval prompt. Session logs live in `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`. |
| 3 | Antigravity (`agy`) | Cross-workspace orchestration, research, complex multi-file workflows | Can settle to `idle` while background tasks or subagents continue running; classify as `WAITING_BG` before nudging. |
| 4 | Gemini CLI (`gemini`) | Large-context analysis, docs generation, repo-wide audits | Reads `GEMINI.md` in the profile directory automatically when started as operator. |
| 5 | Grok CLI (`grok`) | Fast second opinions, codebase summaries, bulk transforms | May settle to `idle` while background tasks run (`WAITING_BG`). Keep privacy/ZDR policy clear in `decisions.md` before passing sensitive data. |
| 6 | OpenCode / `pi` / `omp` / Cursor (`opencode`, `pi`, `omp`, `cursor`) | Flexible provider routing and editor-integrated coding | Reads `AGENTS.md` in the profile directory. Verify interactive readiness with `agent read` before first prompt. |
| 7 | Hermes (`hermes`) | Profile-scoped specialist workflows (`-- -p <profile>`) | Included in `require_approval_kinds` by default because profiles may use varied model providers. Never restart an active gateway; launch a dedicated terminal with `-p <profile>` after user approval. |

## Installing the skill for your harness

```bash
# Auto-detect all installed harness config folders:
./install.sh --skill operator-herdr

# Or target a specific harness:
./install.sh --skill operator-herdr --harness claude
./install.sh --skill operator-herdr --harness codex
./install.sh --skill operator-herdr --harness gemini
./install.sh --skill operator-herdr --harness agents
```

## Choosing an operator vs builder split

Keep model and quota choices in `decisions.md`, never hardcoded inside `SKILL.md`:

1. Assign one harness as the **Operator** (owns planning, bounded briefs, diff review, git pushes, and user communication).
2. Assign specialists by area and strength (for example `backend` on Codex in a Git worktree, `web` on Claude Code, `docs` on Gemini CLI).
3. Update `decisions.md` whenever model slugs or subscription quotas shift.
