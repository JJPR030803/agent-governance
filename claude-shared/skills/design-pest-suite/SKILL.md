---
name: design-pest-suite
description: Skill design-pest-suite.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: design-pest-suite

## When to use
Al diseñar una suite de tests Pest para una feature o unidad de Laravel.
Claude diseña; Codex escribe. Nunca escribir tests directamente.

## Inputs required
- Clase/método bajo prueba (ruta exacta del archivo)
- Referencia a test existente que establece el patrón
- Criterios de aceptación o descripción del comportamiento esperado
- Tipo de tests requeridos: unit / feature / integration

## Process
1. Identificar tipos de tests necesarios (unit, feature, integration)
2. Mapear estructura triple-tag: `#[Test]` · `#[Group('…')]` · `#[DataProvider('…')]`
3. Determinar requirements de datos: factories, seeders, fixtures
4. Identificar casos borde y rutas de falla
5. Identificar dependencias que requieren mock vs. hit real (nunca mockear DB por defecto)
6. Producir Codex prompt con diseño completo

## Output format
Codex prompt con:
- `Goal`: qué debe quedar testeado
- `Files in scope`: archivo de test (ruta esperada) + clase bajo prueba
- `Pattern reference`: ruta al test existente que sirve de patrón
- `Stop conditions`: todos los criterios de aceptación cubiertos; `php artisan test` pasa
- `Tool call cap`: 20

## Handoff
Producir Codex prompt completo per `policies/handoff-protocol.md`.
Claude **no escribe** tests de Pest directamente en ningún caso.
