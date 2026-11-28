#!/usr/bin/env bash
set -euo pipefail
# Swarm v1 compatibility check (no LLM cost).
# Swarm v1 execution (start/init) is retired (feature_frozen) in agent-toolkit v1.51.1+.
# New interactive coding orchestration belongs in Veasel Code (https://github.com/veasel-labs/veasel).

log() { echo "[swarm-compat] $*"; }

if command -v agent-toolkit >/dev/null 2>&1; then
  TOOLKIT_BIN="agent-toolkit"
elif command -v uv >/dev/null 2>&1 && uv run --project /home/ulisesjcf/.ai-workspace/repos/github.com/ulises-jeremias/agent-toolkit agent-toolkit --version >/dev/null 2>&1; then
  TOOLKIT_BIN="uv run --project /home/ulisesjcf/.ai-workspace/repos/github.com/ulises-jeremias/agent-toolkit agent-toolkit"
  log "using toolkit via uv run (dev)"
else
  echo "agent-toolkit not found — install via: brew install agent-toolkit or uv tool install 'agent-toolkit-cli>=1.11.0'" >&2
  exit 1
fi

log "toolkit: $($TOOLKIT_BIN --version 2>&1 || echo ok)"
log "swarm help:"
$TOOLKIT_BIN swarm --help 2>&1 | head -n 20

log "doctor:"
$TOOLKIT_BIN swarm doctor 2>&1 | head -n 20 || true

log "recipes (historical):"
$TOOLKIT_BIN swarm recipes 2>&1 | head -n 20 || true

log "checking retired start guard (expected feature_frozen):"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
git init -q
git config user.email "demo@example.com"
git config user.name "Demo"
echo "# demo" > README.md
git add .
git commit -qm "init"

if START_OUT=$($TOOLKIT_BIN swarm start --recipe pair --runner skeleton "Demo" 2>&1); then
  log "unexpected start success (older agent-toolkit build); cleaning up"
else
  log "start rejected as expected:"
  printf '%s\n' "$START_OUT" | head -n 10
fi

log "done — use Veasel Code (https://github.com/veasel-labs/veasel) for new orchestration"
