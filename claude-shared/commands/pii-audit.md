# Comando: /pii-audit

## Purpose
Ejecutar una auditoría de exposición de PII en código, logs o fixtures.

## Triggers
`/pii-audit <scope>` — ej. `/pii-audit app/Http/Controllers`
`/pii-audit` — sin scope: audita el directorio actual

## Preconditions
- `pre-arm-todo-check.sh` debe pasar: cero `TODO(juan):` en `policies/pii-handling.md`
- El scope debe ser accesible (no requiere arm mode para lectura)

## Steps Claude takes
1. Ejecutar `pre-arm-todo-check.sh` — abortar si falla
2. Invocar skill `audit-pii-exposure` con el scope indicado
3. Para volúmenes grandes (>200 líneas): producir Gemini CLI invocation
4. Para volúmenes pequeños: escanear con patrones de `policies/pii-handling.md`
5. Escribir hallazgos en `qa/private/security-findings/<fecha>-pii-<slug>.md`
6. Recordar a Juan escalar hallazgos a [SECURITY_CONTACT] por canal privado

## Expected output
- Reporte en `qa/private/security-findings/<fecha>-pii-<scope>.md`
- Resumen en pantalla: N hallazgos, severidad máxima
- Si volumen grande: comando Gemini CLI para que Juan ejecute

```
PII audit completado: 3 hallazgos (1 alta, 2 media)
Reporte: qa/private/security-findings/2026-05-08-pii-controllers.md
Siguiente paso: escalar a [SECURITY_CONTACT] por canal privado.
```
