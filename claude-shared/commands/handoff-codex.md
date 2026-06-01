# Comando: /handoff-codex

## Purpose
Emitir un Codex prompt estructurado a partir del contexto actual de la conversación.

## Triggers
`/handoff-codex` — cuando se ha identificado una tarea de implementación en la sesión actual

## Preconditions
- Debe existir contexto suficiente: qué implementar, qué archivos, qué patrón
- Si el contexto es ambiguo, Claude pregunta antes de emitir

## Steps Claude takes
1. Revisar el contexto de la conversación para extraer: goal, archivos, patrón
2. Confirmar lista explícita de archivos en scope (sin wildcards)
3. Identificar archivos autogenerados para la lista "NOT to touch"
4. Localizar el test o archivo existente más cercano como pattern reference
5. Definir stop conditions concretas (comando que debe pasar, comportamiento esperado)
6. Emitir el Codex prompt completo usando la plantilla de `policies/handoff-protocol.md`

## Expected output
Codex prompt listo para copiar y ejecutar:
```
# Goal: …
# Files in scope: …
# Files NOT to touch: …
# Pattern reference: …
# Stop conditions: …
# Tool call cap: 20
# Forbidden: git commands, npm install, composer require
```

El prompt va a stdout (no se escribe a archivo a menos que Juan lo pida).
