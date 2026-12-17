<!-- spec-hash:5c185a3ecac0 -->
# AGENTS.md — agentic-harness

Repository-level instructions for maintaining `ulises-jeremias/agentic-harness`, the minimal per-repository `.veasel/` starter template.

**Language**: Match the user's language for conversation; write commits, PRs, and documentation in English.

---

## Scope & Ownership

- **This repository owns** the minimal per-repo starter template under `templates/veasel-repo/` (`AGENTS.md`, `.veasel/project.json`, `.veasel/memory.md`) and its JSON Schema (`schemas/veasel-project.schema.json`).
- **Interactive runtime, worktrees, presets, automations, and SQLite state** belong to [`veasel-labs/veasel`](https://github.com/veasel-labs/veasel).
- **Portable skills and multi-tool CLI installers** belong to [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit).
- **Curated plugin & preset distribution** belongs to [`veasel-labs/agent-toolkit`](https://github.com/veasel-labs/agent-toolkit).

Do not re-introduce global workspace monolith files (`packs/`, `profiles/`, `people/`, `templates/jobs/`, `schemas/people-contracts.lock.json`, or `bin/workspace-context`).

---

## Verification

Run these checks before opening or updating a pull request:

```bash
bash scripts/stamp-agents.sh --check
bash scripts/validate-context.sh
pytest tests/ -v
```

If you edit `AGENTS.md`, re-stamp it with:

```bash
bash scripts/stamp-agents.sh
```
