---
name: audit-pii-exposure
description: Skill audit-pii-exposure.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: audit-pii-exposure

## When to use
Al auditar exposición de PII en código, logs, o fixtures de test.
Invocar con `/pii-audit`. Requiere que `pre-arm-todo-check.sh` pase.

## Inputs required
- Directorio o lista de archivos a auditar
- Tipo de auditoría: código fuente / logs / fixtures / outputs de API

## Process
1. Verificar que `TODO(juan):` en `policies/pii-handling.md` estén cerrados
2. Producir invocación Gemini CLI para escaneo de volumen (si >200 líneas)
3. Para archivos pequeños: leer y buscar patrones de PII definidos en `policies/pii-handling.md`
4. Catalogar hallazgos: tipo de PII, ubicación exacta (archivo:línea), severidad
5. Escribir reporte en `qa/private/security-findings/<YYYY-MM-DD>-pii-<slug>.md`
6. Nunca escribir hallazgos en GitHub Issues ni en chat externo

## Output format
`qa/private/security-findings/<YYYY-MM-DD>-pii-<slug>.md`:
```
# PII Audit: <scope>
## Fecha
## Hallazgos
| Archivo | Línea | Tipo PII | Severidad |
## Recomendaciones
## Próximos pasos (escalar a [SECURITY_CONTACT])
```

## Handoff
- Escaneo de volumen → Gemini CLI invocation (ver `policies/handoff-protocol.md`)
- Hallazgos → `qa/private/security-findings/` + recordatorio de escalación a [SECURITY_CONTACT]
- Nunca postear hallazgos en Issues ni PRs
