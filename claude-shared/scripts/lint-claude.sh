#!/usr/bin/env bash
# lint-claude.sh — Linter de drift de permisos.
# Verifica que ningún repo elimine deny rules del settings.json canónico.
# Exit 0 = PASS, exit 1 = FAIL.
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
SHARED="$REPO_ROOT/.claude-shared"
MONOREPO_DIR="$(dirname "$REPO_ROOT")"
FAIL=0

pass() { echo "  PASS  $1"; }
fail() { echo "  FAIL  $1" >&2; FAIL=1; }
warn() { echo "  WARN  $1"; }

echo "=== lint-claude.sh ==="

# A — Hooks ejecutables
echo ""
echo "A. Hook executability"
for HOOK in "$SHARED/hooks"/*.sh; do
  NAME=$(basename "$HOOK")
  if [[ -x "$HOOK" ]]; then
    pass "$NAME es ejecutable"
  else
    fail "$NAME NO es ejecutable (fix: chmod +x $HOOK)"
  fi
done

# Extraer deny rules canónicas
CANONICAL_DENIES=$(python3 -c "
import json
with open('$SHARED/settings.json') as f:
    d = json.load(f)
for rule in d.get('permissions', {}).get('deny', []):
    print(rule)
" 2>/dev/null || true)

# B — Drift por repo
echo ""
echo "B. Drift de permisos por repo"
while IFS= read -r REPO || [[ -n "$REPO" ]]; do
  [[ "$REPO" =~ ^# ]] && continue
  [[ -z "$REPO" ]] && continue

  if [[ "$REPO" == "qa-labs" ]]; then
    SETTINGS="$REPO_ROOT/.claude/settings.json"
  else
    SETTINGS="$MONOREPO_DIR/$REPO/.claude/settings.json"
  fi

  if [[ ! -f "$SETTINGS" ]]; then
    fail "$REPO: sin .claude/settings.json (ejecuta make sync-claude)"
    continue
  fi

  REMOVED=$(python3 -c "
import json
canonical = set('''$CANONICAL_DENIES'''.strip().splitlines())
# qa-labs is the canonical source repo: Edit(**)/Write(**) intentionally absent
# from its overlay — source protection is handled by pre-edit-protect.sh hook
# to allow arm-mode overrides to function correctly.
if '$REPO' == 'qa-labs':
    canonical.discard('Edit(**)')
    canonical.discard('Write(**)')
with open('$SETTINGS') as f:
    d = json.load(f)
repo_deny = set(d.get('permissions', {}).get('deny', []))
removed = canonical - repo_deny
for r in sorted(removed):
    print(r)
" 2>/dev/null || true)

  if [[ -n "$REMOVED" ]]; then
    fail "$REPO elimina deny rules: $(echo "$REMOVED" | tr '\n' ' ')"
  else
    pass "$REPO: deny rules intactas"
  fi
done < "$SHARED/repos.txt"

# D — Skills con frontmatter obligatorio
echo ""
echo "D. Frontmatter de skills"
while IFS= read -r SKILL || [[ -n "$SKILL" ]]; do
  [[ -z "$SKILL" ]] && continue
  NAME=$(basename "$(dirname "$SKILL")")
  if ! head -1 "$SKILL" | grep -q '^---$'; then
    fail "$NAME: sin frontmatter YAML"
    continue
  fi
  BLOCK=$(awk '
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    fm { print }
  ' "$SKILL")
  if [[ -z "$BLOCK" ]]; then
    fail "$NAME: frontmatter vacío"
    continue
  fi
  if ! echo "$BLOCK" | grep -q '^version:'; then
    fail "$NAME: falta version:"
  fi
  if ! echo "$BLOCK" | grep -q '^applies-to:'; then
    fail "$NAME: falta applies-to:"
  fi
  if ! echo "$BLOCK" | grep -q '^fail-closed:'; then
    fail "$NAME: falta fail-closed:"
  fi
  if echo "$BLOCK" | grep -q '^version:' && \
     echo "$BLOCK" | grep -q '^applies-to:' && \
     echo "$BLOCK" | grep -q '^fail-closed:'; then
    pass "$NAME: frontmatter completo"
  fi
done < <(find "$SHARED/skills" -mindepth 2 -maxdepth 2 -name SKILL.md | sort)

# E — Contratos obligatorios de routing
echo ""
echo "E. Contratos /claude-shared"
if [[ -f "$SHARED/commands/claude-shared.md" ]]; then
  pass "commands/claude-shared.md presente"
else
  fail "falta commands/claude-shared.md"
fi

if [[ -f "$SHARED/skills/claude-shared-governance/SKILL.md" ]]; then
  pass "skills/claude-shared-governance/SKILL.md presente"
else
  fail "falta skills/claude-shared-governance/SKILL.md"
fi

if [[ -f "$SHARED/skills/INDEX.md" ]] && \
   rg -q "claude-shared-governance" "$SHARED/skills/INDEX.md"; then
  pass "skills/INDEX.md referencia claude-shared-governance"
else
  fail "skills/INDEX.md no referencia claude-shared-governance"
fi

# C — TODO(juan): referenciados en BOOTSTRAP.md
echo ""
echo "C. Cobertura de TODO(juan): en BOOTSTRAP.md"
POLICY_TODOS=$(grep -rn "TODO(juan):" "$SHARED/policies/" 2>/dev/null | wc -l | tr -d ' ')
BOOTSTRAP_REFS=$(grep -c "TODO(juan):" "$REPO_ROOT/BOOTSTRAP.md" 2>/dev/null || echo 0)
if [[ "$BOOTSTRAP_REFS" -gt 0 ]]; then
  pass "BOOTSTRAP.md referencia TODO(juan): ($POLICY_TODOS en políticas, $BOOTSTRAP_REFS en BOOTSTRAP)"
else
  fail "BOOTSTRAP.md no referencia TODO(juan):"
fi

echo ""
if [[ "$FAIL" -eq 0 ]]; then
  echo "RESULT: PASS"
  exit 0
else
  echo "RESULT: FAIL — ver errores arriba"
  exit 1
fi
