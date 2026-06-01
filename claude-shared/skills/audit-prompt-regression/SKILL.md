---
name: audit-prompt-regression
description: Skill audit-prompt-regression.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: audit-prompt-regression

## When to use
Al auditar regresión de prompts en features de IA (Whisper, evaluaciones con LLM,
clasificadores). Usar cuando se modifica un prompt de sistema o se actualiza un modelo.

## Inputs required
- Prompt(s) bajo revisión (ruta exacta del archivo)
- Conjunto de casos de prueba dorados (golden set): inputs conocidos + outputs esperados
- Modelo anterior vs. modelo nuevo (si aplica)
- Criterio de aceptación: umbral de similitud o checklist de comportamiento

## Process
1. Leer el prompt actual y el golden set
2. Identificar dimensiones de regresión: cambios en tono, formato, completitud, seguridad
3. Si el golden set tiene >20 casos: producir Gemini CLI para evaluación masiva
4. Para golden sets pequeños: evaluar manualmente cada caso y tabular delta
5. Catalogar regresiones por severidad: breaking / degraded / improved / neutral
6. Escribir reporte en `qa/reports/prompt-regression-<slug>-<fecha>.md`

## Output format
`qa/reports/prompt-regression-<slug>-<fecha>.md`:
```
# Prompt Regression: <feature>
## Prompt diff
## Casos evaluados
| Case ID | Input | Expected | Actual | Delta | Severidad |
## Resumen
## Recomendación (aprobar / rechazar / condicional)
```

## Handoff
- Golden sets grandes → Gemini CLI invocation
- Implementación de fix → Codex prompt
- Reporte final → Juan para decisión de aprobación
