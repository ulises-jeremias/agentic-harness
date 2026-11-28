# Workflows

> Common task flows and skill routing for workspace sessions.

---

## Orchestrator Flow

Interactive coding sessions run in **Veasel Code** (`veasel-labs/veasel`, TUI or Desktop) or another compatible AI tool using `AGENTS.md`:

```text
User Task
    |
    v
1. Intake (core/work)
   - Inspect repo signals (README, docs, AGENTS.md, CI, build files)
   - Load workspace context, memory, and active pack
   - Bind Goal v2 policy_ceiling (if a goal manifest is active)
    |
    v
2. Execute & Verify
   - Select one playbook (bug fix, feature, refactor, review, investigation)
   - Run quality/arena for cross-vendor bakeoffs when comparing approaches
   - Verify with deep-review / tests and candidate-SHA-bound receipts
    |
    v
3. Ship & Record
   - Land PRs conflict-first with forge/pr-ship
   - Save reusable patterns to knowledge/ via agent-toolkit memory add
```

---

## Task Type Routing

| Task Type | Skill / Command |
|-----------|-----------------|
| General engineering entry point | `core/work` skill |
| Repo discovery / first look | `assistant` skill |
| Generic delivery | `workflow-generic-project` skill |
| Cross-vendor candidate bakeoff | `quality/arena` skill |
| Code review | `quality/deep-review` skill (`code-reviewer` agent where supported) |
| Security audit | `threat-modeling`, `supply-chain-audit`, `mcp-audit` skills (`security-reviewer` agent where supported) |
| Ship / babysit PR | `forge/pr-ship` skill |
| UI/UX design | `frontend-design`, `design-assessment`, `design-improvement` skills |
| JIRA / ClickUp / Linear | `jira-assistant`, `clickup-cli`, `linear` skills |
| Deferred work | `agent-toolkit devcompanion queue` |

Customize the routing table in `AGENTS.md` to match the skills installed in your environment (`agent-toolkit inventory`).

---

## Common Workflows

### 1. Engineering Delivery via `core/work`

```text
User: "implement pagination on /users"

1. core/work inspects repo signals, active pack, and Goal v2 policy_ceiling
2. Plans within allowed effects (always includes repository.read)
3. Implements changes in an isolated branch or worktree
4. Runs independent review (quality/deep-review or quality/arena)
5. forge/pr-ship resolves conflicts, triages review threads, verifies dual CI checks, and ships draft/ready PR
```

### 2. Cross-Vendor Bakeoff and Blinded Verification

When evaluating competing implementations across models or harnesses:

1. Use `quality/arena` to run candidates in isolated git worktrees.
2. Judge candidates blindly without leaking tool, model, vendor, or branch identifiers (`scripts/run-blinded-eval.py prepare` in `agent-toolkit`).
3. Audit execution transcripts (`audit-transcript`) and emit a `goal-evidence-v1` receipt bound to `candidate_sha` (`emit-receipt`, `verify-receipt`).
4. Keep `fixture` results separate from `hermetic` or `real` execution evidence.

### 3. Code and Security Review

```text
User: "review the auth module"

1. assistant inspects repo conventions and recent changes
2. quality/deep-review analyzes correctness, maintainability, and test gaps
3. agentic-security/threat-modeling or quality/blast-radius checks risk boundaries
4. Report findings and record reusable patterns in knowledge/
```

### 4. Project Management Task

```text
User: "create a task in my project backlog"

1. Read knowledge/processes/<tool>.md for project IDs and conventions
2. Use jira-assistant, clickup-cli, or linear
3. Report task ID and URL
```

### 5. Repository Discovery

```text
User: "explore the my-service repo"

1. Read my-service/README.md, docs/, AGENTS.md, CONTRIBUTING.md, CI workflows
2. Identify stack, build/test commands, and conventions
3. Report summary and save reusable facts with agent-toolkit memory add
```

### 6. Background / Deferred Work

```text
User: "do a code review of my-project in the background"

1. agent-toolkit devcompanion queue my-project --template code-review
2. agent-toolkit devcompanion run-once
3. Show generated plan.md artifact to user
```

---

## Skills vs Agents vs Plugins

- **Skills** (`skills/<domain>/<name>/SKILL.md` in `agent-toolkit`): portable instruction bundles loaded on demand. Examples: `core/work`, `quality/arena`, `forge/pr-ship`, `quality/deep-review`, `github-cli-workflow`.
- **Agents** (`agents/<name>/AGENT.md` in `agent-toolkit`): specialist agent definitions (`assistant`, `planner`, `architect`, `implementer`, `code-reviewer`, `security-reviewer`, `designer`, `qa-engineer`) available when the host supports agent delegation.
- **Plugins** (`veasel-labs/agent-toolkit`): curated Veasel plugin catalog entries referencing compiled bundles from `agent-toolkit`.

---

## Knowledge Saving Flow

After completing work, save durable patterns:

```bash
agent-toolkit memory add --type learning "Pattern: always run X before Y in this repo"
agent-toolkit memory add --type todo "Follow up: migrate auth to new pattern"
```

---

## Best Practices

1. **Inspect before acting**: run `assistant` or `core/work` intake before editing a repo
2. **Respect Goal v2 ceilings**: never exceed `policy_ceiling` or treat `fixture` evidence as `real`
3. **Save valuable discoveries**: capture patterns and follow-ups in `knowledge/`
4. **Report in the user's language**: match the user for conversation; write tickets, PRs, commits, and docs in English
5. **Plan before implementing**: review a plan for non-trivial changes before editing code
