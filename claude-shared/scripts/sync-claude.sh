#!/usr/bin/env bash
# sync-claude.sh — Replica .claude-shared/ a repos hermanos.
# Salta repos MISSING. Ejecuta lint-claude.sh al final; revierte en FAIL.
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
SHARED="$REPO_ROOT/.claude-shared"
MONOREPO_DIR="$(dirname "$REPO_ROOT")"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  DRYRUN $*"
  else
    "$@"
  fi
}

echo "=== sync-claude.sh ==="

# qa-labs usa symlinks en lugar de copias — los subdirs apuntan directamente a .claude-shared/
echo "qa-labs: creando symlinks .claude/{commands,skills,agents,hooks,policies} → .claude-shared/"
for SUBDIR in commands skills agents hooks policies; do
  run_cmd ln -sfn "../.claude-shared/$SUBDIR" "$REPO_ROOT/.claude/$SUBDIR"
done
echo "  LINK  qa-labs/.claude/* → .claude-shared/*"

while IFS= read -r REPO || [[ -n "$REPO" ]]; do
  [[ "$REPO" =~ ^# ]] && continue
  [[ -z "$REPO" ]] && continue
  [[ "$REPO" == "qa-labs" ]] && continue

  TARGET="$MONOREPO_DIR/$REPO"
  if [[ ! -d "$TARGET" ]]; then
    echo "  SKIP (missing): $REPO"
    continue
  fi

  DEST="$TARGET/.claude"
  run_cmd mkdir -p "$DEST"

  for SUBDIR in skills commands agents hooks policies; do
    SRC="$SHARED/$SUBDIR"
    if [[ -d "$SRC" ]]; then
      run_cmd mkdir -p "$DEST/$SUBDIR"
      if [[ "$DRY_RUN" -eq 1 ]]; then
        run_cmd rsync -an --delete "$SRC/" "$DEST/$SUBDIR/"
      else
        run_cmd rsync -a --delete "$SRC/" "$DEST/$SUBDIR/"
      fi
      echo "  SYNC  $REPO/.claude/$SUBDIR/"
    fi
  done

  # Hooks ejecutables
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  DRYRUN chmod +x $REPO/.claude/hooks/*.sh"
  else
    find "$DEST/hooks/" -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
  fi

  # Bootstrap local por repo (solo si faltan)
  if [[ ! -f "$DEST/settings.json" ]]; then
    run_cmd cp "$SHARED/settings.json" "$DEST/settings.json"
    echo "  COPY  $REPO/.claude/settings.json"
  fi
  if [[ ! -f "$DEST/CLAUDE.md" ]]; then
    run_cmd cp "$SHARED/CLAUDE.md" "$DEST/CLAUDE.md"
    echo "  COPY  $REPO/.claude/CLAUDE.md"
  fi
  if [[ ! -f "$DEST/mcp.json" ]]; then
    run_cmd cp "$SHARED/mcp.json" "$DEST/mcp.json"
    echo "  COPY  $REPO/.claude/mcp.json"
  fi
  if [[ ! -f "$DEST/settings.local.json.example" ]]; then
    run_cmd cp "$SHARED/settings.local.json.example" "$DEST/settings.local.json.example"
    echo "  COPY  $REPO/.claude/settings.local.json.example"
  fi

done < "$SHARED/repos.txt"

# Lint post-sync
echo ""
echo "Ejecutando lint-claude.sh..."
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "  DRYRUN omitido lint-claude.sh"
  exit 0
fi
if ! "$SHARED/scripts/lint-claude.sh"; then
  echo "" >&2
  echo "FAIL: lint-claude.sh falló. Revisa los errores arriba." >&2
  echo "Para revertir archivos synceados, revisa cada repo manualmente." >&2
  exit 1
fi

echo ""
echo "sync-claude.sh COMPLETO."
