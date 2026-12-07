# `/security-audit`: Source-First Defensive Security Audit Skill

A cross-harness, evidence-first security review and vulnerability auditing framework for codebases, APIs, services, CLI tools, libraries, and daemons.

## What makes it different

1. **Two operating modes**: defaults to **Guidance Mode** (zero file creation, targeted advice) and enters **Full 6-Phase Audit Mode** only on explicit audit/pen-test requests.
2. **Real trust boundaries required**: checklist deviations, guessed deployment behavior, and self-impact are never elevated into confirmed findings.
3. **Strict write isolation and sandbox rules**: hunters and verifiers write only inside per-agent `scratch/`; only trusted parent-side descriptor checks promote non-secret artifacts.
4. **Deterministic coverage ledger + strict validators**: includes `report-schema.json`, `validate-findings.cjs`, `validate-coverage-ledger.cjs`, and 65 automated Node.js tests.
5. **10 domain companion guides**: covers Web/Auth, Client-Side, Desktop/Mobile/Local IPC, Protocols/RPC, Cloud/Deployment, Data Isolation, Memory Safety/Binary, Resource Exhaustion, Supply Chain/Release, and AI/LLM security.

## Run built-in validator tests

Requires Node.js 20+:

```bash
node --test validate-findings.test.cjs validate-coverage-ledger.test.cjs
```

Validate audit outputs from a full audit run:

```bash
node validate-findings.cjs /path/to/findings.json
node validate-coverage-ledger.cjs /path/to/coverage-ledger.json
```
