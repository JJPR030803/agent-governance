# Comando: /handoff-gemini

## Purpose
Emitir una invocación Gemini CLI para escanear un directorio o conjunto de archivos grande.

## Triggers
`/handoff-gemini <scope>` — ej. `/handoff-gemini app/Http/Controllers`

## Preconditions
- El scope debe ser un directorio existente o lista de archivos
- Objetivo del escaneo debe estar claro (Claude pregunta si no)

## Steps Claude takes
1. Confirmar el scope exacto (directorio o lista de archivos)
2. Calcular cache key: `find <scope> -type f | sort | sha256sum`
3. Estimar token budget aproximado
4. Definir prompt específico para Gemini (qué buscar, qué reportar)
5. Definir ruta de output en `qa/reports/YYYY-MM-DD-<slug>.md`
6. Emitir la invocación Gemini CLI completa usando plantilla de `policies/handoff-protocol.md`

## Expected output
Invocación Gemini CLI lista para ejecutar:
```
# Scope: app/Http/Controllers
# Output: qa/reports/2026-05-08-controllers-scan.md
# Token budget: ~40k tokens
# Cache key: <sha256>
# Prompt: "Analiza estos controladores buscando: …"
```

El comando va a stdout para que Juan lo ejecute en su terminal con Gemini CLI.
