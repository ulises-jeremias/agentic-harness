# Architecture — agentic-harness

> Visual overview of the agentic-harness component architecture and data flow.
> This repo is the **L3 Workspace Layer** (`agentic-harness` / `my-ai-workspace` pattern), powered by **agent-toolkit** (L1.5) and paired with **Veasel Code** (canonical local V runtime).

![agentic-harness architecture](../static/architecture.svg)

---

## Three-Tier Ecosystem and Runtime Ownership

| Layer / Component | Repository | Role |
|-------------------|------------|------|
| **L1 — Machine** | [`ulises-jeremias/dotfiles`](https://github.com/ulises-jeremias/dotfiles) / [`HorneroOS`](https://github.com/HorneroOS) | Machine provisioning: chezmoi, shell, packages, `dots-ai-toolkits-sync` |
| **L1.5 — Toolkit** | [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit) | Portable skills, agent definitions, MCP templates, packs, loops, Goal v1/v2 schemas, blinded evals, native V CLI (`v1.51.1+`) |
| **Runtime — Veasel** | [`veasel-labs/veasel`](https://github.com/veasel-labs/veasel) | Canonical local V runtime: TUI (SolidJS + OpenTUI) and Desktop (Focus, optional World, Library) |
| **Marketplace** | [`veasel-labs/agent-toolkit`](https://github.com/veasel-labs/agent-toolkit) | Official curated plugin catalog (manifests and provenance only, no separate runtime) |
| **L3 — Workspace** | `ulises-jeremias/agentic-harness` (this repo) | Durable workspace state: `projects/`, `knowledge/`, `personas/`, `packs/`, `people/`, `loops/`, `goals/` |

---

## High-Level Architecture

```mermaid
graph TB
    subgraph "Runtime / AI Client"
        AI[Veasel Code TUI + Desktop / Claude Code / Muse Code / OpenCode / Cursor / Gemini CLI]
    end

    subgraph "Stage 1 — Context"
        AGENTS[AGENTS.md<br/>Routing & Rules]
        PACKS[packs/*.yaml<br/>Workspace Context Bundles]
        PERSONAS[personas/*.md<br/>Workspace Persona Bindings]
        PROFILES[profiles/*.yaml<br/>Session Bundles]
        KNOWLEDGE[knowledge/<br/>Persistent Memory]
        GOALS[goals/*.yaml<br/>Goal v1/v2 & policy_ceiling]
    end

    subgraph "Stage 2 — Harness"
        WCTX[agent-toolkit workspace<br/>Session Snapshot]
        AMEM[agent-toolkit memory<br/>Knowledge CLI]
        GOALCLI[agent-toolkit goal<br/>Validate / Export / Plan]
        DC[agent-toolkit devcompanion<br/>Job Queue]
        PI[agent-toolkit project<br/>Repo Manager]
        SCHEMAS[schemas/<br/>JSON Schema Validation]
    end

    subgraph "Stage 3 — Loops"
        LOOP[agent-toolkit loop<br/>Loop Orchestrator]
        TEMPLATES[templates/loops/<br/>Loop Templates]
        SCHEDULER[Scheduler<br/>systemd / launchd]
    end

    subgraph "Infrastructure"
        REPOS[repos/<br/>Cloned Projects]
        PROJS[projects/<br/>Symlinks]
        JOBS[templates/jobs/<br/>Job Templates]
        PEOPLE[people/<br/>Offline Declarations]
    end

    subgraph "External"
        TK[agent-toolkit L1.5<br/>Capabilities, Evals, Native V CLI]
        GIT[GitHub / GitLab<br/>Repositories]
    end

    AI --> AGENTS
    AGENTS --> WCTX
    WCTX --> PACKS
    WCTX --> PERSONAS
    WCTX --> PROFILES
    WCTX --> KNOWLEDGE
    WCTX --> TK

    AI --> AMEM
    AMEM --> KNOWLEDGE

    AI --> GOALCLI
    GOALCLI --> GOALS
    GOALCLI --> TK

    AI --> DC
    DC --> JOBS
    DC --> TK

    AI --> PI
    PI --> REPOS
    PI --> PROJS
    PI --> GIT

    AI --> LOOP
    LOOP --> TEMPLATES
    LOOP --> SCHEDULER
    LOOP --> WCTX
    LOOP --> AMEM

    SCHEMAS --> PACKS
    SCHEMAS --> PERSONAS
    SCHEMAS --> PROFILES
    SCHEMAS --> KNOWLEDGE
    SCHEMAS --> TEMPLATES
    SCHEMAS --> PEOPLE
```

> **Naming note:** Stages 1-3 are *discipline* stages (Context, Harness, Loop Engineering).
> Loop *tiers* L1/L2/L3 describe loop autonomy (report-only, assisted mutations, unattended on allowlist).
> Ownership *layers* L1/L1.5/L3 describe repository boundaries. See [docs/METHODOLOGY.md](METHODOLOGY.md) and [docs/LOOPS.md](LOOPS.md).

---

## Component Reference

### Stage 1 — Context Engineering

| Component | Location | Purpose |
|-----------|----------|---------|
| **AGENTS.md** | Repo root | Stateless orchestration rules, routing table, skill and goal contracts |
| **Packs** | `packs/*.yaml` | Workspace context bundles: repos, IDs, conventions, LLM policy (distinct from Toolkit solution packs) |
| **Personas** | `personas/*.md` | Workspace persona selections (bindings to Toolkit's generic catalog) |
| **Profiles** | `profiles/*.yaml` | Bundled sessions combining pack, persona, and skills |
| **Knowledge Base** | `knowledge/` | Persistent cross-session memory: learnings, processes, todos |
| **Goals** | `goals/*.yaml` | Optional Goal v1/v2 manifests declaring tasks, repositories, and `policy_ceiling` |

### Stage 2 — Harness Engineering

| Component | Command / Location | Purpose |
|-----------|--------------------|---------|
| **agent-toolkit workspace** | `agent-toolkit workspace context` | Generates session snapshot: packs, personas, skills, knowledge |
| **agent-toolkit memory** | `agent-toolkit memory` | Search, add, inject, and review knowledge entries |
| **agent-toolkit goal** | `agent-toolkit goal validate\|export\|plan\|recipes` | Offline validation and planning for Goal v1/v2 manifests |
| **agent-toolkit devcompanion** | `agent-toolkit devcompanion` | Background job queue: code reviews, PRs, CI fixes, investigations |
| **agent-toolkit project** | `agent-toolkit project` | Clone repos and manage symlinks in `projects/` |
| **Schema Validation** | `schemas/` | JSON Schema validation for workspace surfaces and People mirrors |

> All CLIs in this table come from **agent-toolkit** (`v1.51.1+`). The harness holds the schemas, templates, and durable state. Interactive TUI and Desktop sessions belong to **Veasel Code** (`veasel-labs/veasel`).

### Stage 3 — Loop Engineering

| Component | Command / Location | Purpose |
|-----------|--------------------|---------|
| **loop** | `agent-toolkit loop` | Loop orchestrator: init, run, status, audit, cost estimation |
| **Loop Templates** | `templates/loops/` | Reusable templates: daily-triage, pr-babysitter, ci-sweeper, etc. |
| **Scheduler** | systemd / launchd | OS-level timer integration for recurring execution |

---

## Data Flow

### Session Start

```text
1. Client reads AGENTS.md
   └─ Routing table selects core/work, assistant, or task-specific skills

2. Load pack or profile
   └─ agent-toolkit workspace load packs/<name>.yaml
      └─ snapshot includes: repos, conventions, IDs, LLM policy

3. Prime context and validate active Goal (if any)
   └─ agent-toolkit workspace context
   └─ agent-toolkit memory inject
   └─ agent-toolkit goal validate goals/<name>.yaml
```

### During Work

```text
4. Route and discover work
   └─ core/work inspects repo signals, packs, and Goal v2 policy_ceiling
   └─ assistant inspects README, docs, AGENTS.md, CI, and build files

5. Implement, bake off, and verify
   └─ quality/arena runs cross-vendor worktree bakeoffs when comparing solutions
   └─ deep-review, threat-modeling, or run-blinded-eval.py emits candidate-SHA receipts
   └─ forge/pr-ship lands PRs conflict-first

6. Save learnings
   └─ agent-toolkit memory add --type learning "pattern discovered"
```

### Between Sessions

```text
7. Loops run autonomously (if scheduled)
   └─ agent-toolkit loop run daily-triage
      └─ scans issues -> updates STATE.md -> applies exit conditions

8. Dev companion processes queue
   └─ agent-toolkit devcompanion run-once
      └─ picks up queued jobs -> runs worker -> writes artifacts
```

---

## Discipline Stages

```mermaid
graph LR
    S0[Stage 0<br/>Ralph Loop] --> S1[Stage 1<br/>Context Engineering]
    S1 --> S2[Stage 2<br/>Harness Engineering]
    S2 --> S3[Stage 3<br/>Loop Engineering]

    S0 -.- A1[Backing Specs]
    S0 -.- A2[Context]
    S0 -.- A3[Memory]
    S0 -.- A4[Fix Loop]

    S1 -.- C1[Packs]
    S1 -.- C2[Personas]
    S1 -.- C3[Knowledge]

    S2 -.- H1[CLI Tools]
    S2 -.- H2[Schemas & Goals]
    S2 -.- H3[Queue]

    S3 -.- O1[loop.yaml]
    S3 -.- O2[STATE.md]
    S3 -.- O3[Scheduler]
```

Each stage works independently. You can use context engineering without loops; autonomous loops require all three stages.

---

## External Dependencies

| System | Integration | Where |
|--------|------------|-------|
| **agent-toolkit (L1.5)** | Skills, agents, loop/queue/memory/goal/project CLIs | Native V binary (`agent-toolkit`) |
| **veasel (Runtime)** | TUI (SolidJS + OpenTUI), Desktop (Focus, optional World, Library) | `veasel-labs/veasel` |
| **veasel-labs/agent-toolkit** | Official curated plugin marketplace | Registry manifests + provenance |
| **dotfiles (L1)** | Machine provisioning, chezmoi, packages, `dots-ai-toolkits-sync` | `ulises-jeremias/dotfiles` |
| **GitHub / GitLab** | Repositories, PRs, MRs, issues | Via `gh` / `glab` + `agent-toolkit project` |
| **systemd / launchd** | Loop scheduling | OS-level timer units / plists |
