# Context Schemas

> JSON Schemas for workspace surfaces in `agentic-harness`, plus Goal and evidence schemas owned by `agent-toolkit`.

---

## Validate locally

```bash
# Validate all workspace context surfaces (packs, jobs, personas, knowledge, loops, people)
bash scripts/validate-context.sh

# Validate one surface
bash scripts/validate-context.sh --surface packs
bash scripts/validate-context.sh --surface jobs
bash scripts/validate-context.sh --surface personas
bash scripts/validate-context.sh --surface people

# Or via agent-toolkit CLI
agent-toolkit workspace validate
```

---

## Workspace schemas (in `schemas/`)

| Schema | Validates | Notes |
|--------|-----------|-------|
| `schemas/pack.schema.json` | `packs/*.yaml` | Required: `name`, `description` |
| `schemas/job.schema.json` | `templates/jobs/*.yaml` | Required: `name`, `description`, `request` |
| `schemas/loop.schema.json` | `templates/loops/*.yaml` | Required: `name`, `tier`, `cadence`, `goal`, `exit_conditions`, `budget` |
| `schemas/persona-frontmatter.schema.json` | `personas/*.md` YAML frontmatter | Required: `name` |
| `schemas/profile.schema.json` | `profiles/*.yaml` | Required: `name` |
| `schemas/knowledge.schema.json` | `knowledge/**/*.md` YAML frontmatter | Required: `type`, `updated` |
| `schemas/person.schema.json` | `people/*.json` and `templates/people/*.json` | Mirrored from `agent-toolkit` (`agent-toolkit/person@1`, includes `notes`) |
| `schemas/people-bindings.schema.json` | `people/bindings.yaml` | Mirrored from `agent-toolkit` (`agent-toolkit/people-bindings@1`) |
| `schemas/people-contracts.lock.json` | SHA-256 mirror lock | Verified before parsing People schemas by `scripts/validate-people.py` |

---

## Toolkit Goal and Evidence Schemas (`agent-toolkit v1.51.1+`)

Portable Goal and blinded-evaluation schemas live in [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit/tree/main/schemas) and are validated offline by `agent-toolkit goal`:

| Schema | Purpose | Validator |
|--------|---------|-----------|
| `goal-v1.schema.json` | Offline Goal v1 manifest (repositories, acceptance criteria, deadline, budget, tasks) | `agent-toolkit goal validate <goal.yaml>` |
| `goal-v2.schema.json` | Goal v2 manifest adding per-task requested effects and Goal-wide `policy_ceiling` | `agent-toolkit goal validate <goal.yaml>` |
| `goal-evidence-v1.schema.json` | Candidate-SHA-bound verification receipt (`fixture`, `hermetic`, `real`) | `scripts/run-blinded-eval.py verify-receipt` |

Never downgrade a Goal v2 manifest silently or drop its permission fields.

---

## Pack schema example

**File**: `schemas/pack.schema.json` (`packs/*.yaml`)

```yaml
name: my-project
description: Context for the Acme API project

repos:
  - name: acme-api
    path: projects/acme-api
    stack: Python / FastAPI
    role: backend

process_docs:
  - knowledge/processes/general.md

ids:
  jira_project: "ACME"
  slack_channel: "#acme-dev"

conventions:
  branch_pattern: "feat/<ticket>-<description>"
  commit_format: conventional
  pr_target: main

ai:
  delivery_skill: workflow-generic-project
  discovery_skill: assistant
  language: english
```

---

## Job template schema example

**File**: `schemas/job.schema.json` (`templates/jobs/*.yaml`)

```yaml
name: my-task
description: "One-line summary"
request: |
  Detailed task prompt for the runner.

inputs:
  - name: ANTHROPIC_API_KEY
    type: env
    required: true

outputs:
  - name: plan.md
    type: file
    required: true

exit_criteria: [goal_met, budget_exhausted]
max_cost:
  tokens: 50000
```

---

## Persona frontmatter schema example

**File**: `schemas/persona-frontmatter.schema.json` (`personas/*.md`)

```markdown
---
name: implementer
allow: [read, write, commit, run_commands, create_pr]
deny: [design]
output_format: code
handoffs:
  - when: "task requires architectural decisions"
    to: architect
---
```

Allowed action types: `read`, `write`, `commit`, `run_commands`, `create_pr`, `design`, `document`, `review`, `deploy`.
Output formats: `code`, `review`, `design`, `prose`, `mixed`.

---

## Adding new schemas

1. Write the schema in `schemas/<name>.schema.json`.
2. Add a `run_<surface>` function in `scripts/validate-context.sh`.
3. Call it in the `all` dispatch case.
4. Update this document.
