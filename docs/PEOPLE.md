# People — offline collaborator declarations

> **Legacy Desktop retirement notice:** Agent Toolkit's former Electron Desktop
> (`apps/desktop/`) is retired from active product development.
> [Veasel Code](https://github.com/veasel-labs/veasel) owns the canonical local V
> runtime for TUI (SolidJS + OpenTUI) and Desktop (Focus, optional World, Library).
> Veasel does not currently implement People CRUD, local Person PTYs, or
> automatic import of `people/` records. See Agent Toolkit's
> [People compatibility guide](https://github.com/ulises-jeremias/agent-toolkit/blob/main/docs/PEOPLE.md)
> and [legacy Desktop migration map](https://github.com/ulises-jeremias/agent-toolkit/blob/main/docs/LEGACY_DESKTOP_MIGRATION.md).

This reference workspace mirrors Agent Toolkit's People contracts and provides
fictional examples. It does not implement a runtime.

The active `people/` roster stays empty until a human configures collaborators.
Example declarations under `templates/people/` are validated offline, are not
configured People, and never imply live runtime activity.

## Identity model

| Concept | Canonical location | Meaning |
|---|---|---|
| Agent definition | Toolkit `agents/<name>/AGENT.md` | Reusable behavior and capability template |
| Person | Workspace `people/<id>.json` | Durable collaborator declaration and appearance |
| Former session record | Workspace `.agent-toolkit/sessions/<id>.json` | Historical local PTY lifecycle evidence from retired Desktop builds |
| Workspace persona | Workspace `personas/*.md` | Constraints for a work mode, not a person or agent definition |

A configured or archived Person is data on disk, not a running worker. Never
infer live session presence or runtime activity from a declaration file.

## Data and validation

People declarations use `agent-toolkit/person@1`; optional role preferences
use `agent-toolkit/people-bindings@1`. Both `schemas/person.schema.json`
(including optional `notes`) and `schemas/people-bindings.schema.json`, together
with `scripts/validate-people.py`, are mirrored from `agent-toolkit`. The lock
file `schemas/people-contracts.lock.json` records source paths and SHA-256
digests. Update mirrors from `agent-toolkit` and verify the lock before editing;
do not hand-edit mirrored contracts.

Validate the examples and active roster offline:

```bash
python3 scripts/validate-people.py --workspace .
```

The validator rejects symlinked declarations, invalid or duplicate IDs,
duplicate keys, non-finite numeric values, oversized files, unknown fields, and
tampered schema mirrors. It prints static diagnostics without echoing
declaration contents. Templates are checked without being counted as active
People.

## Import boundary

The `munder-difflin/hire@1` mapping is a one-way, review-required
interoperability contract. Imported fields remain inert data. Importing never
spawns a session, installs arbitrary code, enables MCP, or establishes live
sync. Munder's registry is not an Agent Toolkit or Veasel runtime source of
truth.

## Migration boundary

- Preserve existing `people/`, `people/bindings.yaml`, and
  `.agent-toolkit/sessions/` files when retiring an older Toolkit Desktop
  installation; do not delete them blindly.
- Veasel Code does not automatically import People records or historical
  `PersonSession` files, and does not share old Electron `userData`.
- Do not copy old MCP credentials or session metadata into Veasel by hand.
- Any future importer must preview mappings, preserve originals, back up its
  destination, keep secrets out of logs, and be tested on a copy.
