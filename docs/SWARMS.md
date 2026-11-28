# Swarms — Retired Swarm v1 Boundary and Veasel Migration

> **Retirement notice:** Swarm v1 execution (`agent-toolkit swarm start` and
> `agent-toolkit swarm init`) is retired and returns `feature_frozen` in
> `agent-toolkit v1.51.1+`. Interactive coding-agent orchestration now lives in
> [Veasel Code](https://github.com/veasel-labs/veasel) (one local V runtime for
> TUI and Desktop).

This document explains the Swarm v1 boundary in `agentic-harness`, how to
preserve and inspect existing `.agent-toolkit/swarm/` state safely, and where
new orchestration runs belong.

---

## Ownership in the Three-Tier Ecosystem

| Component | Repository | Role |
|-----------|------------|------|
| **New Orchestration Runtime** | [`veasel-labs/veasel`](https://github.com/veasel-labs/veasel) | Canonical local V runtime with TUI (SolidJS + OpenTUI) and Desktop (Focus, optional World, Library) |
| **Capability & Compatibility CLI** | [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit) | Rejects new Swarm v1 `start`/`init` (`feature_frozen`); keeps historical inspection and explicit recovery commands |
| **Reference Workspace (L3)** | `ulises-jeremias/agentic-harness` (this repo) | Preserves sample `swarms/` overrides and sanitized historical examples under `examples/swarms/` |

For the upstream retirement boundary and recorded evidence, see
[`SWARM_V1_DISPOSITION.md`](https://github.com/ulises-jeremias/agent-toolkit/blob/main/docs/SWARM_V1_DISPOSITION.md)
and
[`VEASEL_COMPATIBILITY.md`](https://github.com/ulises-jeremias/agent-toolkit/blob/main/docs/VEASEL_COMPATIBILITY.md).

---

## What Current Agent Toolkit Builds Do

Current `agent-toolkit` CLI and HTTP dispatch reject `swarm start` and
`swarm init` with `feature_frozen` before resolving a workspace or creating a
run.

```bash
agent-toolkit swarm start ...   # rejected: feature_frozen
agent-toolkit swarm init ...    # rejected: feature_frozen
```

Use **Veasel Code** for interactive multi-step coding sessions, approvals, and
tool execution, and use `core/work` + `quality/arena` + `forge/pr-ship` for
portable worktree-isolated workflows.

---

## Preserving and Inspecting Historical Runs

No general Swarm-to-Veasel importer exists. Keep existing
`.agent-toolkit/swarm/` records, Git worktrees, branches, handoffs, artifacts,
and locally modified recipes intact.

> [!WARNING]
> Back up `.agent-toolkit/swarm/` before running any inspection or recovery
> command. Historical `list` and `status` commands can reconcile stale
> `PersonSession` records and append trace events when worker loss is detected,
> so treat them as potentially state-changing. Never run `cleanup` or `prune`
> as part of a migration or upgrade.

Available inspection and explicit stop commands for existing user-owned runs:

```bash
agent-toolkit swarm list
agent-toolkit swarm status <run-id>
agent-toolkit swarm report <run-id>
agent-toolkit swarm logs <run-id>
agent-toolkit swarm artifacts <run-id>
agent-toolkit swarm handoffs <run-id>
agent-toolkit swarm doctor
```

Only run `agent-toolkit swarm stop <run-id>` or `agent-toolkit swarm cancel <run-id>`
when intentionally stopping an existing run. Check `agent-toolkit swarm --help`
before invoking any historical action command.

---

## Offline Reference Files in This Repo

The files below remain in `agentic-harness` as sanitized historical examples
and compatibility fixtures:

```text
agentic-harness/
  .agent-toolkit/swarm.yaml        # historical sample config
  swarms/{pair,team,full}.yaml     # historical recipe override examples
  examples/swarms/
    fix-a-bug/                     # sanitized pair artifacts
    implement-a-feature/           # sanitized team artifacts
    review-and-refactor/           # sanitized full artifacts
  scripts/demo-swarm.sh            # checks Swarm v1 compatibility & feature_frozen guard
```

Run `./scripts/demo-swarm.sh` to verify the installed `agent-toolkit` CLI's
compatibility commands (`swarm doctor`, `swarm recipes`, `swarm list`) and
confirm that `swarm start` fails closed with `feature_frozen`.
