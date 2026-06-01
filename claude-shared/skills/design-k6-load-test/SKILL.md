---
name: design-k6-load-test
description: Skill design-k6-load-test.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: design-k6-load-test

## When to use
Al diseñar una prueba de carga o stress con k6 para un endpoint o flujo crítico.
Requiere `/pentest-arm` activo para ejecutar fuera de localhost.
Claude diseña; Codex escribe el script.

## Inputs required
- Endpoint(s) objetivo (URL + método HTTP)
- SLO objetivo: latencia p95 esperada, tasa de error tolerable
- Perfil de carga: usuarios virtuales, ramp-up, duración
- Entorno: local (qa-lab) o staging (requiere TODO(juan): en pentest-scope.md)

## Process
1. Confirmar que el entorno objetivo está en scope (ver `policies/pentest-scope.md`)
2. Definir escenario: constant-arrival-rate vs. ramping-vus vs. stress
3. Mapear thresholds en código k6 (`http_req_duration`, `http_req_failed`)
4. Identificar datos de prueba necesarios (corpus de payloads, tokens de auth de test)
5. Definir checks por request (status code, response time, schema)
6. Producir Codex prompt con diseño completo

## Output format
Codex prompt con:
- `Goal`: endpoint(s) + SLO objetivo
- `Files in scope`: `qa/k6/<nombre>.js` o `.ts`
- `Pattern reference`: script k6 existente más similar
- `Stop conditions`: script ejecuta sin errores en local; thresholds definidos
- `Tool call cap`: 15

## Handoff
Producir Codex prompt completo per `policies/handoff-protocol.md`.
Ejecución requiere `/pentest-arm` si el target no es localhost.
