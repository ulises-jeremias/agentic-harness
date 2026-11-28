#!/usr/bin/env bash
# scripts/generate-reference.sh
# Generate docs/REFERENCE.md from --help output of agent-toolkit and bin/* tools.
#
# Usage:
#   bash scripts/generate-reference.sh          # regenerate
#   bash scripts/generate-reference.sh --check  # exit 1 if stale

set -euo pipefail

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${WORKSPACE_ROOT}/docs/REFERENCE.md"

CHECK=false
[[ "${1:-}" == "--check" ]] && CHECK=true

sanitize_paths() {
  sed -e "s|${WORKSPACE_ROOT}|~|g" -e "s|${HOME}|~|g"
}

generate() {
  echo "# CLI Reference"
  echo ""
  echo "> Auto-generated from \`agent-toolkit\` and \`bin/*\` \`--help\` output."
  echo "> Run \`bash scripts/generate-reference.sh\` to regenerate."
  echo ""
  echo "---"

  # agent-toolkit subcommands — primary source for CLI reference
  for cmd in memory devcompanion project workspace loop goal; do
    echo ""
    echo "## \`agent-toolkit ${cmd}\`"
    echo ""
    echo '```text'
    if command -v agent-toolkit >/dev/null 2>&1; then
      {
        agent-toolkit "${cmd}" --help 2>/dev/null \
          || agent-toolkit "${cmd}" help 2>/dev/null \
          || echo "(no --help output available)"
      } | sanitize_paths
    else
      echo "(agent-toolkit not installed — install via Homebrew, AUR agent-toolkit-bin, or uv tool install 'agent-toolkit-cli>=1.11.0')"
    fi
    echo '```'
    # workspace context is the snapshot subcommand invoked by bin/workspace-context
    if [[ "${cmd}" == "workspace" ]]; then
      echo ""
      echo "## \`agent-toolkit workspace context\`"
      echo ""
      echo '```text'
      if command -v agent-toolkit >/dev/null 2>&1; then
        {
          agent-toolkit workspace context --help 2>/dev/null \
            || agent-toolkit workspace context help 2>/dev/null \
            || echo "(no --help output available)"
        } | sanitize_paths
      else
        echo "(agent-toolkit not installed — install via Homebrew, AUR agent-toolkit-bin, or uv tool install 'agent-toolkit-cli>=1.11.0')"
      fi
      echo '```'
      continue
    fi
  done

  for bin_file in "${WORKSPACE_ROOT}/bin/"*; do
    [[ -f "${bin_file}" ]] || continue
    name=$(basename "${bin_file}")
    echo ""
    echo "## \`${name}\`"
    echo ""
    echo '```text'
    # Try --help first, then help subcommand
    {
      python3 "${bin_file}" --help 2>/dev/null \
        || python3 "${bin_file}" help 2>/dev/null \
        || bash "${bin_file}" --help 2>/dev/null \
        || bash "${bin_file}" help 2>/dev/null \
        || echo "(no --help output available)"
    } | sanitize_paths
    echo '```'
  done
}

if [[ "${CHECK}" == "true" ]]; then
  current=$(generate 2>/dev/null)
  if [[ -f "${OUT}" && "$(cat "${OUT}")" == "${current}" ]]; then
    echo "  ✓ docs/REFERENCE.md is up to date"
    exit 0
  fi
  echo "  ✗ docs/REFERENCE.md is stale. Run: bash scripts/generate-reference.sh" >&2
  exit 1
fi

generate > "${OUT}" 2>/dev/null
echo "  ✓ Written docs/REFERENCE.md"
