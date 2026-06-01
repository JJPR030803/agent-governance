#!/usr/bin/env bash
# pre-arm-todo-check.sh — Precondición para /pentest-arm y /pii-audit
# Falla si pentest-scope.md o pii-handling.md tienen TODO(juan): abiertos.
# Exit 0 = pasar, exit 2 = bloquear.
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
PENTEST_SCOPE="$REPO_ROOT/.claude-shared/policies/pentest-scope.md"
PII_HANDLING="$REPO_ROOT/.claude-shared/policies/pii-handling.md"

TODOS=$(grep -nE "^TODO\(juan\):" "$PENTEST_SCOPE" "$PII_HANDLING" 2>/dev/null || true)

if [[ -n "$TODOS" ]]; then
  echo "BLOCKED: Se encontraron TODO(juan): sin cerrar. Completa estos items antes de usar /pentest-arm o /pii-audit:" >&2
  echo "" >&2
  echo "$TODOS" >&2
  echo "" >&2
  echo "Ver BOOTSTRAP.md Step 4 para instrucciones." >&2
  exit 2
fi

exit 0
