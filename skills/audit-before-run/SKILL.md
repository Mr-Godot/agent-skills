---
name: audit-before-run
description: Source-first security audit, supply-chain review, minimal patching, reproducible build, and verified local installation for untrusted third-party desktop apps and CLI tools (Rust-first with Cargo.lock/build.rs checks, plus general compiled apps) without ever launching the GUI during review. Use when asked to "audit before run", "review and build this third-party app", "safely install from source", or "audit this Rust app".
---

# Audit Before Run (`audit-before-run`)

Source-first security review, minimal remediation, clean build, and integrity-verified local installation for third-party apps (formerly `third-party-rust-app-audit-install`). Never launch the app GUI or run untrusted build scripts before reading them.

## When to use

Use when reviewing, patching, building, packaging, or locally installing a third-party desktop app or CLI tool from source so it stays closed until every boundary is checked. Do not use it to certify an app as secure, notarize for public distribution, or publish builds externally.

## 1. Inputs and initial inventory

1. Resolve the target repository path and record: exact Git commit SHA, dirty state, lockfile (`Cargo.lock`, `go.sum`, `package-lock.json`, etc.), package/binary name, supported feature flags, and any existing installed bundle or binary.
2. Confirm scope with the user:
   - Source and dependency review only vs permission to run tests or launch the GUI.
   - Target host(s) (macOS, Linux, Windows) and desired display name.
   - Whether replacing an existing installed artifact is explicitly authorized.
3. Inspect supported build, test, and lint commands before executing anything. Never print or retain credentials or tokens in reports.

## 2. Source-first security and supply-chain audit

1. **Keep the GUI closed** unless the user explicitly authorizes launching it.
2. **Inspect build-time execution BEFORE running `cargo build` or tests**:
   - Rust: read every `build.rs`, proc-macro crate, `.cargo/config.toml`, `Makefile`, `justfile`, and GitHub release/packaging script for unexpected network calls, shell commands, or writes outside `OUT_DIR`.
   - Other ecosystems: read `Makefile`, `CMakeLists.txt`, `package.json` `preinstall`/`postinstall` scripts, `setup.py`, or `pyproject.toml` hooks before running any build tool.
3. **Review runtime trust boundaries**:
   - Network listeners, unauthenticated localhost HTTP/IPC control ports, auto-updaters, telemetry endpoints, file/archive parsers, downloaders, shell-outs, and privilege elevation.
   - For unauthenticated localhost controls, ensure default/production builds disable them behind an explicit opt-in feature flag (such as `local-control`).
4. **Audit dependencies from the lockfile** (never infer dependencies from a compiled binary):
   - Rust: run `cargo-audit audit --file <repo>/Cargo.lock --json` (and `cargo deny check advisories bans sources` if `cargo-deny` is available).
   - Separate actionable CVEs/advisories from unmaintained, yanked, and untested-surface warnings.

## 3. Minimal remediation and build verification

1. Apply the **smallest** dependency bump or source patch that resolves an actionable advisory, lint, or parser defect.
2. For overflow-sensitive or untrusted input parsing, use checked arithmetic, write a regression test that fails before the fix and passes after, and record before/after evidence.
3. Re-run the affected audit command, targeted tests, formatter, linter (`cargo clippy` for Rust), and release build.
4. Stop before installation if audit remediation, build, or verification is incomplete; report the blocker rather than guessing.

## 4. Verified backup and local installation

1. **Backup first**: before replacing any existing app bundle or binary, copy it to a dated backup path and verify its SHA-256 hash (`scripts/verify-install.sh backup ...`).
2. **Complete licence and attribution payloads**: derive notices from the repository's attribution manifest (`ATTRIBUTION.toml`, `THIRD_PARTY_NOTICES`, bundled font/icon licences, and dependency metadata) rather than copying only a top-level `LICENSE` file.
3. **Install and hash-verify**:
   - macOS: distinguish ad-hoc/local signing (`codesign -dvv`) from Apple Developer notarization (`spctl --assess`). Never misrepresent ad-hoc signing as notarized.
   - Windows: distinguish unsigned local executables from Authenticode trust. When overwriting a cloud-synced file on Windows, stage locally, copy with native `Copy-Item`, and compare SHA-256 hashes without resetting sync.
   - Verify installed binary/bundle SHA-256 and shortcut/metadata targets match the built artifact (`scripts/verify-install.sh verify ...`).
4. **Synthetic end-to-end check (document/file tools)**: run a synthetic fixture through save, reopen, structural listing, and an independent parser or renderer.

## 5. Report contract

Write a report (using `templates/AUDIT-INSTALL-REPORT.md`) containing:
- Exact repo, commit SHA, dirty state, and GUI-execution boundary.
- Exact commands run and their results (`cargo-audit`, `build.rs` check, tests, lint, release build).
- Residual warnings (unmaintained/yanked crates) and explicit untested surfaces (GUI, hardware, fuzzing, formal review).
- Installed path, SHA-256 hashes (build vs installed), signing/notarization status, and verified rollback backup path.

## Pitfalls and fixes

| # | Pitfall | Fix |
|---|---|---|
| 1 | Treating "0 vulnerabilities" as "secure" | Retain unmaintained/yanked warnings and explicitly list untested surfaces (GUI, fuzzing, runtime parsers). |
| 2 | Running `cargo build` before auditing `build.rs` or proc-macros | Read all `build.rs`, `.cargo/config.toml`, and build scripts first; they execute arbitrary code at compile time. |
| 3 | Replacing an existing app without a verified backup | Create a dated backup and verify its SHA-256 before copying the new build. |
| 4 | Incomplete attribution bundle | Pull bundled fonts, icons, and dependency licences from `ATTRIBUTION.toml` or lockfile sources, not just root `LICENSE`. |
| 5 | Portability-only Clippy failure | Make the smallest semantic-equivalent fix, then rerun the affected lint/test/build chain. |

## Verification checklist

- [ ] Repo, commit SHA, target display name, and GUI-execution boundary recorded.
- [ ] Build scripts (`build.rs`, `.cargo/config.toml`, hooks) audited before executing any build.
- [ ] Lockfile vulnerability audit re-run after every dependency change; residual warnings listed.
- [ ] Targeted regression tests, formatter, linter, and release build pass.
- [ ] Default build exposes no unauthenticated localhost control endpoints.
- [ ] Existing installed artifact backed up and SHA-256 verified before replacement.
- [ ] Installed binary/bundle hashes, signing status, and licence/attribution payload verified.
- [ ] Report states signing limits and untested surfaces without overstating assurance.
