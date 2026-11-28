# CLI Reference

> Auto-generated from `agent-toolkit` and `bin/*` `--help` output.
> Run `bash scripts/generate-reference.sh` to regenerate.

---

## `agent-toolkit memory`

```text
memory — Persistent knowledge base management.

Usage:
    agent-toolkit memory <subcommand> [args]

Subcommands:
    add --type <type> [--title TITLE] [--workspace PATH] "content"
                       Add a learning, process, or todo entry
    search "query"     Case-insensitive search across all knowledge files
    inject             Output full knowledge base for AI session injection
    review [--fix] [--stale-after N]
                       Detect duplicates, stale/orphan refs, and contradictions
    todo [--done]       List unchecked todos (--done includes completed)

Types for add:
    learning   Factual session learning (knowledge/learnings/general.md)
    process    How-to procedure (knowledge/processes/<topic>.md)
    todo       Follow-up item (knowledge/todos/pending.md)

Options:
    --workspace PATH   Override workspace root
    --json             Structured CommandResult JSON
    --help             Show this help message
```

## `agent-toolkit devcompanion`

```text
agent-toolkit devcompanion — background job queue for AI Workspace

Usage:
  agent-toolkit devcompanion queue <project> [options]   Queue a job
  agent-toolkit devcompanion run-once [--no-llm]         Run oldest pending job
  agent-toolkit devcompanion status                      Show all jobs
  agent-toolkit devcompanion done <job-id>               Mark a job as done
  agent-toolkit devcompanion sync-todos                  Sync todos from plan.md files
  agent-toolkit devcompanion llm-status                  Report LLM allowlist/provider

Queue options:
  --template NAME    Job template from templates/jobs/ directory
  --request "..."    Custom request string (required if no --template)
  --id ID            Custom job ID (default: <project>-<timestamp>)

Workspace detection:
  AGENT_TOOLKIT_WORKSPACE env var, or walk up from CWD looking for .devcompanion/

Queue mode:
  workspace (.json files)
  HARNESS_RUNNER_DIR or HARNESS_DC_HOME or HARNESS_DIR → harness queue under ~/.local/share/agentic-harness/dev-companion

Queue location:
  ~/.devcompanion/queue

Runs location:
  ~/.devcompanion/runs

Examples:
  agent-toolkit devcompanion queue my-api --template code-review
  agent-toolkit devcompanion queue my-api --request "add pagination to GET /users"
  agent-toolkit devcompanion run-once
  agent-toolkit devcompanion run-once --no-llm
  agent-toolkit devcompanion status
  agent-toolkit devcompanion done my-api-20260804-120000
  agent-toolkit devcompanion sync-todos
  agent-toolkit devcompanion llm-status

Alias:
  agent-toolkit dc <subcommand>
```

## `agent-toolkit project`

```text
project — Project clone and symlink management.

Usage:
    agent-toolkit project <subcommand> [args]

Subcommands:
    init [--workspace PATH]               Create repos/ and projects/ scaffolding
    clone owner/repo [--ssh] [--workspace PATH]   Clone a GitHub repo and create a symlink
    list [--workspace PATH]               List all symlinked projects
    add <path> [--workspace PATH]         Symlink an already-cloned repo
    remove <name> [--workspace PATH]      Remove symlink (keeps the actual repo)
    scan [--workspace PATH]               Check project/repo consistency

Structure:
    <workspace>/repos/github.com/<owner>/<repo>/   (gitignored)
    <workspace>/projects/<repo> -> ../repos/...    (gitignored)

Options:
    --help    Show this help message
```

## `agent-toolkit workspace`

```text
workspace — AI workspace scaffolding, session context, and persona management.

Usage:
    agent-toolkit workspace <subcommand> [args]

Subcommands:
    init [--dir PATH] [--name NAME]        Scaffold a new harness workspace
    context [--workspace PATH]             Output a session state snapshot
    sync [--workspace PATH]                Sync loop escalations into todos
    use-persona <name>                     Activate a work mode persona
    handoff <name>                         Transition to another persona (validates rules)
    history [count]                        Show recent persona transitions
    personas                               List available personas
    load <pack.yaml>                       Load a context pack
    load --profile <name>                  Load a composable profile (pack + persona)
    profiles                               List available profiles
    validate [surface]                     Validate workspace schema integrity
    budget [--pack NAME] [--profile NAME]  Analyze context footprint
    budget --json [--pack NAME] [--profile NAME]  Machine-readable output

Options:
    --help    Show this help message
```

## `agent-toolkit workspace context`

```text
workspace — AI workspace scaffolding, session context, and persona management.

Usage:
    agent-toolkit workspace <subcommand> [args]

Subcommands:
    init [--dir PATH] [--name NAME]        Scaffold a new harness workspace
    context [--workspace PATH]             Output a session state snapshot
    sync [--workspace PATH]                Sync loop escalations into todos
    use-persona <name>                     Activate a work mode persona
    handoff <name>                         Transition to another persona (validates rules)
    history [count]                        Show recent persona transitions
    personas                               List available personas
    load <pack.yaml>                       Load a context pack
    load --profile <name>                  Load a composable profile (pack + persona)
    profiles                               List available profiles
    validate [surface]                     Validate workspace schema integrity
    budget [--pack NAME] [--profile NAME]  Analyze context footprint
    budget --json [--pack NAME] [--profile NAME]  Machine-readable output

Options:
    --help    Show this help message
```

## `agent-toolkit loop`

```text
loop — Loop engineering CLI (REDESIGN: process-per-run supervisor, ADR-020).

Usage:
    agent-toolkit loop init <pattern> [--name NAME]
    agent-toolkit loop run <loop> [--force] [--runner NAME] [--model MODEL] [--no-llm] [--quiet] [--pack PATH]
    agent-toolkit loop list
    agent-toolkit loop status [loop]
    agent-toolkit loop audit [loop]
    agent-toolkit loop cost <loop>
    agent-toolkit loop schedule <loop> [--dry-run] [--cron EXPR] [--platform PLATFORM] [--list] [--remove] [--runner NAME] [--no-llm]
    agent-toolkit loop sync [--platform PLATFORM] [--dry-run]
    agent-toolkit loop templates
    agent-toolkit loop help

loop run options:
    --force       Bypass max_runs_per_day only (not wall/token budgets)
    --quiet       Suppress live runner output
    --pack PATH   Apply loop overrides from pack YAML
    --workspace PATH  Workspace root override
    --runner NAME auto|skeleton|claude|opencode|codex|cursor|copilot|muse|pi (LLM runners need the CLI on PATH; cursor probes cursor-agent→agent→cursor; cursor-agent, github-copilot, openai-codex, muse-code are aliases; unknown or missing runners fail closed to skeleton; AGENT_TOOLKIT_LOOP_RUNNER also works)
    --model MODEL model passed to the runner (AGENT_TOOLKIT_LOOP_MODEL also works)
    --no-llm      Alias for --runner skeleton (no network)
    --platform PLATFORM  Schedule platform: local (default, systemd/launchd) | github-actions
    --json        Structured CommandResult JSON

Concurrency: one OS process per iteration via ProcessService; no Python threads / no `go` workers.
Schedule: systemd/launchd on Unix (local); GitHub Actions via --platform github-actions; not supported on Windows for local.
```

## `agent-toolkit goal`

```text
Portable goal v1

Usage: agent-toolkit goal (validate|export|plan) <goal.yaml>
       agent-toolkit goal recipes

All commands are offline. Export emits the full JSON manifest accepted by Veasel. This contract does not execute tasks or create external effects. See docs/GOALS.md.```

## `workspace-context`

```text
workspace — AI workspace scaffolding, session context, and persona management.

Usage:
    agent-toolkit workspace <subcommand> [args]

Subcommands:
    init [--dir PATH] [--name NAME]        Scaffold a new harness workspace
    context [--workspace PATH]             Output a session state snapshot
    sync [--workspace PATH]                Sync loop escalations into todos
    use-persona <name>                     Activate a work mode persona
    handoff <name>                         Transition to another persona (validates rules)
    history [count]                        Show recent persona transitions
    personas                               List available personas
    load <pack.yaml>                       Load a context pack
    load --profile <name>                  Load a composable profile (pack + persona)
    profiles                               List available profiles
    validate [surface]                     Validate workspace schema integrity
    budget [--pack NAME] [--profile NAME]  Analyze context footprint
    budget --json [--pack NAME] [--profile NAME]  Machine-readable output

Options:
    --help    Show this help message
```
