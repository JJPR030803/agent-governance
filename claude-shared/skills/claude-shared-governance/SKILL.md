---
name: claude-shared-governance
description: Gobierna cambios en el substrate compartido (.claude-shared/.codex-shared/.junie-shared), incluyendo nuevas skills y cambios de arquitectura operativa.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto contractual o la solicitud sale del scope de substrate, detener y pedir confirmación explícita."
---

# Skill: claude-shared-governance

## When to use
Al modificar `.claude-shared/` por adición de skills o cambios de arquitectura
operacional. Trigger principal: `/claude-shared <intent>`.

## Requires
- Contexto contractual cargado:
  - `.claude-shared/AGENTS.md`
  - `.claude-shared/CLAUDE.md`
  - `.claude-shared/policies/role-contract.md`
  - `.claude-shared/policies/arm-modes.md`
  - `.claude-shared/policies/stop-conditions.md`
  - `.claude-shared/skills/INDEX.md`
- Solicitud explícita con intent concreto.

## Inputs required
- Tipo de cambio: `skill-addition` o `substrate-architecture`.
- Objetivo y criterio de éxito.
- Archivos en scope propuestos.

## Process
1. Validar que el cambio pertenece a substrate compartido.
2. Cargar bundle de contexto contractual y detectar contradicciones.
3. Clasificar operación: adición de skill o cambio de arquitectura.
4. Definir patch scope limitado a `.claude-shared/**`, `.codex-shared/**`, `.junie-shared/**`, y notas en `qa/reports/**`.
5. Aplicar cambios preservando compatibilidad de routing (`skills/INDEX.md`, `commands/`).
6. Ejecutar validaciones (`lint-claude.sh`, `sync-claude.sh --dry-run` si aplica).
7. Emitir resumen operativo con impactos y pendientes.

## Output format
- Resumen markdown con:
  - `Intent`
  - `Archivos tocados`
  - `Validaciones ejecutadas`
  - `Riesgos o pendientes`

## Scope guardrails
- Permitido: substrate compartido, comandos/skills/policies/scripts del scaffold.
- Prohibido: cambios de código de aplicación en repos hermanos.
