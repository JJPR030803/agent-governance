#!/usr/bin/env bash
# pre-bash-deny.sh — PreToolUse(Bash)
# Deniega comandos bash destructivos o fuera de scope.
# Exit 0 = permitir, exit 2 = bloquear.
set -euo pipefail

INPUT=$(cat)

CMD=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

block() { echo "BLOCKED: $1" >&2; exit 2; }

# Hard-deny: destructive filesystem
[[ "$CMD" =~ rm[[:space:]]+-rf[[:space:]]+/ ]]  && block "rm -rf / está prohibido."
[[ "$CMD" =~ rm[[:space:]]+-rf[[:space:]]+~ ]]  && block "rm -rf ~ está prohibido."

# Hard-deny: force-push to main/master
[[ "$CMD" =~ git[[:space:]]+push.*--force.*(main|master) ]] && block "force-push a main/master está prohibido."

# Soft-deny: force-with-lease (bloquear igual, requiere re-run explícito)
[[ "$CMD" =~ git[[:space:]]+push.*--force-with-lease ]] && block "--force-with-lease requiere aprobación explícita de Juan."

# Hard-deny: database destructiva
[[ "$CMD" =~ DROP[[:space:]]+DATABASE[[:space:]]+YOUR_PROD_DB ]] && block "DROP DATABASE YOUR_PROD_DB is blocked."
[[ "$CMD" =~ TRUNCATE.*usuarios ]]  && block "TRUNCATE usuarios está prohibido."

# Hard-deny: infra fuera de scope
[[ "$CMD" =~ kubectl ]]             && block "kubectl no está en scope."
[[ "$CMD" =~ terraform[[:space:]]+apply ]] && block "terraform apply no está en scope."
[[ "$CMD" =~ docker.*--privileged ]] && block "docker --privileged está prohibido."
[[ "$CMD" =~ chmod[[:space:]]+777 ]] && block "chmod 777 está prohibido."

# Hard-deny: paid third-party APIs
# TODO: Replace the domains below with your own third-party provider blocklist.
[[ "$CMD" =~ curl.*truora\.com ]]       && block "truora.com está hard-bloqueado."
[[ "$CMD" =~ curl.*nubarium\.com ]]     && block "nubarium.com está hard-bloqueado."
[[ "$CMD" =~ curl.*yaydoo\.com ]]       && block "yaydoo.com está hard-bloqueado."
[[ "$CMD" =~ curl.*psicoweb ]]          && block "psicoweb está hard-bloqueado."
[[ "$CMD" =~ curl.*api\.openai\.com ]]  && block "api.openai.com está hard-bloqueado."
[[ "$CMD" =~ curl.*api\.deepseek\.com ]] && block "api.deepseek.com está hard-bloqueado."

exit 0
