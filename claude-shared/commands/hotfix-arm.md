# Comando: /hotfix-arm

## Purpose
Armar el modo hotfix: desbloquea escritura en cualquier archivo.
Usar **sólo en emergencias de producción**. Requiere razón explícita.

## Triggers
`/hotfix-arm <razón>` — la razón es obligatoria y no puede estar vacía
Ej: `/hotfix-arm "CVE-2026-XXXX en librería X afecta endpoint /login"`

## Preconditions
- Argumento `<razón>` no vacío y descriptivo
- Juan debe confirmar explícitamente antes de que Claude proceda

## Steps Claude takes
1. Verificar que `<razón>` no está vacía — abortar si lo está
2. Mostrar razón a Juan y pedir confirmación explícita
3. Crear marcador: `touch /tmp/claude-arm-${SESSION_ID}-hotfix`
4. Registrar en `qa/audit.log` con etiqueta prominente `[HOTFIX-ARM]`
5. Proceder con la tarea de hotfix
6. Al finalizar la sesión: agregar nota al siguiente slice deliverable documentando el override

## Expected output
```
⚠ hotfix-arm ACTIVO — MODO DE EMERGENCIA
Razón: <razón provista>
Desbloqueado: ** (todos los archivos)
Audit log: qa/audit.log — entrada [HOTFIX-ARM] registrada.
IMPORTANTE: Este override será documentado en el siguiente slice deliverable.
```

## Audit log entry
```
[<timestamp>] [HOTFIX-ARM] session=<id> razón="<razón completa>" archivos=<lista>
```
