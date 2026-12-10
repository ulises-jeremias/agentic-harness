# The Complete Stack — dotfiles + agent-toolkit + veasel + agentic-harness

> **Architecture reference:** this is an older walkthrough. Check each
> repository's current README and the Agent Toolkit guides before executing
> setup commands; installation surfaces and ownership contracts evolve.

Integrated tutorial: how the three layers of the Personal DX Stack work together.

**Time**: ~2.5 hours | **Prerequisites**: None — starts from zero

---

## The Three-Layer Architecture

| Layer | Repository | What it provides |
|-------|-----------|-----------------|
| **L1 — Infrastructure** | **dotfiles** (`ulises-jeremias/dotfiles`) | Machine provisioning, chezmoi, packages, `dots-ai-toolkits-sync` |
| **L1.5 — Capability** | **agent-toolkit** (`v1.51.1+`) | Skills, agents, MCP, Goal v1/v2, blinded evals, native V CLI |
| **Runtime** | **veasel** (`veasel-labs/veasel`) | Local V runtime: TUI (SolidJS + OpenTUI) and Desktop (Focus, optional World, Library) |
| **L3 — Workspace** | **agentic-harness** | Persistent workspace: memory, persona bindings, packs, people, loops, goals |

The harness is the **reference workspace** — it holds durable state and wires it via Toolkit CLIs. Toolkit ships the runtime; workstation provisions the machine.

You can use the Capability Layer alone (skills without persistent memory). You can use the Workspace Layer alone (memory without extra skills). Together, they form a complete AI-native workflow.

---

## Part 1: Setup the Foundation (30 min)

### Install the machine & capability layers (L1 / L1.5)

Capabilities CLI only (fastest):

```bash

uv tool install 'agent-toolkit-cli>=1.11.0' && agent-toolkit install --dry-run

```

Or full workstation with dotfiles:

```bash

chezmoi init --apply ulises-jeremias/dotfiles

```

Verify:

```bash

agent-toolkit doctor && dots-ai-toolkits-sync --dry-run

```

```text

Skills: 100+ portable skills
Agents: configured per host tool
MCP templates: wired via agent-toolkit / dotfiles
CLI tools: agent-toolkit, veasel, dots-ai-toolkits-sync, dots-creative-doctor

```

### Clone the harness (Workspace Layer)

```bash

git clone https://github.com/ulises-jeremias/agentic-harness ~/.ai-workspace
cd ~/.ai-workspace
bash scripts/workspace-init.sh

```

Verify:

```bash

agent-toolkit workspace

```

```text

=== Workspace Context Snapshot ===
Harness dir: /home/you/.ai-workspace
Workstation skills: detected (52 skills)
Knowledge entries: 0
Active packs: none

```

Both layers are connected — the harness discovers the workstation's skills automatically.

---

## Part 2: Configure Your First Project (20 min)

### Create the project

```bash

mkdir ~/projects/hello-stack
cd ~/projects/hello-stack
git init
cat > hello.py << 'EOF'
"""Hello Stack — demo project for the complete agentic stack."""
import argparse

def main():
    parser = argparse.ArgumentParser(description="Hello Stack CLI")
    parser.add_argument("--name", default="World", help="Name to greet")
    args = parser.parse_args()
    print(f"Hello, {args.name}!")

if __name__ == "__main__":
    main()
EOF
git add . && git commit -m "feat: initial hello-stack project"

```

### Add AGENTS.md (Application — your project)

Create `AGENTS.md` in the project root:

```markdown

# AGENTS.md — hello-stack

## Routing

| Task | Delegate to |
|------|------------|
| Jira tasks | jira-assistant skill |
| Planning | planner subagent |
| Implementation | implementer subagent |
| Code review | code-reviewer subagent |
| PR creation | github-cli-workflow skill |

## Conventions

- Python 3.12+
- Conventional Commits: feat:, fix:, docs:, chore:
- pytest for testing
- argparse for CLI

```

### Link the project to the harness

```bash

cd ~/.ai-workspace
agent-toolkit project link ~/projects/hello-stack hello-stack

```

### Create a pack

`~/.ai-workspace/packs/hello-stack.yaml`:

```yaml

name: hello-stack
repos:

  - path: projects/hello-stack
    primary: true
conventions:
  commits: conventional-commits
  language: python
  framework: argparse
  testing: pytest

```

---

## Part 3: End-to-End Task (45 min)

### Start your AI session

```bash

cd ~/.ai-workspace
agent-toolkit workspace load --pack packs/hello-stack.yaml
claude  # or opencode / cursor

```

```text

[AI reads AGENTS.md]
Workspace context loaded: hello-stack
Skills available: 52 (jira-assistant, github-cli-workflow, planner, implementer, code-reviewer, ...)
Knowledge: 0 entries (new workspace)

```

### Find work to do

```text

Check if there are any GitHub issues on the hello-stack project.

```

The AI uses the **agent-toolkit project** to find the repo, then `gh issue list`:

```text

No open issues. Let's create one: "Add --greeting flag to customize the greeting".

```

### Plan the feature

```text

Delegate to the planner subagent for this feature.

```

The **planner** (from workstation) produces a plan using the project's conventions (from the harness pack).

### Implement

```text

Implement the plan. Delegate to implementer.

```

The **implementer** subagent:

1. Reads project conventions from the pack
2. Creates branch: `feat/add-greeting-flag`
3. Writes code following Python patterns
4. Commits with Conventional Commits format

### Review

```text

Review the changes. Delegate to code-reviewer.

```

The **code-reviewer** subagent checks:

- Code quality and conventions
- Test coverage
- Security (via security-reviewer if needed)

### Create PR

```text

Push and create a PR. Use github-cli-workflow.

```

The **github-cli-workflow** skill creates a well-formatted PR with:

- Conventional Commits title
- What/Why/Changes/Testing sections
- Link to the issue

---

## Part 4: Automate with Loops (30 min)

Now that manual workflow works, automate recurring tasks.

### Create a daily triage loop

```bash

cd ~/.ai-workspace
agent-toolkit loop init daily-triage --template daily-triage --tier 1

```

Edit `loops/daily-triage/LOOP.md` to point at hello-stack:

```yaml

request: |
  Scan hello-stack for open issues. Write a report.

```

Run it:

```bash

agent-toolkit loop run daily-triage

```

```text

[L1 - OBSERVE ONLY]
Issues found: 1 (ACME-456 — in progress)
Report saved: loops/daily-triage/report.md

```

### Schedule it

```bash

agent-toolkit loop schedule daily-triage

```

```text

Next run: tomorrow 09:00

```

---

## Part 5: Cross-Session Memory (15 min)

### Session 1: Save learnings

```bash

agent-toolkit memory add --type learning "hello-stack uses argparse with ArgumentDefaultsHelpFormatter"
agent-toolkit memory add --type process "hello-stack workflow: planner → implementer → code-reviewer → github-cli-workflow"
agent-toolkit memory add --type todo "Add CI workflow for hello-stack tests"

```

### Session 2: AI remembers

```bash

cd ~/.ai-workspace
agent-toolkit memory inject
claude

```

```text

Previous session learnings:

- hello-stack uses argparse with ArgumentDefaultsHelpFormatter
- hello-stack workflow: planner → implementer → code-reviewer → github-cli-workflow
- Pending: Add CI workflow for hello-stack tests

What would you like to work on?

```

The AI remembers everything from yesterday. No repetition needed.

---

## What You Built

```text

dotfiles (L1)                     agent-toolkit (L1.5)          agentic-harness (L3)         hello-stack (App)
(Infrastructure)                  (Capability)                  (Workspace)                  (Application)
┌─────────────────────┐          ┌─────────────────────┐       ┌─────────────────────┐      ┌──────────────────┐
│ dotfiles / shell     │          │ 52 skills            │       │ knowledge/           │      │ AGENTS.md        │
│ Herdr / tmux         │          │ 13 sub-agents        │───────│ packs/hello-stack    │──────│ hello.py         │
│ machine provisioning │          │ 6 MCP templates      │  CLIs │ personas/            │  ctx │ tests/           │
└─────────────────────┘          │ loop/memory/project  │       │ loops/daily-triage   │      │ .github/         │
                                 └─────────────────────┘       └─────────────────────┘      └──────────────────┘
```

### Layer interaction

| Action | Capability (Toolkit) | Workspace (Harness) | Application |
|--------|------------|------------|------------|
| Plan feature | planner subagent | Pack conventions | AGENTS.md routing |
| Implement | implementer subagent | Knowledge patterns | Source code |
| Review | code-reviewer subagent | Persona guardrails | PR diff |
| Create PR | github-cli-workflow | Pack config (repo URL) | Branch + commits |
| Daily triage | jira-assistant skill | Loop scheduler | Issues |
| Next session | (skills persist) | Memory injection | Current task |

---

## Related

- [Day in the Life](DAY_IN_THE_LIFE.md) — workstation-only workflow walkthrough
- [Your First PR](https://github.com/ulises-jeremias/agentic-harness/blob/main/docs/tutorials/FIRST_PR.md) — harness-specific first PR
- [Loop Creation Workshop](https://github.com/ulises-jeremias/agentic-harness/blob/main/docs/tutorials/LOOP_WORKSHOP/README.md) — build autonomous loops
- [Multi-Client Setup](https://github.com/ulises-jeremias/agentic-harness/blob/main/docs/tutorials/MULTI_CLIENT_SETUP.md) — manage multiple clients
