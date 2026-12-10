# FAQ — agentic-harness

> Common questions and answers for new and experienced users.

---

## Getting Started

### Do I need dotfiles or agent-toolkit plugins to use agentic-harness?

No. The harness works standalone with any AI coding tool (`veasel`, `claude`, `opencode`, `cursor`, `muse`, `copilot`, `gemini`). However, installing `ulises-jeremias/agent-toolkit` and syncing capabilities via `ulises-jeremias/dotfiles` adds:

- Portable skill packs (Jira, GitHub, ClickUp, review, security, Creative Studio)
- `agent-toolkit` CLIs (`workspace`, `memory`, `goal`, `loop`, `devcompanion`, `project`)
- MCP server templates

You can use the harness for memory, personas, packs, and loops standalone; `agent-toolkit` capabilities are recommended.

### Which AI tools and runtimes does the harness support?

Veasel Code (TUI and Desktop), Claude Code, Muse Code, OpenCode, Cursor, GitHub Copilot, and Gemini CLI. `CLAUDE.md`, `GEMINI.md`, and `.github/copilot-instructions.md` symlink to `AGENTS.md` so all clients see the same workspace instructions.

### Where did Agent Toolkit Desktop and Swarm v1 go?

Agent Toolkit's former Electron Desktop (`apps/desktop/`) and Swarm v1 execution (`swarm start`, `swarm init`) are retired. Interactive TUI and Desktop sessions belong to [Veasel Code](https://github.com/veasel-labs/veasel), while `agent-toolkit` (`v1.51.1+`) focuses on portable capabilities, offline Goal v1/v2 validation, loops, memory, and blinded evaluations.

### How long does setup take?

- **First-time setup**: ~5 minutes (clone + `scripts/workspace-init.sh`)
- **With `agent-toolkit` skills**: ~15 minutes (includes skill installation via `agent-toolkit install` or `dots-ai-toolkits-sync`)
- **With loop scheduling**: ~20 minutes (includes systemd/launchd config)

---

## Context Engineering

### What's the difference between a pack and a profile?

| Feature | Pack | Profile |
|---------|------|---------|
| Purpose | Per-project context | Session preset |
| Contains | Repos, IDs, conventions, LLM policy | Pack + persona + skills |
| File type | `packs/*.yaml` | `profiles/*.yaml` |
| Use case | "I'm working on client X" | "I want implementer mode for client X" |

A pack describes the project. A profile describes how you want to work on it.

### When should I use a persona vs a subagent?

- **Persona**: Session-level. Constrains ALL AI behavior for the entire session. Use for: "Today I'm reviewing code" or "I'm only researching, no changes."
- **Subagent**: Task-level. Delegated from within a persona. Use for: "Plan this feature" (planner) or "Review this PR" (code-reviewer).

Think of personas as your role and subagents as your team.

### How do I handle multiple clients?

Create a pack per client and load it at session start:

```bash
agent-toolkit workspace load packs/acme-corp.yaml
# ... work on Acme tasks ...
agent-toolkit workspace load packs/startup-x.yaml
# ... switch to Startup X ...
```

Each pack isolates repos, tools, and LLM policies. No cross-contamination between clients.

### What should I put in knowledge/ vs just documenting in code?

| Put in knowledge/ | Keep in code/docs |
|-------------------|-------------------|
| Patterns discovered during work | API docs and READMEs |
| User preferences (naming, style) | Code comments |
| Process workflows that change | Architecture decisions (ADRs) |
| Gotchas and workarounds | Technical specifications |
| Follow-up todos | Issue trackers |

Knowledge is what the AI learned through interaction. Documentation is what you wrote intentionally.

---

## Loop Engineering

### What tier should my loop start at?

Always start at **Tier 1** (report-only). Tier 1 loops:

- Read data only (no writes, PRs, comments)
- Print a report to terminal/STATE.md
- Cannot cause damage

Move to Tier 2 after you've reviewed Tier 1 output for at least a week. Move to Tier 3 only after Tier 2 has run successfully for at least a month.

### How do loops survive between terminal sessions?

Each loop stores its state in `loops/<name>/STATE.md`. The loop reads its previous state on each run. If you schedule with `agent-toolkit loop schedule`, systemd or launchd runs it on a timer without an open terminal.

### How much do loops cost?

Depends on the loop and model. A rough estimate:

| Tier | Example | Tokens/run | Est. cost/day |
|------|---------|-----------|---------------|
| L1 | Daily issue triage | ~5K | ~$0.05 |
| L2 | PR babysitter (10 PRs) | ~20K | ~$0.20 |
| L3 | CI sweeper (5 repos) | ~50K | ~$0.50 |

Use `agent-toolkit loop cost <name> --monthly` for accurate projections based on actual token usage.

---

## Knowledge Base

### How big can knowledge/ get before it causes problems?

The practical limit depends on your AI tool's context window. `agent-toolkit memory inject` outputs all knowledge entries. If your context window is 200K tokens (Claude), you can comfortably store 50-100 knowledge entries before injection dominates the context.

For larger knowledge bases:

- Archive stale entries periodically
- Use the search command instead of inject for targeted lookups
- Split very large entries into multiple smaller ones

### How do I prevent knowledge from getting stale?

Use `agent-toolkit memory review --stale` to detect entries older than your threshold. Review the knowledge base monthly. Archive entries that reference tools/processes that no longer exist.

---

## Dev Companion

### When should I queue vs work interactively?

| Queue when... | Work interactively when... |
|---------------|--------------------------|
| Task will take >5 minutes | Task is quick and you're waiting |
| You have multiple things to do | You need immediate feedback |
| The task is standard (code review, PR) | The task requires exploration |
| You want to batch similar work | You're debugging something |

### Can I run dev companion without an LLM?

Yes. Use `--no-llm` for a skeleton plan. This is useful for Cursor/Copilot-only setups where you drive the LLM inside the IDE with the client's account.

---

## Troubleshooting

### The AI doesn't seem to see my pack/persona/skills

Run `agent-toolkit workspace context` and check the output. It prints every loaded context surface. Missing entries usually mean:

- Pack file has invalid YAML (check with schema validation)
- Persona frontmatter is malformed
- Skills aren't installed or `HARNESS_RUNNER_DIR` isn't set

### My loop stopped working after a repo rename

Loops store repo paths in STATE.md. If you rename or move a repo, update the path in the loop's STATE.md file or re-initialize the loop with `agent-toolkit loop init <name> --template <name>`.

### I get "policy_no_provider_available" from dev companion

Your LLM policy is too restrictive. Check:

1. `DOTS_AI_DEVCOMPANION_LLM_ALLOWLIST` — is your provider listed?
2. `DOTS_AI_DEVCOMPANION_LLM_STRICT` — is strict mode blocking fallback?
3. Run `dots-devcompanion llm-status` to see the active policy.
