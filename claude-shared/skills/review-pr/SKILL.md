---
name: review-pr
description: Skill review-pr.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: review-pr

## When to use
Al revisar un Pull Request. Invocar con `/pr-review <PR#>`.
Claude produce el reporte; Juan decide si postear y ejecuta el comando gh.

## Inputs required
- Número de PR o URL
- Repo objetivo (default: el repo actual)
- Foco de revisión (opcional): seguridad / rendimiento / cobertura de tests / estilo

## Process
1. Obtener diff completo: `gh pr diff <PR#>`
2. Obtener descripción y contexto: `gh pr view <PR#>`
3. Revisar por dimensiones:
   - **Corrección**: ¿la implementación cumple los criterios de aceptación?
   - **Seguridad**: inyección, exposición de datos, manejo de errores
   - **Tests**: ¿hay cobertura? ¿patrón triple-tag aplicado?
   - **Autogenerados**: ¿se modificó algún archivo autogenerado a mano?
   - **PII**: ¿hay datos sensibles en el diff?
4. Escribir reporte estructurado en `qa/reports/pr-review-<PR#>.md`
5. Producir comando `gh pr review` para que Juan ejecute

## Output format
`qa/reports/pr-review-<PR#>.md`:
```
# PR Review: #<n> — <título>
## Resumen
## Hallazgos por dimensión
### Corrección | Seguridad | Tests | PII
## Comentarios inline (formato gh)
## Veredicto: Approve / Request changes / Comment
## Comando para postear
```

## Handoff
Claude produce el reporte y el comando `gh`. Juan lo ejecuta.
Claude **no postea** directamente en GitHub.
