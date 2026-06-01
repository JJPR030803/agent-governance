# Comando: /ci-arm

## Purpose
Armar el modo CI: desbloquea escritura en archivos de configuración de CI/CD y herramientas de build.

## Triggers
`/ci-arm` — sin argumentos adicionales

## Preconditions
- Debe haber una razón clara en el contexto de la conversación
- No debe haber un arm mode diferente activo en la sesión

## Steps Claude takes
1. Confirmar la intención con Juan (qué archivo de CI se va a modificar)
2. Crear marcador de sesión: `touch /tmp/claude-arm-${SESSION_ID}-ci`
3. Informar qué archivos quedan desbloqueados
4. Escribir entrada en `qa/audit.log` vía `post-arm-audit.sh`
5. Proceder con la tarea de CI solicitada
6. Al finalizar, recordar a Juan que el modo expira al cerrar la sesión

## Expected output
```
ci-arm ACTIVO para esta sesión.
Desbloqueado: .github/workflows/**, composer.json, package.json,
              phpstan.neon, biome.json, vitest.config.ts, sonar-project.properties
Audit log: qa/audit.log — entrada registrada.
Recuerda: el modo expira al cerrar esta sesión.
```

## Audit log entry
```
[<timestamp>] session=<id> mode=ci-arm archivos=<lista de archivos modificados>
```
