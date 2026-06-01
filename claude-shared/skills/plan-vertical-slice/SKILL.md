---
name: plan-vertical-slice
description: Skill plan-vertical-slice.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: plan-vertical-slice

## When to use
Al planear una nueva feature end-to-end: DB, API, UI, y superficie de tests.
Invocar con `/plan` o cuando se pida "planear \<feature\>".

## Inputs required
- Descripción de la feature o referencia a ticket
- Repos afectados (default: core-backend + core-frontend)
- Criterios de aceptación (Claude preguntará si faltan)

## Process
1. Confirmar scope: qué capas se tocan (DB, API, UI, tests, infra)
2. Redactar delta de modelo de datos (nombres de campos, tipos, relaciones — sin archivo de migración)
3. Redactar contrato de API como fragmento OpenAPI (paths, request/response schemas)
4. Mapear superficie de tests: Pest unit · Pest feature · Playwright e2e · k6 load (si aplica)
5. Identificar preguntas abiertas que bloquean implementación
6. Escribir `qa/plans/slice-<feature>.md` con todas las secciones del output format
7. Para cada tarea de implementación, emitir Codex prompt (ver `policies/handoff-protocol.md`)

## Output format
Archivo `qa/plans/slice-<feature>.md`:
```
# Slice: <feature>
## Goal
## Layers touched
## Data model delta
## API contract (OpenAPI fragment)
## Test surface
## Open questions
## Handoff prompts (Codex)
```

## Handoff
- Cada tarea de implementación → Codex prompt estructurado (ver `policies/handoff-protocol.md`)
- Escaneos de repos grandes → Gemini CLI invocation
- Claude entrega el plan y los prompts; no implementa
