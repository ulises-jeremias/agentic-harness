# Veasel Repo Starter Template

Copy this directory's contents into the root of any Git repository to bootstrap
repo-local instructions and worktree hooks for [Veasel](https://github.com/veasel-labs/veasel).

## Included Files

| File | Purpose |
| --- | --- |
| `AGENTS.md` | Repo-local agent instructions, build/test commands, and working rules |
| `.veasel/project.json` | Optional worktree `setup` commands and `copy_files` list read by Veasel on worktree creation |
| `.veasel/memory.md` | Optional, human-curated per-repo memory convention |

## Quick Start

```bash
cp -r templates/veasel-repo/AGENTS.md templates/veasel-repo/.veasel /path/to/your-repo/
```

Then edit `AGENTS.md` with your repository's build/test commands and customize
`.veasel/project.json` if your worktrees need setup commands or copied local files
such as `.env.local`.
