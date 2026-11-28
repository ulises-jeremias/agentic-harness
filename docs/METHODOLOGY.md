# Methodology — From Prompting to Loops

> How this workspace is structured and operated.
> The harness is the **L3 Workspace Layer**. **agent-toolkit** (`v1.51.1+`) owns the **L1.5 Capability Layer and CLI**, and **Veasel Code** owns the local V runtime for TUI and Desktop sessions.

---

## Discipline Stages vs Ecosystem Layers vs Loop Tiers

Keep these three axes separate:

| Axis | Values | What it describes |
|------|--------|-------------------|
| **Ecosystem Layers** | `L1` Workstation · `L1.5` Toolkit · `L3` Workspace (+ Veasel runtime) | Repository and runtime ownership boundaries |
| **Discipline Stages** | Stage 0 (Ralph Loop) · Stage 1 (Context) · Stage 2 (Harness) · Stage 3 (Loops) | Engineering maturity of your workspace setup |
| **Loop Tiers** | Tier L1 (report-only) · Tier L2 (assisted mutations) · Tier L3 (unattended allowlist) | Autonomy and mutation safety of a recurring loop |

---

## Stage 0 — The Ralph Loop Foundation

> *Named after Geoffrey Huntley's "RALPH" model — [ghuntley.com/loop](https://ghuntley.com/loop/)*

Four-phase feedback cycle:

```text
┌─────────────────────────────────────────────────────────┐
│                      Ralph Loop                          │
│                                                          │
│  Backing Specs  ->  Context Engineering                  │
│       ^                    v                             │
│  Fix the Loop   <-  Persistent Memory                    │
└─────────────────────────────────────────────────────────┘
```

1. **Backing Specs** (`AGENTS.md`): invariant instructions shared across sessions
2. **Context Engineering**: inject project rules, packs, and goals at session start
3. **Persistent Memory** (`knowledge/`): retain patterns, processes, and todos across sessions
4. **Fix the Loop**: update specs and knowledge whenever an agent repeats a mistake

---

## Stage 1 — Context Engineering

> *What does the agent know before it acts?*

Context engineering gives the agent bounded, accurate state so it can work without guessing.

### Surfaces

| Surface | What it provides | Where |
|---------|-----------------|-------|
| `AGENTS.md` | Orchestration rules, routing table, skill list | Repo root |
| `packs/*.yaml` | Workspace context bundles: repos, IDs, conventions, LLM policy | `packs/` |
| `personas/*.md` | Behavioral constraints: allow, deny, handoffs | `personas/` |
| `profiles/*.yaml` | Composable sessions: pack + persona + skills | `profiles/` |
| `knowledge/` | Persistent cross-session memory | `knowledge/` |
| `goals/*.yaml` | Offline Goal v1/v2 manifests with `policy_ceiling` and tasks | `goals/` |

> Workspace packs and persona bindings hold *workspace state*. Reusable capability definitions and marketplace plugins live in `agent-toolkit` (`ulises-jeremias/agent-toolkit`) and the curated catalog (`veasel-labs/agent-toolkit`). See [docs/PACKS.md](PACKS.md) and [docs/PERSONAS.md](PERSONAS.md).

### Rules for context engineering

1. **Validate every surface**: run `bash scripts/validate-context.sh` and `agent-toolkit workspace validate` before committing changes
2. **Tag knowledge entries**: use `tags`, `project`, `created`, and `stale_after` for targeted retrieval
3. **Keep personas narrow**: a `reviewer` persona with write or commit permissions breaks its safety guarantee
4. **Load before you work**: run `agent-toolkit workspace load --profile <name>` or `agent-toolkit workspace load packs/<name>.yaml` at session start

---

## Stage 2 — Harness Engineering

> *What scaffolds, bounds, and verifies the agent during the run?*

The harness wraps agent execution with routing, Goal v2 effect ceilings, candidate-bound verification, and schema checks.

### Components

| Component | Role |
|-----------|------|
| `core/work` + `AGENTS.md` routing | Select one engineering playbook from repo signals, packs, and Goal v2 `policy_ceiling` |
| `agent-toolkit workspace context` | Record the `AGENTS.md` spec hash, active pack, and persona constraints |
| `agent-toolkit goal` | Validate, export, and plan Goal v1/v2 manifests offline |
| `run-blinded-eval.py` + `quality/arena` | Run cross-vendor comparisons and emit candidate-SHA-bound `goal-evidence-v1` receipts |
| `forge/pr-ship` | Land pull requests conflict-first with skeptical comment verification and dual CI checks |
| Job templates (`templates/jobs/`) + `devcompanion` | Background job contracts and artifact queue |
| Schema validation CI | Catch malformed context or drifted People mirrors before merge |

### Goal v1/v2 and effect-ownership governance

Goal v1 (`schemas/goal-v1.schema.json`) defines authorized repositories, acceptance criteria, deadline, budgets, delivery mode, and a task dependency graph with pinned base SHAs.

Goal v2 (`schemas/goal-v2.schema.json`) adds explicit requested effects per task and a Goal-wide `policy_ceiling` drawn from 17 closed portable effects (`repository.read`, `repository.write`, `process.execute`, `network.access`, `git.commit`, `git.push`, `github.read`, `github.issue.create`, `github.issue.update`, `github.pr.create`, `github.pr.update`, `github.comment.create`, `github.label.set`, `github.assign`, `github.close`, `github.merge`, `release.publish`).

Every task must request `repository.read`, and every requested effect must sit inside `policy_ceiling`. Declarations describe intent and ceiling only. The runtime intersects requests with the ceiling and its own enforced policy, sandboxing, and credentials before any effect runs.

When verifying candidate changes, keep evidence modes strict:

- `fixture`: synthetic dry-run payloads, never accepted as real execution proof
- `hermetic`: isolated local worktree build or test runs
- `real`: live execution against target repositories or providers

Set `AGENT_TOOLKIT_WORKSPACE` (or `HARNESS_DIR`) when validating goals or running loops from a harness checkout:

```bash
export AGENT_TOOLKIT_WORKSPACE="${PWD}"
agent-toolkit goal validate "$AGENT_TOOLKIT_WORKSPACE/goals/my-goal.yaml"
agent-toolkit goal plan "$AGENT_TOOLKIT_WORKSPACE/goals/my-goal.yaml"
```

### The AGENTS.md spec hash

Every `AGENTS.md` edit updates the top stamp via `bash scripts/stamp-agents.sh`. `agent-toolkit workspace context` records the active spec hash (`AGENTS.md@<hash>`) so stale sessions stand out immediately.

---

## Stage 3 — Loop Engineering

> *How does work repeat autonomously?*
> "You shouldn't be prompting coding agents anymore. You should be designing loops that prompt your agents." — Peter Steinberger

A **loop** defines a recurring objective in `loops/<name>/loop.yaml` and runs under `agent-toolkit loop` with worktree isolation, budgets, exit conditions, and a PATH-first `gh` hard gate.

### Rollout tiers

Start at L1. Graduate to L3 only after reviewing L1 and L2 runs:

| Tier | Autonomy | When |
|------|----------|------|
| **L1** | Report-only | Exploring a new loop pattern |
| **L2** | Assisted (allowlisted mutations) | Actions verified; humans still own merge |
| **L3** | Unattended on allowlist | Narrow scope, verifier receipt required for merge/close |

### Quick start

```bash
agent-toolkit loop init daily-triage
agent-toolkit loop run daily-triage --no-llm
cat loops/daily-triage/runs/*/report.md
agent-toolkit loop audit daily-triage
```

See [docs/LOOPS.md](LOOPS.md) for the full loop reference.

---

## Workflow Lifecycle

```text
Session Start
    |
    v
1. Client reads AGENTS.md (spec hash recorded)
    |
    v
2. Load pack, profile, and Goal manifest (if active)
   agent-toolkit workspace load --profile oss-contrib
   agent-toolkit goal validate goals/<name>.yaml
    |
    v
3. Prime context
   agent-toolkit workspace context
   agent-toolkit memory inject
   agent-toolkit memory todo
    |
    v
4. Work via core/work (discover -> implement -> verify -> review -> forge/pr-ship)
    |
    v
5. Save
   agent-toolkit memory add --type learning "..."
```

---

## Key Commands

```bash
# Context
agent-toolkit workspace validate
agent-toolkit workspace load --profile oss-contrib
agent-toolkit memory search "deploy"
agent-toolkit memory review

# Goals
agent-toolkit goal validate goals/my-goal.yaml
agent-toolkit goal export goals/my-goal.yaml > goal.json
agent-toolkit goal plan goals/my-goal.yaml
agent-toolkit goal recipes

# Loops
agent-toolkit loop init daily-triage
agent-toolkit loop run daily-triage --no-llm
agent-toolkit loop status
agent-toolkit loop audit
agent-toolkit loop cost daily-triage

# Background work
agent-toolkit devcompanion queue my-project --template code-review
agent-toolkit devcompanion run-once
```
