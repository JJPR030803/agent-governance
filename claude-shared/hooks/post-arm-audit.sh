#!/usr/bin/env bash
# post-arm-audit.sh — PostToolUse(Bash)
# Registra en qa/audit.log cuando hay un arm mode activo.
# Silencioso si no hay arm mode en la sesión.
# Exit 0 siempre (nunca bloquea).
set -euo pipefail

INPUT=$(cat)

CMD=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

SESSION_ID=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('session_id', 'default'))
" 2>/dev/null || echo "default")

ARM_BASE="/tmp/claude-arm-${SESSION_ID}"

# Detectar arm mode activo
ARM_MODE=""
[[ -f "${ARM_BASE}-ci" ]]      && ARM_MODE="ci-arm"
[[ -f "${ARM_BASE}-pentest" ]] && ARM_MODE="pentest-arm"
[[ -f "${ARM_BASE}-hotfix" ]]  && ARM_MODE="hotfix-arm"

# Solo registrar si hay arm activo
[[ -z "$ARM_MODE" ]] && exit 0

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
LOG_FILE="$REPO_ROOT/qa/audit.log"

mkdir -p "$(dirname "$LOG_FILE")"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
CMD_EXCERPT=$(echo "$CMD" | head -c 300 | tr '\n' ' ')

PREFIX="[$TIMESTAMP]"
[[ "$ARM_MODE" == "hotfix-arm" ]] && PREFIX="[$TIMESTAMP] [HOTFIX-ARM]"

echo "${PREFIX} session=${SESSION_ID} mode=${ARM_MODE} cmd=${CMD_EXCERPT}" >> "$LOG_FILE"

exit 0
