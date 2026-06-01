#!/usr/bin/env bash
# pre-bash-network-scope.sh — PreToolUse(Bash)
# Limita tráfico de red a hosts permitidos según arm mode activo.
# Exit 0 = permitir, exit 2 = bloquear.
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

block() { echo "BLOCKED: $1" >&2; exit 2; }

# Solo revisar comandos de red
if ! echo "$CMD" | grep -qE '(curl|wget|k6|nmap|masscan|sqlmap|nikto|httpie|http[[:space:]])'; then
  exit 0
fi

# Hard-bloqueado siempre (independiente del arm mode)
for BLOCKED in truora\.com nubarium\.com yaydoo\.com psicoweb api\.openai\.com api\.deepseek\.com; do
  echo "$CMD" | grep -qi "$BLOCKED" && block "$BLOCKED está hard-bloqueado en todos los arm modes."
done

# Verificar pentest-arm
PENTEST_MARKER="/tmp/claude-arm-${SESSION_ID}-pentest"
if [[ -f "$PENTEST_MARKER" ]]; then
  REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  SCOPE_FILE="$REPO_ROOT/.claude-shared/policies/pentest-scope.md"
  if grep -q "TODO(juan):" "$SCOPE_FILE" 2>/dev/null; then
    # TODOs abiertos: sólo localhost permitido
    if ! echo "$CMD" | grep -qE '(localhost|127\.0\.0\.1|::1|qa-lab)'; then
      block "pentest-scope.md tiene TODO(juan): sin cerrar. Completa los patrones de dominio antes de apuntar a hosts externos."
    fi
  fi
  exit 0
fi

# Default (sin arm): sólo localhost / qa-lab-net / puertos conocidos del lab
if echo "$CMD" | grep -qE '(localhost|127\.0\.0\.1|0\.0\.0\.0|::1|qa-lab)'; then
  exit 0
fi

# Puertos del qa-lab host (acceso por IP local)
if echo "$CMD" | grep -qE ':(5433|6380|1026|8026|9002|9003|8001|8002|8003)[^0-9]'; then
  exit 0
fi

block "Acceso de red fuera de localhost/qa-lab requiere /pentest-arm activo."
