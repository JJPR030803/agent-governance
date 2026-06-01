# Comando: /claude-shared

## Purpose
Gestionar cambios del substrate compartido con contexto contractual completo para
Claude y Codex.

## Triggers
`/claude-shared <intent>` — intent requerido.

Ejemplos:
- `/claude-shared skill-addition: add design-http-fakes`
- `/claude-shared substrate-architecture: refactor lint contracts`

## Preconditions
- Intent explícito y verificable.
- Scope limitado a `.claude-shared/**`, `.codex-shared/**`, `.junie-shared/**`
  (más notas operativas en `qa/reports/**`).
- Cargar contexto contractual:
  - `AGENTS.md`, `CLAUDE.md`
  - `policies/role-contract.md`, `policies/arm-modes.md`, `policies/stop-conditions.md`
  - `skills/INDEX.md`

## Steps Claude takes
1. Validar que el intent corresponde a substrate (no app code).
2. Invocar skill `claude-shared-governance`.
3. Definir patch scope exacto (sin wildcard operativo fuera de substrate).
4. Aplicar cambios requeridos y sincronizar discovery/routing cuando aplique.
5. Ejecutar `lint-claude.sh`; usar `sync-claude.sh --dry-run` si toca sync.
6. Reportar cambios, validaciones y pendientes.

## Expected output
- Resumen operativo:
  - Intent
  - Scope efectivo
  - Archivos tocados
  - Resultado de lint/sync checks
  - Riesgos o follow-ups

## Fail-closed behavior
Si falta contexto, hay contradicción contractual, o el task sale de substrate:
detener y pedir confirmación explícita antes de editar.
