# Claude Code Quick Start

> 5-minute setup to use agentic-harness with Claude Code.

## Prerequisites

- Claude Code installed (`npm install -g @anthropic-ai/claude-code`)
- agentic-harness cloned to `~/.ai-workspace`

## Setup

```bash
cd ~/.ai-workspace
bash scripts/workspace-init.sh
# Install agent-toolkit native V CLI (or PyPI launcher)
brew tap ulises-jeremias/homebrew-tap && brew install agent-toolkit
# or: uv tool install 'agent-toolkit-cli>=1.11.0'
```

Claude Code reads `CLAUDE.md` which is symlinked to `AGENTS.md`. The harness is already configured.

## First Session

```bash
cd ~/.ai-workspace
claude
```

In Claude Code, start with:

```text
Run agent-toolkit workspace context, agent-toolkit memory inject and agent-toolkit memory todo. What do you know about my setup?
```

Claude Code will read AGENTS.md (via CLAUDE.md symlink), load workspace context, and inject any saved knowledge entries.

## Load a Pack

```bash
# Before starting Claude
agent-toolkit workspace load --pack packs/my-project.yaml
claude
```

Claude Code now sees your project repos, conventions, and LLM policy.

## Use Personas

```bash
# Load persona before starting
agent-toolkit workspace load --persona implementer
claude
```

## Key Files

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Symlink to AGENTS.md — routing table |
| `~/.claude/CLAUDE.md` | Global Claude instructions (managed by `agent-toolkit` / `dotfiles`) |
| `~/.claude/settings.json` | Claude Code settings |

## Verify It Works

Ask Claude Code: "What persona is active and what packs are loaded?"

It should respond with the active persona constraints and pack context.

## Troubleshooting

- **"AGENTS.md not found"**: Make sure you're in `~/.ai-workspace` when starting Claude
- **"No skills available"**: Install `agent-toolkit` plugins via `claude plugin marketplace add ulises-jeremias/agent-toolkit` or run `dots-ai-toolkits-sync` (from `ulises-jeremias/dotfiles`)
