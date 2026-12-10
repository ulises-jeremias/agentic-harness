# Security Model — agentic-harness

> How the harness handles credentials, Goal v2 effect ownership, persona guardrails, and loop safety gates.

---

## Credential Storage

### Environment variables

API keys and tokens live outside the git repository in per-engagement env files (for example `~/.config/agent-toolkit/env.d/<client>.env`) and are sourced into the shell environment. These files are:

- **Outside the harness repository**: never git-tracked
- **Sourced per session**: loaded into the shell environment only
- **Per-client**: isolated per engagement to prevent cross-contamination

Example env file (`~/.config/agent-toolkit/env.d/acme.env`):

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
export JIRA_API_TOKEN="..."
export JIRA_EMAIL="dev@acme.com"
export JIRA_URL="https://acme.atlassian.net"
```

In **Veasel Code**, provider keys are stored in the OS keychain (Linux Secret Service, macOS Keychain, Windows Credential Manager) or via explicit headless opt-in (`VEASEL_SECRET_STORE=file`); never commit keys into workspace files.

### `.gitignore` protections

The harness `.gitignore` blocks accidental credential commits:

| Pattern | Protects |
|---------|----------|
| `.env` / `.env.*` | Local environment files |
| `env.d/` | Local environment credential directory |
| `*.log` / `*.tmp` | Temporary logs and session output |
| `repos/` / `projects/` | Cloned repositories |
| `*.key` / `*.pem` / `*.p12` | Private keys and certificates |
| `credentials*` | Credential files |

### Credential boundaries

Never store literal credentials in `knowledge/`, `packs/*.yaml`, `personas/*.md`, `people/*.json`, `goals/*.yaml`, or `devcompanion` job descriptions. Reference environment variable names (such as `$JIRA_API_TOKEN`) instead.

---

## Knowledge Hygiene

| Safe to store | Avoid storing |
|---------------|---------------|
| Code patterns and conventions | API keys and tokens |
| Process workflows | Password hashes or secrets |
| Bug workarounds and gotchas | Personal identifiable information (PII) |
| Tool configuration preferences | Proprietary client business logic |
| Project naming rules | URLs with embedded credentials |

---

## Goal v2 Effect-Ownership Governance

Goal v2 manifests (`schemas/goal-v2.schema.json` in `agent-toolkit`) separate **intent declaration** from **runtime authorization**:

- Each task declares `requested_effects` and the Goal declares a top-level `policy_ceiling` over 17 closed portable effects:
  `repository.read`, `repository.write`, `process.execute`, `network.access`, `git.commit`, `git.push`, `github.read`, `github.issue.create`, `github.issue.update`, `github.pr.create`, `github.pr.update`, `github.comment.create`, `github.label.set`, `github.assign`, `github.close`, `github.merge`, `release.publish`.
- Every task must include `repository.read`, and every requested effect must be in `policy_ceiling`.
- **Declarations do not grant permissions.** A runtime must intersect the task request with `policy_ceiling` and its own enforced policy, and may deny any effect.
- `process.execute` is never permission for arbitrary shell execution. The runtime (such as Veasel's fail-closed Bubblewrap, Seatbelt, or AppContainer shell sandboxing and per-call approval) enforces separate command policy, isolation, and resource limits.
- Verification receipts (`goal-evidence-v1`) bind to a specific `candidate_sha` and declare `evidence_mode` (`fixture`, `hermetic`, or `real`). `fixture` evidence never counts as proof of a real or hermetic run.

---

## Persona Guardrails

Personas constrain what an agent session does through `allow`, `deny`, `output_format`, and `handoffs` in `personas/*.md`:

| Persona | Write files | Run commands | Commit / PR | Purpose |
|---------|-------------|--------------|-------------|---------|
| `researcher` | No | No | No | Read and summarize |
| `reviewer` | No | No | No | Analyze and report findings |
| `debugger` | No | Yes (diagnostic) | No | Reproduce and trace failures |
| `architect` | No (design docs) | No | No | System design and ADRs |
| `tester` | Yes | Yes | No | Author and run tests |
| `implementer` | Yes | Yes | Yes | Write code and open PRs |

---

## LLM Isolation

Packs can declare per-client LLM policies so background jobs fail closed instead of falling back to an unapproved provider:

```yaml
devcompanion:
  llm:
    mode: client-restricted
    allowlist: ["anthropic"]
    denylist: ["opencode", "ollama"]
    strict: true
```

Verify active policy with `dots-devcompanion llm-status` or `agent-toolkit devcompanion llm-status` before queuing client jobs.

---

## Veasel Local Runtime Boundary

When running interactive sessions in **Veasel Code** (`veasel-labs/veasel`):

- Veasel binds to loopback only with bearer token auth (`$VEASEL_DATA_DIR/api-token`) and rejects non-loopback `Host` and browser `Origin` headers.
- File edits, shell commands, and MCP calls require explicit review before execution (chat text such as "yes" never approves a shell command).
- MCP trust is per-session and capped at eight servers; stdio MCP servers default to fail-closed sandboxing.

---

## Loop Safety

### Autonomy tiers

| Tier | Autonomy | Mutations | Risk |
|------|----------|-----------|------|
| L1 | Report-only | None (`allowlist: []`) | Reads and `report.md` only |
| L2 | Assisted | Controlled allowlisted actions | Guarded, no merge/close |
| L3 | Unattended on allowlist | Allowlisted only; `deny` list is absolute | Hard gate + verifier receipts |

### Hard gate (`agent-toolkit loop`)

During `agent-toolkit loop run`, Toolkit installs a PATH-first `gh` shim that intercepts mutating GitHub CLI calls:

1. Action must fit the loop tier (`L1` blocks all mutations; `L2` blocks merge/close).
2. Action must appear on `allowlist` and not on `deny`.
3. `merge` and `close` require a fresh verifier receipt JSON under `runs/<id>/verifier-receipts/`.
4. Denied calls exit with code `78` and append to `gate-denials.jsonl`.

### Loop credential isolation

Scheduled loops inherit their execution environment from the service definition:

```ini
[Service]
EnvironmentFile=%h/.config/agent-toolkit/env.d/acme.env
ExecStart=/usr/local/bin/agent-toolkit loop run daily-triage
```

---

## Threat Model

| Access / Vector | Risk | Mitigation |
|-----------------|------|------------|
| `knowledge/` or `packs/` commits | Secrets or PII committed to git | Keep secrets in `env.d/` or keychain; review before commit |
| `agent-toolkit loop` | Unintended GitHub mutations | Tier limits, allowlist/deny, PATH-first `gh` hard gate |
| `agent-toolkit devcompanion` | Cross-client LLM leakage | Strict per-client LLM allowlist and `llm-status` check |
| People mirrors (`people/` + `schemas/`) | Tampered schema or symlink traversal | `scripts/validate-people.py` checks SHA-256 lock and rejects symlinks |

The harness does not protect against a compromised host shell, malicious IDE extensions, or pasting secrets directly into prompts.

---

## Responsible Disclosure

If you discover a security vulnerability in `agentic-harness`:

1. Do not open a public issue.
2. Report via [GitHub private vulnerability reporting](https://github.com/ulises-jeremias/agentic-harness/security/advisories/new).
3. Include the affected component, reproduction steps, and impact assessment.
