# Glossary

Shared terminology for the Three-Tier Ecosystem, Veasel Code runtime, and `agentic-harness`.

> **Axes to keep separate:** The **Three-Tier Ecosystem** defines ownership (`L1` Workstation -> `L1.5` Toolkit -> `L3` Workspace, paired with Veasel Code runtime). **Discipline Stages** (0-3) describe workspace maturity. **Loop Tiers** (`L1`/`L2`/`L3`) describe loop mutation autonomy.

## A

**AGENTS.md**
: Root-level file instructing AI tools how to operate in this workspace. Symlinked as `CLAUDE.md`, `GEMINI.md`, and `.github/copilot-instructions.md` for portability.

**agentic-harness**
: The L3 persistent reference workspace (`my-ai-workspace` pattern) storing `projects/`, `knowledge/`, `personas/`, `packs/`, `people/`, `loops/`, and `goals/`. Consumes capabilities and CLIs from `agent-toolkit` (`v1.51.1+`) and does not ship a runtime.

**dotfiles**
: The L1 machine provisioning repository (`ulises-jeremias/dotfiles`) managing chezmoi configs, shell/OS packages, and native plugin sync (`dots-ai-toolkits-sync`) — superseding the archived `agentic-workstation` repository.

**agent-toolkit**
: The L1.5 capability layer (`v1.51.1+`): portable skills, agent definitions, MCP templates, solution packs, loop templates, Goal v1/v2 schemas, blinded evaluation harness (`run-blinded-eval.py`), and native V CLI.

## C

**core/work**
: Unified engineering router skill in `agent-toolkit` that inspects repo signals, workspace packs, and Goal v2 `policy_ceiling` to pick a single playbook, require independent cross-vendor review, bind receipts to candidate SHAs, and ship PRs conflict-first.

## E

**evidence receipt (`goal-evidence-v1`)**
: JSON verification record bound to a `candidate_sha` with an explicit `evidence_mode` (`fixture`, `hermetic`, or `real`), produced and checked by `scripts/run-blinded-eval.py` in `agent-toolkit`.

## F

**forge/pr-ship**
: Toolkit skill for conflict-first PR shipping: conflict resolution, skeptical review-thread triage, push-before-reply SHA citations, dual GitHub Check Runs + Commit Statuses verification, and Goal v2 policy checks.

## G

**Goal v1 / Goal v2**
: Offline declarative manifests validated by `agent-toolkit goal validate|export|plan`. Goal v1 defines authorized repositories, acceptance criteria, deadline, budgets, and tasks. Goal v2 adds per-task requested effects and a Goal-wide `policy_ceiling` over 17 closed portable effects.

## K

**knowledge base**
: The `knowledge/` directory storing cross-session learnings, processes, skills, and todos managed through `agent-toolkit memory`.

## L

**loop**
: A recurring budgeted workflow defined in `loops/<name>/loop.yaml` and executed by `agent-toolkit loop` with worktree isolation, exit conditions, and a PATH-first `gh` hard gate.

**loop tier**
: Autonomy level for loops: L1 (report-only), L2 (assisted allowlisted mutations), L3 (unattended on allowlist with verifier receipts).

## M

**MCP**
: Model Context Protocol. `agent-toolkit` distributes MCP templates; Veasel Code enforces per-session MCP server trust and per-call approval.

## P

**pack**
: Do not conflate the three uses:
: - **Workspace pack** (`packs/*.yaml` in `agentic-harness`): per-client/project context bundle loaded by `agent-toolkit workspace load`.
: - **Solution pack** (`packs/` in `agent-toolkit`): docs-only workflow guide.
: - **Marketplace plugin** (`plugins/` compiled in `agent-toolkit`, cataloged in `veasel-labs/agent-toolkit`): installable capability bundle.

**People (`agent-toolkit/person@1`)**
: Offline collaborator declarations stored in `people/<id>.json` and validated by `scripts/validate-people.py`. Separate from live sessions; former Toolkit Electron Desktop People CRUD and PTY launches are retired.

**persona**
: Work-mode constraints (`personas/*.md`) binding allow/deny actions, output format, and handoffs from Toolkit's catalog.

**policy_ceiling**
: Goal v2 top-level upper bound on requested effects. Task effect requests must be a subset of `policy_ceiling`; the runtime still intersects requests with its own enforced policy before execution.

**profile**
: Composable session preset (`profiles/*.yaml`) combining a pack, persona, and optional skills/loops.

## Q

**quality/arena**
: Toolkit skill for blinded cross-vendor multi-model candidate bakeoffs in isolated git worktrees, manual cherry-pick/grafting, and candidate-SHA-bound `goal-evidence-v1` receipts.

## S

**Swarm v1 (retired)**
: Legacy `agent-toolkit swarm` orchestration. `start` and `init` are disabled (`feature_frozen`); historical inspection/stop commands remain for user-owned `.agent-toolkit/swarm/` records. Interactive coding orchestration now belongs to Veasel Code.

## V

**Veasel Code (`veasel-labs/veasel`)**
: Canonical local V runtime for interactive coding sessions, replacing the retired Agent Toolkit Electron Desktop (`apps/desktop/`). Ships both a TUI (SolidJS + OpenTUI) and a Desktop interface (Focus, optional World, and Library).

**Veasel Plugin Catalog (`veasel-labs/agent-toolkit`)**
: Official curated plugin marketplace catalog (`registry/registry.yaml`) with manifest provenance and review state, containing no separate runtime.
