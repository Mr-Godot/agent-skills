# Contributing to Mr-Godot/agent-skills

Pull requests for new cross-harness skills, improvements to existing skills, and field lessons from real agent sessions are welcome.

## Adding a skill

Create a self-contained directory at `skills/<skill-name>/`:

```text
skills/<skill-name>/
├── README.md        # Overview, quickstart, and docs links
├── SKILL.md         # YAML frontmatter (name, description) + harness-agnostic instructions
├── LESSONS.md       # Optional field manual (Problem / Signal / Fix)
├── bin/             # Optional zero-dependency companion CLIs
├── docs/            # Optional deep reference docs
├── templates/       # Optional starter templates
├── examples/        # Optional runnable synthetic examples
└── tests/           # Unit tests (unittest discover)
```

## Guidelines

1. **Keep companion CLIs zero-dependency** (Python 3.9+ standard library or POSIX bash).
2. **Keep `SKILL.md` harness-agnostic**: avoid tying core workflows to one vendor's tool names or decaying model slugs.
3. **Never strip safety invariants**: single-session isolation, zero auto-approval of security/trust dialogs, and approval-gated harness refusals must remain strict.
4. **Update the root catalog**: add your skill to the table in `README.md`.
5. **Verify everything before opening a PR**:
   ```bash
   ./scripts/check.sh
   ```

## Commit style

Use short prefixes: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`. One logical change per commit.
