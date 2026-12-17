<div align="center">

<img alt="agentic-harness" src="static/hero-banner.svg" width="100%">

<br>
<br>

[![Veasel](https://img.shields.io/badge/Veasel-Repo%20Starter-06b6d4?style=for-the-badge&labelColor=030712)](https://github.com/veasel-labs/veasel)
[![CI](https://img.shields.io/github/actions/workflow/status/ulises-jeremias/agentic-harness/ci.yml?style=for-the-badge&label=CI&labelColor=030712&color=06b6d4)](https://github.com/ulises-jeremias/agentic-harness/actions/workflows/ci.yml)
[![Discord](https://img.shields.io/discord/1527933660764831825?style=for-the-badge&label=Discord&logo=discord&logoColor=white&labelColor=030712)](https://discord.gg/bR5VyATgka)

<h3>Minimal per-repository <code>.veasel/</code> starter template for coding agents.</h3>

<p>
  <strong>agentic-harness</strong> provides a lightweight, copy-into-any-repo starter bundle:
  <code>AGENTS.md</code>, optional <code>.veasel/project.json</code> worktree hooks,
  and an opt-in <code>.veasel/memory.md</code> convention.<br>
  Interactive sessions, managed worktrees, presets, automations, and local SQLite state live in
  <a href="https://github.com/veasel-labs/veasel">Veasel</a>;
  portable skills and multi-tool CLI installation live in
  <a href="https://github.com/ulises-jeremias/agent-toolkit">agent-toolkit</a>.
</p>

[Quick Start](#quick-start) · [Starter Layout](#starter-layout) · [Ecosystem](#ecosystem) · [Validation](#validation) · [Contributing](CONTRIBUTING.md)

Works with **Veasel**, **Claude Code**, **Codex**, **OpenCode**, **Cursor**, **Gemini CLI**, and **GitHub Copilot**.

</div>

---

> [!NOTE]
> **No global workspace directory required.**
> Veasel opens any Git repository directly and stores operational state (projects,
> threads, worktrees, presets, opt-in project memories, automations, MCP servers,
> and plugins) in its local SQLite database. The legacy global workspace monolith
> (`packs/`, `profiles/`, `people/`, `templates/jobs/`, `bin/workspace-context`)
> has been retired in favor of this minimal per-repo starter template.

---

## Quick Start

Copy the starter files into the root of any Git repository:

```bash
git clone --depth 1 https://github.com/ulises-jeremias/agentic-harness.git /tmp/agentic-harness
cp -r /tmp/agentic-harness/templates/veasel-repo/AGENTS.md \
      /tmp/agentic-harness/templates/veasel-repo/.veasel \
      /path/to/your-repo/
```

Then open your repository in [Veasel](https://github.com/veasel-labs/veasel) (Desktop or TUI) or your preferred coding agent:

1. Edit `AGENTS.md` with your repository's build, test, and lint commands.
2. Customize `.veasel/project.json` if Veasel should run `setup` commands or copy gitignored files (such as `.env.local`) when creating isolated Git worktrees.
3. Optionally record durable, human-reviewed repository notes in `.veasel/memory.md`.

---

## Starter Layout

```text
templates/veasel-repo/
├── AGENTS.md              # Repo-local agent instructions and verification commands
├── README.md              # Copy-into-repo usage guide
└── .veasel/
    ├── project.json       # Optional worktree setup hooks and copy_files list
    └── memory.md          # Optional opt-in per-repo memory convention
```

### `.veasel/project.json`

Validated against [`schemas/veasel-project.schema.json`](schemas/veasel-project.schema.json):

```json
{
  "setup": [
    "echo \"Worktree ready: $(pwd)\""
  ],
  "copy_files": [
    ".env.local"
  ],
  "memory_file": ".veasel/memory.md"
}
```

- **`setup`**: Commands executed sequentially by Veasel when initializing a new isolated Git worktree.
- **`copy_files`**: Repo-relative local/gitignored files (`.worktreeinclude`-style) copied from the primary checkout into each new worktree.
- **`memory_file`**: Optional repo-relative pointer to a human-curated project memory file (defaults to `.veasel/memory.md`).

---

## Ecosystem

| Component | Repository | Role |
| --- | --- | --- |
| **Runtime** | [`veasel-labs/veasel`](https://github.com/veasel-labs/veasel) | Zero-setup local-first SQLite cockpit (Desktop + TUI), managed Git worktrees, presets, automations, opt-in per-project memory, `veasel manifest export/apply` |
| **Plugin & Preset Catalog** | [`veasel-labs/agent-toolkit`](https://github.com/veasel-labs/agent-toolkit) | Curated plugin & preset registry for Veasel's `/settings -> Plugins` browser |
| **Portable Capability CLI** | [`ulises-jeremias/agent-toolkit`](https://github.com/ulises-jeremias/agent-toolkit) | Portable skills, agent presets, MCP definitions, `install`, `doctor`, `insights`, `ci-wait` |
| **Per-Repo Starter** | [`ulises-jeremias/agentic-harness`](https://github.com/ulises-jeremias/agentic-harness) | Minimal per-repository `.veasel/` starter template (`AGENTS.md`, `.veasel/project.json`, `.veasel/memory.md`) |

---

## Validation

```bash
# Verify AGENTS.md spec-hash stamp
bash scripts/stamp-agents.sh --check

# Validate .veasel/project.json starter against JSON Schema
bash scripts/validate-context.sh

# Run starter template tests
pytest tests/ -v
```

---

<div align="center">

[Report a bug](https://github.com/ulises-jeremias/agentic-harness/issues/new) · [Request a feature](https://github.com/ulises-jeremias/agentic-harness/issues/new)

</div>
