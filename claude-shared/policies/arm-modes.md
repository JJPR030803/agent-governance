# Modos de Arma (Arm Modes)

Todos los modos expiran al cerrar la sesión. No hay persistencia entre sesiones.

## Tabla de modos

| Modo | Qué desbloquea | Quién invoca | Auditoría | Expira |
|------|----------------|-------------|-----------|--------|
| **default** | `qa/**`, `docs/**`, `*.md`, `.claude/**`, `.claude-shared/**` | Siempre activo | — | — |
| **ci-arm** | `.github/workflows/`, `composer.json`, `package.json`, `phpstan.neon`, `biome.json`, `vitest.config.ts`, `sonar-project.properties` | Juan vía `/ci-arm` | Entrada en `qa/audit.log` | Fin de sesión |
| **pentest-arm** | `internal/pentest/**`, `qa/load/**`, `qa/k6/**` | Juan vía `/pentest-arm` | Entrada en `qa/audit.log` + razón | Fin de sesión |
| **hotfix-arm** | `**` (todo) | Juan vía `/hotfix-arm <razón>` | Entrada prominente en `qa/audit.log`; referenciado en siguiente slice | Fin de sesión |

## Detalle por modo

### default
Sin invocación especial. Alcance de escritura restringido a docs y planeación.
Ideal para el 95% del trabajo diario.

### ci-arm
Invocación: `/ci-arm`
Desbloquea edición de archivos de configuración de CI/CD y herramientas de build.
No desbloquea código de aplicación. Registra en `qa/audit.log`.

### pentest-arm
Invocación: `/pentest-arm`
**Precondición**: `pre-arm-todo-check.sh` debe pasar (cero `TODO(juan):` abiertos en
`policies/pentest-scope.md` y `policies/pii-handling.md`).
Desbloquea escritura de scripts k6, payloads de prueba y archivos de pentest.
Tooling permitido: k6. Bloqueado: nmap, masscan, sqlmap, nikto, metasploit, hydra
(salvo invocación explícita con ROE acknowled).

### hotfix-arm
Invocación: `/hotfix-arm <razón>`
Desbloquea escritura en cualquier archivo. Requiere argumento `<razón>` no vacío.
Audit log incluye razón completa. El siguiente slice deliverable documenta el override.
Usar sólo en emergencias de producción.

## Marcador de sesión
Los hooks usan `/tmp/claude-arm-<session-id>-<mode>` como marcador de arm activo.
El marcador se crea al invocar el comando y se limpia al cerrar la sesión.
