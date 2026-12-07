# `/audit-before-run`: Source-First Audit, Patch, Build, and Verified Local Install

**Part of [`Mr-Godot/agent-skills`](../../README.md).** Security-review, patch, build, and locally install untrusted third-party desktop apps and CLI tools from source without ever launching the GUI or executing unreviewed build scripts.

Rust-first (`Cargo.lock`, `build.rs`, proc-macros, `cargo-audit`, `cargo-deny`, Clippy) with clean guidance for Go, Node, Python, Swift, and C/C++ builds.

## Why audit-before-run?

Downloading a prebuilt release binary or running `cargo build` blindly trusts both the release pipeline and compile-time hooks (`build.rs`, proc-macros, `postinstall`). This skill enforces a disciplined sequence:

1. **Keep the GUI closed** during review.
2. **Audit build-time code first** (`build.rs`, `.cargo/config.toml`, `Makefile`, `package.json` hooks).
3. **Audit lockfiles** (`cargo-audit --json`, `cargo-deny`), separating CVEs from unmaintained/yanked advisories.
4. **Gate unauthenticated localhost control endpoints** behind explicit opt-in feature flags.
5. **Back up before replacing** and verify SHA-256 hashes plus local signing vs notarization boundaries (`scripts/verify-install.sh`).
6. **Never overstate assurance**: always report untested surfaces (GUI, fuzzing, formal review).

## Quickstart

```bash
# Install the skill from repo root
./install.sh --skill audit-before-run

# Hash a built binary or .app bundle
bash skills/audit-before-run/scripts/verify-install.sh hash /path/to/MyApp.app

# Back up an existing installation with SHA-256 verification
bash skills/audit-before-run/scripts/verify-install.sh backup /Applications/MyApp.app ~/backups/MyApp-2026-12-07.app

# Verify build vs installed hashes (plus macOS codesign metadata)
bash skills/audit-before-run/scripts/verify-install.sh compare target/release/myapp /usr/local/bin/myapp
```

## Tests

```bash
python3 -m unittest discover -s skills/audit-before-run/tests -v
```
