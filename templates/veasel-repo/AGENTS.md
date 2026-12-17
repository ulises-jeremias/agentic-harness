# AGENTS.md

Repository-level instructions for coding agents (Veasel Code, Claude Code, Codex, OpenCode, Cursor, Gemini CLI).

## Project Overview

- **Repository**: `<owner>/<repo>`
- **Primary language / runtime**: `<fill in>`
- **Package manager / build tool**: `<fill in>`

## Verification Commands

Run these before opening or updating a pull request:

```bash
# Build
<build-command>

# Test
<test-command>

# Lint / format
<lint-command>
```

## Working Rules

- Read existing code and tests before proposing structural changes.
- Keep diffs focused on the requested task; avoid unrelated refactors.
- Prefer isolated Git worktrees (managed automatically by Veasel via `.veasel/project.json`).
- Check `.veasel/memory.md` (if present) for repo-specific gotchas before asking repeated questions.
- Write commit messages, pull request descriptions, and code comments in English.
