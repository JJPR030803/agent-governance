# Comando: /slice

## Purpose
Entregar el artefacto completo de un slice: plan actualizado, Codex prompts
finalizados, y checklist de verificación listo para revisión de Juan.

## Triggers
`/slice <feature>` — ej. `/slice candidato-video-upload`

## Preconditions
- Debe existir `qa/plans/slice-<feature>.md` (generado por `/plan`)
- Preguntas abiertas del plan deben estar resueltas

## Steps Claude takes
1. Leer `qa/plans/slice-<feature>.md` para verificar estado
2. Identificar items pendientes (preguntas abiertas, Codex prompts incompletos)
3. Actualizar el plan con cualquier decisión tomada desde `/plan`
4. Finalizar y numerar todos los Codex prompts
5. Generar checklist de verificación para Juan
6. Si hubo hotfix-arm en la sesión: documentar el override en la sección de notas

## Expected output
- `qa/plans/slice-<feature>.md` actualizado con estado "Ready for implementation"
- Codex prompts numerados y listos para ejecutar en secuencia
- Checklist de verificación:
  ```
  [ ] Plan revisado y aprobado por Juan
  [ ] Preguntas abiertas cerradas
  [ ] Codex prompt #1 ejecutado y revisado
  [ ] Tests pasan: php artisan test / pnpm test
  [ ] PR abierto y asignado
  ```
