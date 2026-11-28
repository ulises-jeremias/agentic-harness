# Changelog

All notable changes to agentic-harness are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

> [!NOTE]
> For commit-level detail, see the [commit history](https://github.com/ulises-jeremias/agentic-harness/commits/main).

---

<!-- markdownlint-disable MD024 -->
## [Unreleased]

### Changed

- **Three-Tier Ecosystem and Veasel Runtime alignment** — aligned `README.md`, `AGENTS.md`, `docs/`, `templates/`, and `scripts/` with `agentic-workstation` (L1), `agent-toolkit v1.51.1+` (L1.5), `veasel-labs/veasel` (canonical TUI + Desktop with Focus, optional World, and Library), `veasel-labs/agent-toolkit` (curated plugin catalog), and `agentic-harness` (L3 reference workspace).
- **Toolkit `v1.51.1+` capabilities and Goal v1/v2 governance** — documented `core/work`, `quality/arena`, `forge/pr-ship`, Goal v1/v2 (`policy_ceiling`, 17 closed portable effects, `agent-toolkit goal`), and blinded evaluations (`run-blinded-eval.py`, `goal-evidence-v1` receipts).
- **Retired Agent Toolkit Desktop and Swarm v1 boundaries** — updated `docs/PEOPLE.md`, `docs/SWARMS.md`, `scripts/demo-swarm.sh`, and `examples/swarms/` to reflect retired Electron Desktop and disabled Swarm v1 `start`/`init` (`feature_frozen`), preserving historical state and pointing new sessions to Veasel Code.
- **People contract mirrors** — synced `schemas/person.schema.json` (adds optional `notes`), `scripts/validate-people.py`, and `schemas/people-contracts.lock.json` from `agent-toolkit` `main`.
- **CLI reference and contract tests** — updated `scripts/generate-reference.sh` (includes `goal`, sanitizes `$HOME`), regenerated `docs/REFERENCE.md`, and added `tests/test_workspace_contracts.py`.

## [1.4.0] — 2026-11-02

### Added

- **People reference instance** ([#197](https://github.com/ulises-jeremias/agentic-harness/pull/197)) — adds the `agent-toolkit/person@1` persistence contract, JSON schemas and lock file, a reviewed fictional Person template, validation tooling, and lifecycle guidance. The docs distinguish durable identity records from live agent sessions and document current GUI/runtime limitations.
- **Automated context and people validation** — CI now runs the Python test suite and validates the People data surface, including schema compatibility and workspace fixtures.

### Changed

- **Toolkit alignment** ([#198](https://github.com/ulises-jeremias/agentic-harness/pull/198)) — refreshes harness guidance to treat Agent Toolkit as the source of truth for skills, agents, profiles, and workflows.
- **Persistent workspace structure** ([#193](https://github.com/ulises-jeremias/agentic-harness/pull/193)) — normalizes Agentic Harness as a durable workspace overlay and updates repository guidance and examples.

## [1.3.0] — 2026-08-06

### Added

- **Agent Toolkit Swarms — reference workspace** — Harness now demonstrates Agent Toolkit Swarms: sample config `.agent-toolkit/swarm.yaml`, recipe overrides `swarms/{pair,team,full}.yaml`, examples `examples/swarms/{fix-a-bug,implement-a-feature,review-and-refactor}` (pair/team/full with Herdr vs tmux), sanitized artifacts, `docs/SWARMS.md` (three-repo arch, Herdr/tmux, budgets, gates, offline demo), and offline demo `scripts/demo-swarm.sh` (`--runner skeleton --ui tmux`).

### Added

- **Muse Code support (Meta, <https://developer.meta.com/ai/products/muse-code/>)** — new tool profile `muse` for `muse` CLI (`https://dev.meta.ai/install.sh`). New quickstart `docs/quickstarts/MUSE_CODE.md` (Agent Skills spec: `~/.config/muse/skills/<name>` + `.agents/skills`), updated `README.md`, `AGENTS.md`, and `docs/SETUP.md` prerequisites.

## [1.1.0] — 2026-08-05

### Added

- Hard autonomy gate (`agent-toolkit loop`): PATH-first `gh` shim during `loop run` that enforces tier/allowlist/deny and requires verifier receipts for merge/close (exit code 78 on denial)
- `loop run --force` bypasses `max_runs_per_day` budget
- Runner prompt now loads `request.md`, injects a HARD autonomy contract, and persists `prompt.md` per run
- STATE.md pending/escalations are preserved across runs; list items with `#` are quoted
- Loop starter templates (daily-triage, issue-triage, pr-babysitter) document silent-ops style and `per_page=50` scanning lessons from production OSS loops

### Fixed

- Loop hard gate follow-up (CodeRabbit on #166): fail-closed gate install, stricter `gh` mutation classification, redacted audit argv, HMAC receipt binding, always-quoted STATE strings, docs/workshop fence fixes
- `agent-toolkit loop` no longer wiped `pending`/`escalations` after every run
- ISO timestamps in STATE.md parsed as datetime by PyYAML no longer crash the budget gate
- Duplicate `_try_opencode_runner` definition removed

## [1.0.0] — Stable

### Added

- Loop engineering with L1 (report-only), L2 (PR-gated), L3 (unattended) safety tiers
- 7 loop templates: daily-triage, issue-triage, pr-babysitter, ci-sweeper, dep-sweeper, changelog-drafter, post-merge-cleanup
- Dev companion background job queue with 5 templates: code-review, create-pr, fix-ci, investigate, refactor
- Project indexer with clone + symlink management (`agent-toolkit project`)
- Workspace context snapshot generation and validation (`bin/workspace-context`)
- Persona system with 5 work modes: implementer, reviewer, researcher, architect, writer
- Pack system for project context switching with YAML-based configuration
- Knowledge base with persistent cross-session AI memory (`knowledge/`)
- Session profiles combining pack + persona + skills (`profiles/`)
- JSON Schema validation for all context surfaces: packs, personas, knowledge, loops, jobs
- 3 example walkthroughs: solo-dev-daily-triage, pr-babysitter, oss-contribution
- Comprehensive documentation: 9 docs covering setup, methodology, workflows, loops, personas, packs, projects, devcompanion, and knowledge
- Multi-tool portability: symlinks for Claude Code, opencode, Cursor, Gemini CLI, GitHub Copilot
- Architecture diagram with Mermaid visualizations (`docs/ARCHITECTURE.md`)
- Full agent-toolkit loop CLI reference (`docs/LOOP_CLI.md`)
- FAQ page covering common questions and scenarios (`docs/FAQ.md`)
- Security model documentation (`docs/SECURITY.md`)
- Performance and scaling guidance (`docs/PERFORMANCE.md`)
- Migration guide for existing AI workflows (`docs/MIGRATION.md`)
- Tool-specific quick-start guides for all 5 supported AI tools (`docs/quickstarts/`)
- "Your First PR with agentic-harness" end-to-end tutorial (`docs/tutorials/FIRST_PR.md`)
- Multi-client setup tutorial for freelancers and agencies (`docs/tutorials/MULTI_CLIENT_SETUP.md`)
- Sample knowledge base with realistic entries demonstrating persistent memory
- .devcontainer/devcontainer.json for GitHub Codespaces onboarding
- LLM policy integration with agentic-workstation dev companion runner

### Changed

- Renamed from `ai-workspace` to `agentic-harness` (ADR-002)
- Renamed workspace-knowledge-sync skill to harness-knowledge-sync

## [0.4.0] — Observability

### Added

- Structured trace and telemetry primitives
- Loop closure audit trail
- Cost tracking per loop at Tier 1

### Changed

- Loop audit outputs now include cost accumulator
- STATE.md format extended with total_tokens and total_cost fields

## [0.3.0] — Loop Engine

### Added

- First-class loop primitives: init, run, status, audit, cost
- STATE/LOOP spine with exit condition DSL
- Maker/checker pattern for L2+ loops
- Loop template directory with 7 reusable templates
- systemd/launchd scheduler integration

### Changed

- Loop directory structure standardized: `loops/<name>/LOOP.md` + `STATE.md`
- Exit conditions moved from inline flags to LOOP.md YAML frontmatter

## [0.2.0] — Context Contracts

### Added

- JSON Schema validation for all context surfaces
- Pack schema with repo, convention, tool, and LLM policy definitions
- Persona frontmatter schema with allow/deny/handoff rules
- Knowledge entry schema for learnings and processes
- Loop result schema with exit codes and cost tracking
- Profile schema combining pack + persona + skills
- Pre-commit hooks for schema validation
- CI smoke tests for context validation

### Changed

- Pack format standardized: YAML with validated fields
- Persona format: Markdown with YAML frontmatter
- Knowledge entries: Frontmatter with type, date, and context fields

<!-- markdownlint-enable MD024 -->

---

[Unreleased]: https://github.com/ulises-jeremias/agentic-harness/compare/v1.4.0...HEAD
[1.4.0]: https://github.com/ulises-jeremias/agentic-harness/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/ulises-jeremias/agentic-harness/tree/v1.3.0
[1.1.0]: https://github.com/ulises-jeremias/agentic-harness/releases/tag/v1.1.0
[1.0.0]: https://github.com/ulises-jeremias/agentic-harness/releases/tag/v1.0.0
[0.4.0]: https://github.com/ulises-jeremias/agentic-harness/releases/tag/v0.4.0
[0.3.0]: https://github.com/ulises-jeremias/agentic-harness/releases/tag/v0.3.0
[0.2.0]: https://github.com/ulises-jeremias/agentic-harness/releases/tag/v0.2.0
