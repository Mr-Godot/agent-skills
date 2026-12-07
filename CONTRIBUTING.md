# Contributing to herdr-operator

Pull requests, bug reports, and new field lessons from real Herdr multi-agent sessions are welcome.

## Guidelines

1. **Keep `bin/herdr-operator` zero-dependency** (Python 3.9+ standard library only).
2. **Keep `SKILL.md` harness-agnostic**: avoid tying core workflows to one vendor's tool names or decaying model slugs.
3. **Follow the lesson format in `LESSONS.md`**: every new entry states **Title**, **Problem**, **Signal**, and **Fix** from an observed failure mode.
4. **Never strip safety invariants**: Rule 0a (single-session isolation), zero auto-approval of security/trust dialogs, and approval-gated harness refusals must remain strict.
5. **Run tests before opening a PR**:
   ```bash
   python3 -m unittest discover -s tests -v
   bash -n install.sh
   ```

## Commit style

Use short prefixes: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`. One logical change per commit.
