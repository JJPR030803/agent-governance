# Comando: /plan

## Purpose
Iniciar la planeación de una feature como vertical slice completo.

## Triggers
`/plan <feature>` — ej. `/plan candidato-video-upload`

## Preconditions
- Rama de trabajo activa (no directamente en main/master)
- Árbol de trabajo limpio (o al menos los archivos de plan no modificados)

## Steps Claude takes
1. Preguntar por criterios de aceptación si no se proveen en el argumento
2. Invocar skill `plan-vertical-slice` con los inputs recopilados
3. Crear `qa/plans/slice-<feature>.md` con todas las secciones
4. Para cada tarea de implementación identificada, emitir Codex prompt estructurado
5. Listar preguntas abiertas que Juan debe resolver antes de implementar

## Expected output
- `qa/plans/slice-<feature>.md` — documento de plan completo
- Lista de Codex prompts para cada tarea de implementación
- Lista de preguntas abiertas (si las hay)

Ejemplo de resumen final:
```
Plan listo: qa/plans/slice-candidato-video-upload.md
Tareas identificadas: 4 (2 backend, 1 frontend, 1 test)
Preguntas abiertas: 2 (ver sección "Open questions")
Próximo paso: revisar el plan y ejecutar los Codex prompts
```
