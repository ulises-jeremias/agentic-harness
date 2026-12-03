<div align="center">

<img alt="agentic-harness" src="static/hero-banner.svg" width="100%">

<br>
<br>

[![Workspace](https://img.shields.io/badge/Workspace-Persistent-06b6d4?style=for-the-badge&labelColor=030712)](#three-tier-ecosystem)
[![Memory](https://img.shields.io/badge/Persistent-Memory-06b6d4?style=for-the-badge&labelColor=030712)](#key-concepts)
[![Loops](https://img.shields.io/badge/Loop-Engineering-f472b6?style=for-the-badge&labelColor=030712)](#quick-start)
[![CI](https://img.shields.io/github/actions/workflow/status/ulises-jeremias/agentic-harness/ci.yml?style=for-the-badge&label=CI&labelColor=030712&color=06b6d4)](https://github.com/ulises-jeremias/agentic-harness/actions/workflows/ci.yml)
[![Discord](https://img.shields.io/discord/1527933660764831825?style=for-the-badge&label=Discord&logo=discord&logoColor=white&labelColor=030712)](https://discord.gg/bR5VyATgka)

<h3>Persistent workspace template and operational harness powered by agent-toolkit.</h3>

<p>
  <strong>agentic-harness</strong> is the L3 persistent workspace layer of the Three-Tier Ecosystem:<br>
  projects, memory, personas, packs, people declarations, loops, goals, and effect-ownership rules.<br>
  Portable capabilities and CLIs come from <a href="https://github.com/ulises-jeremias/agent-toolkit">agent-toolkit</a>;
  interactive TUI and Desktop sessions run in <a href="https://github.com/veasel-labs/veasel">Veasel Code</a>.
</p>

[Quick Start](#quick-start) · [Key Concepts](#key-concepts) · [Architecture](#architecture) · [Docs](#docs) · [Three-Tier Ecosystem](#three-tier-ecosystem) · [Contributing](CONTRIBUTING.md)

Works with **Veasel Code**, **Claude Code**, **Muse Code**, **OpenCode**, **Cursor**, **Gemini CLI**, and **GitHub Copilot**.

</div>

---

> [!NOTE]
> **Powered by [agent-toolkit](https://github.com/ulises-jeremias/agent-toolkit) (`v1.51.1+`)** — the L1.5 portable capability layer and native V CLI.
>
> ```bash
> brew tap ulises-jeremias/homebrew-tap && brew install agent-toolkit   # Homebrew
> yay -S agent-toolkit-bin                                             # Arch AUR (native V)
> uv tool install 'agent-toolkit-cli>=1.11.0'                          # PyPI V-launcher
> agent-toolkit workspace init --dir my-workspace
> ```
>
> Workspace commands use `agent-toolkit` directly:
> `agent-toolkit workspace context` · `agent-toolkit memory` · `agent-toolkit goal` · `agent-toolkit loop` · `agent-toolkit devcompanion` · `agent-toolkit project`
>
> For interactive coding sessions in a TUI or graphical app, use [Veasel Code](https://github.com/veasel-labs/veasel). The former Agent Toolkit Electron Desktop is retired.

---

**agentic-harness** is the canonical stateless workspace template and persistent operational harness. It stores durable state across sessions: indexed repositories, knowledge, persona bindings, client packs, Goal v1/v2 manifests, and loop configurations. **agent-toolkit** owns the portable capability catalog and CLI runtime. **Veasel Code** owns the local V execution runtime for TUI and Desktop sessions.

```text
  Veasel Code / AI Tool  <-->  agentic-harness (L3)  <-->  Your Repos
                               (memory, packs, personas, people, loops, goals)
                               powered by agent-toolkit (L1.5)
```

---

## Quick Start

> "You shouldn't be prompting coding agents anymore. You should be designing loops that prompt your agents." — *Peter Steinberger*

```bash
# 1. Clone as your personal workspace
git clone <this-repo> ~/.agentic-harness
cd ~/.agentic-harness
./scripts/workspace-init.sh

# 2. Index a repo
agent-toolkit project clone owner/my-repo

# 3. Validate a Goal v1/v2 manifest offline (optional)
agent-toolkit goal recipes
agent-toolkit goal validate goals/my-goal.yaml

# 4. Start a daily issue triage loop (L1 = observe only, no writes)
agent-toolkit loop init daily-triage
agent-toolkit loop run daily-triage --no-llm

# 5. Review what the loop found
cat loops/daily-triage/runs/*/report.md

# 6. Check cost and status
agent-toolkit loop status
agent-toolkit loop audit daily-triage

# 7. Open in Veasel Code or your AI tool
veasel          # or: claude / muse / opencode / cursor / gemini
```

> **Loops run between interactive sessions.** Review `loops/<name>/loop.yaml` before scheduling a mutating tier.

See [docs/LOOPS.md](docs/LOOPS.md) for loop definitions and safety boundaries.

### Workspace branch modes

```bash
# Personal workspace (default): creates branch user-workspace/<username>
./scripts/workspace-init.sh

# Shared team workspace: creates branch account-workspace/<name>
./scripts/workspace-init.sh --account-workspace=my-team
```

> [!TIP]
> Edit `.workspace.yaml` after setup to set your GitHub org and default clone directory.

---

## Key Concepts

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Persistent Workspace</h3>
      <sub>This repo holds durable workspace state: knowledge, packs, persona bindings, loops, and goal manifests. <code>agent-toolkit</code> provides the CLI and capabilities; Veasel Code runs interactive coding sessions.</sub>
    </td>
    <td width="50%" valign="top">
      <h3>Ralph Loop</h3>
      <sub>Four-stage feedback cycle:</sub>
      <br>
      <code>Backing Specs -> Context Engineering -> Persistent Memory -> Fix the Loop</code>
      <br><br>
      <sub>Each session reads <code>AGENTS.md</code>, checks <code>knowledge/</code>, routes work, and records discoveries.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>Goals and Effect Governance</h3>
      <sub>Goal v1 and Goal v2 manifests declare repositories, tasks, acceptance criteria, and a <code>policy_ceiling</code> over 17 closed portable effects. Manifests state intent and ceiling; the runtime enforces actual permissions.</sub>
      <br><br>
      <sub><code>agent-toolkit goal validate goal.yaml</code></sub>
    </td>
    <td width="50%" valign="top">
      <h3>Work Routing and Evals</h3>
      <sub>Toolkit <code>v1.51.1+</code> provides the unified <code>core/work</code> router, <code>quality/arena</code> cross-vendor bakeoffs, <code>forge/pr-ship</code> conflict-first PR shipping, and <code>run-blinded-eval.py</code> candidate-SHA receipts.</sub>
      <br><br>
      <sub><code>agent-toolkit inventory</code></sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>Personas and Packs</h3>
      <sub>Personas in <code>personas/</code> bind work-mode constraints from Toolkit's catalog. Packs in <code>packs/</code> bundle per-client context. See <a href="docs/PERSONAS.md">docs/PERSONAS.md</a> and <a href="docs/PACKS.md">docs/PACKS.md</a>.</sub>
      <br><br>
      <sub><code>agent-toolkit workspace load packs/my-client.yaml</code></sub>
    </td>
    <td width="50%" valign="top">
      <h3>Persistent Memory and Queue</h3>
      <sub><code>knowledge/</code> stores version-controlled learnings, processes, and todos. <code>agent-toolkit devcompanion</code> queues background tasks with artifact output.</sub>
      <br><br>
      <sub><code>agent-toolkit memory search "topic"</code></sub>
    </td>
  </tr>
</table>

---

## Structure

```text
agentic-harness/
├── AGENTS.md              # AI orchestration instructions (main config)
├── CLAUDE.md              # Symlink -> AGENTS.md (opencode/Cursor)
├── GEMINI.md              # Symlink -> AGENTS.md (Gemini CLI)
├── bin/
│   └── workspace-context  # Thin wrapper -> agent-toolkit workspace context
├── docs/                  # Guides, references, and methodology
├── knowledge/             # Persistent AI memory (learnings, todos, patterns)
├── personas/              # Workspace persona selections (from Toolkit catalog)
├── people/                # Offline collaborator declarations (agent-toolkit/person@1)
├── packs/                 # Workspace context bundles per client/project
├── profiles/              # Session profiles: pack + persona + skills
├── schemas/               # JSON Schema validation for context surfaces
├── templates/
│   ├── jobs/              # Job templates for agent-toolkit devcompanion
│   ├── loops/             # Loop templates (daily-triage, ci-sweeper, ...)
│   └── people/            # Validated fictional Person examples
├── static/                # Banner and architecture diagrams
├── projects/              # Symlinks to repos (local, gitignored)
└── repos/                 # Cloned repos (local, gitignored)
```

Runtime CLIs come from **agent-toolkit**: `agent-toolkit workspace` · `memory` · `goal` · `loop` · `devcompanion` · `project`.

---

## Architecture

<div align="center">
<img src="static/architecture.svg" alt="agentic-harness architecture: context, harness, and loop stages powered by agent-toolkit" width="96%">
</div>

Full component reference and Mermaid diagrams: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

---

## Docs

| Guide | Description |
|-------|-------------|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Three-Tier Ecosystem, Veasel runtime boundary, and data flow |
| [`docs/SETUP.md`](docs/SETUP.md) | Initial setup and AI tool configuration |
| [`docs/METHODOLOGY.md`](docs/METHODOLOGY.md) | Discipline stages (0-3), Goal v1/v2, and loop tiers |
| [`docs/WORKFLOWS.md`](docs/WORKFLOWS.md) | Task routing (`core/work`, `quality/arena`, `forge/pr-ship`) |
| [`docs/LOOPS.md`](docs/LOOPS.md) | Loop definitions (`loop.yaml`), tiers, and safety gates |
| [`docs/LOOP_CLI.md`](docs/LOOP_CLI.md) | Loop CLI quick reference |
| [`docs/PERSONAS.md`](docs/PERSONAS.md) | Persona catalog and lifecycle (workspace selections) |
| [`docs/PACKS.md`](docs/PACKS.md) | Workspace context bundles (vs Toolkit packs) |
| [`docs/PROJECTS.md`](docs/PROJECTS.md) | Managing repos and symlinks |
| [`docs/DEVCOMPANION.md`](docs/DEVCOMPANION.md) | Background job queue guide |
| [`docs/KNOWLEDGE.md`](docs/KNOWLEDGE.md) | Knowledge base usage and memory CLI |
| [`docs/PEOPLE.md`](docs/PEOPLE.md) | Offline People declarations and legacy Desktop migration boundary |
| [`docs/SWARMS.md`](docs/SWARMS.md) | Retired Swarm v1 preservation notice and Veasel migration |
| [`docs/SCHEMAS.md`](docs/SCHEMAS.md) | Context schemas and Goal v1/v2 schema references |
| [`docs/SECURITY.md`](docs/SECURITY.md) | Credential isolation, effect ownership, and loop hard gates |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to extend and contribute |

---

## Three-Tier Ecosystem

| Layer / Component | Repository | Role |
|-------------------|------------|------|
| **L1 (Workstation)** | [`ulises-jeremias/dotfiles`](https://github.com/ulises-jeremias/dotfiles) / [`HorneroOS`](https://github.com/HorneroOS) | Machine provisioning: chezmoi, shell, personal packages, HorneroOS |
| **L1.5 (Toolkit)** | [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit) | Portable skills, agent definitions, MCP templates, packs, loops, Goal v1/v2 schemas, blinded evals, and native V CLI (`v1.51.1+`) |
| **Runtime (Veasel)** | [`veasel-labs/veasel`](https://github.com/veasel-labs/veasel) | Canonical local V runtime: TUI (SolidJS + OpenTUI) and Desktop (Focus, optional World, Library) |
| **Marketplace** | [`veasel-labs/agent-toolkit`](https://github.com/veasel-labs/agent-toolkit) | Official curated plugin catalog (manifests and provenance only, no separate runtime) |
| **L3 (Workspace)** | [`ulises-jeremias/agentic-harness`](https://github.com/ulises-jeremias/agentic-harness) | Persistent reference workspace (`my-ai-workspace` pattern): projects, knowledge, personas, packs, people, loops, goals |

Agent Toolkit Desktop (`apps/desktop/`) and Swarm v1 execution (`swarm start`, `swarm init`) are retired. Interactive sessions run in Veasel Code; workspace automation and portable validation run through the native `agent-toolkit` V CLI.

---

## Validation

```bash
# Verify workspace contracts
bash scripts/stamp-agents.sh --check
bash scripts/validate-context.sh
python3 scripts/validate-people.py --workspace .

# Verify CLI state
agent-toolkit project list
agent-toolkit memory todo
agent-toolkit workspace context
agent-toolkit goal recipes

# Queue a test job (skeleton mode, no LLM)
agent-toolkit devcompanion queue my-project --template code-review
agent-toolkit devcompanion run-once --no-llm
```

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `agent-toolkit: command not found` | Install the native V CLI via Homebrew, AUR (`agent-toolkit-bin`), GitHub Releases, or `uv tool install 'agent-toolkit-cli>=1.11.0'` |
| `agent-toolkit swarm start` fails with `feature_frozen` | Swarm v1 execution is retired; use [Veasel Code](https://github.com/veasel-labs/veasel) for new orchestration |
| DevCompanion: "No LLM provider" | Set `ANTHROPIC_API_KEY` or `OPENAI_API_KEY`, or use `--no-llm` |
| Pending jobs stuck | Run `agent-toolkit devcompanion status` |
| Skills not loading | Check `agent-toolkit inventory` and your tool or Veasel plugin configuration |

---

<div align="center">

**Star this repo** if you use it.

[Report a bug](https://github.com/ulises-jeremias/agentic-harness/issues/new) · [Request a feature](https://github.com/ulises-jeremias/agentic-harness/issues/new)

</div>

## Contributors

<a href="https://github.com/ulises-jeremias/agentic-harness/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=ulises-jeremias/agentic-harness"/>
</a>

Made with [contributors-img](https://contrib.rocks).
