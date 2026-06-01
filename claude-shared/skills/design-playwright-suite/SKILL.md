---
name: design-playwright-suite
description: Skill design-playwright-suite.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: design-playwright-suite

## When to use
Al diseñar una suite de tests Playwright para flujos de UI en Next.js.
Claude diseña; Codex escribe. Nunca escribir tests directamente.

## Inputs required
- Flujo de usuario a probar (descripción o referencia a ticket)
- Ruta(s) de página afectada(s) en el frontend
- Referencia a Page Object existente en `tests/e2e/pages/`
- Entorno objetivo: local / staging

## Process
1. Identificar flujo completo: pasos del usuario, estado inicial, estado final esperado
2. Mapear estructura Page Object Model: qué páginas/componentes necesitan POM nuevo o extensión
3. Diseñar tests con triple estructura `describe` / `it` / `expect`
4. Identificar datos de prueba necesarios (fixtures, mocks de API, seeds)
5. Mapear selectores estables (data-testid preferido sobre CSS/texto)
6. Producir Codex prompt con diseño completo

## Output format
Codex prompt con:
- `Goal`: flujo de usuario cubierto end-to-end
- `Files in scope`: archivo de spec + POM(s) relevantes
- `Pattern reference`: spec existente más similar
- `Stop conditions`: flujo pasa en modo headed y headless; sin flakiness en 3 runs
- `Tool call cap`: 20

## Handoff
Producir Codex prompt completo per `policies/handoff-protocol.md`.
Claude **no escribe** specs de Playwright directamente.
