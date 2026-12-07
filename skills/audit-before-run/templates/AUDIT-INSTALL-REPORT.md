# Audit-Before-Run Report: <APP_NAME>

- **Date**: YYYY-MM-DD
- **Repository**: `<url or local path>`
- **Reviewed commit**: `<full-sha>` (worktree clean / dirty)
- **GUI launched during review**: No (source-first) / Yes (explicitly authorized)
- **Target platform(s)**: macOS / Linux / Windows

## 1. Build-time supply-chain review

- `build.rs` / proc-macros / build hooks inspected: `<list files>`
- Findings: `<none or exact details>`

## 2. Dependency audit (`Cargo.lock` / lockfile)

| # | Tool | Command | Advisories | Residual warnings (unmaintained/yanked) |
|---|---|---|---|---|
| 1 | `cargo-audit` | `cargo-audit audit --file Cargo.lock --json` | `0` | `<list>` |

## 3. Source boundaries and patches applied

| # | Area | Finding / Risk | Patch / Feature Gate | Regression Test |
|---|---|---|---|---|
| 1 | `<e.g. localhost IPC>` | `<summary>` | `<gated behind local-control>` | `<test name>` |

## 4. Build, install, and rollback verification

| # | Item | Value |
|---|---|---|
| 1 | Release build SHA-256 | `<hash>` |
| 2 | Installed path | `<path>` |
| 3 | Installed SHA-256 | `<hash (matches build)>` |
| 4 | Rollback backup path + SHA-256 | `<path> (<hash>)` |
| 5 | Signing / notarization status | `<ad-hoc local sign only; NOT notarized>` |
| 6 | Attribution / licence payload | `<verified against ATTRIBUTION.toml>` |

## 5. Untested surfaces and assurance limits

- `<e.g. GUI interactions, live auto-updater, fuzzing, formal verification not executed>`
- This report documents source-first local build checks; it is not a security certification.
