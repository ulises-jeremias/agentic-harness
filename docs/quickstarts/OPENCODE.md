# opencode Quick Start

> 5-minute setup to use agentic-harness with opencode.

## Prerequisites

- opencode installed
- agentic-harness cloned to `~/.ai-workspace`

## Setup

```bash
cd ~/.ai-workspace
bash scripts/workspace-init.sh
# Install agent-toolkit native V CLI (or PyPI launcher)
brew tap ulises-jeremias/homebrew-tap && brew install agent-toolkit
# or: uv tool install 'agent-toolkit-cli>=1.11.0'
```

opencode reads `CLAUDE.md` (symlinked to `AGENTS.md`) and `.opencode/` configuration.

## First Session

```bash
cd ~/.ai-workspace
opencode
```

In opencode, start with:

```text
Run agent-toolkit workspace context, agent-toolkit memory inject and agent-toolkit memory todo. Tell me what you know about my setup.
```

## Load a Pack

```bash
# Before starting opencode
agent-toolkit workspace load --pack packs/my-project.yaml
opencode
```

## Use Personas

```bash
agent-toolkit workspace load --persona reviewer
opencode
```

The reviewer persona constrains opencode to read-only analysis — no file writes or command execution.

## Key Files

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Symlink to AGENTS.md |
| `.opencode/` | opencode configuration directory |
| `~/.config/opencode/` | Global opencode config |

## Verify It Works

Ask opencode: "What workspace context is loaded?"

## Troubleshooting

- **"CLAUDE.md symlink broken"**: Run `bash scripts/workspace-init.sh` to recreate symlinks
- **"Skills not found"**: Install `agent-toolkit` skills via `agent-toolkit install --tools opencode` (or `dots-ai-toolkits-sync` from `ulises-jeremias/dotfiles`)
