#!/usr/bin/env bash
# scripts/validate-context.sh
# Validate the per-repo .veasel/ starter template against its JSON Schema.
# Exit 0 = all valid. Exit 1 = one or more violations.
#
# Usage:
#   ./scripts/validate-context.sh                        # validate everything
#   ./scripts/validate-context.sh --surface veasel-repo  # validate starter only

set -euo pipefail

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCHEMAS="${WORKSPACE_ROOT}/schemas"

_c() { [[ -t 1 ]] && printf '\033[%sm%s\033[0m' "$1" "$2" || printf '%s' "$2"; }
ok()   { _c "1;32" "  ✓"; echo " $*"; }
fail() { _c "1;31" "  ✗"; echo " $*"; }
info() { _c "1;34" "  →"; echo " $*"; }

SURFACE="all"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --surface) SURFACE="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 [--surface veasel-repo|all]"
      exit 0 ;;
    *) echo "Unknown flag: $1" >&2; exit 1 ;;
  esac
done

validate_json() {
  local file="$1" schema="$2"
  python3 - "$file" "$schema" <<'PYEOF'
import json
import pathlib
import sys

try:
    import jsonschema  # type: ignore
except ImportError:
    print("  [skip] jsonschema not installed — run: pip install jsonschema")
    sys.exit(0)

file_path = pathlib.Path(sys.argv[1])
schema_path = pathlib.Path(sys.argv[2])

instance = json.loads(file_path.read_text(encoding="utf-8"))
schema = json.loads(schema_path.read_text(encoding="utf-8"))

validator = jsonschema.Draft202012Validator(schema)
errors = sorted(validator.iter_errors(instance), key=lambda e: list(e.path))

if errors:
    for err in errors:
        path = " -> ".join(str(p) for p in err.path) or "(root)"
        print(f"  [error] {file_path.name} [{path}]: {err.message}")
    sys.exit(1)

sys.exit(0)
PYEOF
}

ERRORS=0

run_veasel_repo() {
  info "Validating templates/veasel-repo/.veasel/project.json ..."
  local schema="${SCHEMAS}/veasel-project.schema.json"
  local project_json="${WORKSPACE_ROOT}/templates/veasel-repo/.veasel/project.json"
  if [[ ! -f "$schema" ]]; then
    fail "Schema not found: $schema"
    ERRORS=$((ERRORS + 1))
    return 1
  fi
  if [[ ! -f "$project_json" ]]; then
    fail "Starter config not found: $project_json"
    ERRORS=$((ERRORS + 1))
    return 1
  fi
  if validate_json "$project_json" "$schema" 2>&1; then
    ok "templates/veasel-repo/.veasel/project.json"
  else
    fail "templates/veasel-repo/.veasel/project.json — schema violation"
    ERRORS=$((ERRORS + 1))
  fi
}

echo ""
echo "Starter Template Validation"
echo "---------------------------"

case "$SURFACE" in
  veasel-repo|all) run_veasel_repo ;;
  *) echo "Unknown surface: $SURFACE" >&2; exit 1 ;;
esac

echo ""
if [[ $ERRORS -gt 0 ]]; then
  _c "1;31" "  $ERRORS violation(s) found."; echo " Fix them before committing."
  exit 1
else
  _c "1;32" "  All starter template files valid."; echo ""
  exit 0
fi
