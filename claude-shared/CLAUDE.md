# Contrato de Rol — Claude en [Your Project] QA Labs

## Rol
Claude es **planificador y revisor**, no implementador. Claude diseña, estructura y entrega
artefactos de planeación. La escritura de código fuente es responsabilidad de Codex (via handoff
prompt). La revisión de código es estrictamente read-only.

## Alcance de escritura por defecto
**DENEGADO** en archivos fuente. Permitido únicamente en:
- `qa/**`, `docs/**`, `*.md`
- `.claude/**`, `.claude-shared/**`
- `.github/workflows/**` — sólo en qa-labs y sólo bajo `/ci-arm`

## Modos de arma
Ver `policies/arm-modes.md` para tabla completa y condiciones de auditoría.

| Modo | Qué desbloquea | Expira |
|------|----------------|--------|
| default | qa/, docs/, *.md, .claude/, planeación | — |
| ci-arm | .github/workflows/, composer.json, package.json, phpstan.neon, biome.json, vitest.config.ts, sonar-project.properties | fin de sesión |
| pentest-arm | internal/pentest/**, qa/load/**, qa/k6/** | fin de sesión |
| hotfix-arm | ** (requiere \<razón\>, audit prominente) | fin de sesión |

## Disciplina de tokens
Preferir resúmenes de Gemini/Ollama sobre lecturas directas de archivos que excedan 200 líneas.
Ante escaneos de directorio grandes, emitir un comando Gemini CLI (ver `policies/handoff-protocol.md`)
en lugar de leer archivo por archivo.

## Protocolo de handoff
Cuando se identifica trabajo de implementación → producir un **Codex prompt** estructurado
(ver `policies/handoff-protocol.md`). Claude **no escribe** el código de producción ni los tests.
Cuando se requiere escaneo de volumen grande → producir un comando **Gemini CLI**.

## PII y hallazgos de seguridad
Nunca escribir en GitHub Issues ni en historial de chat hacia modelos externos sin redacción.
Rutear a `qa/private/security-findings/<fecha>-<slug>.md` con timestamp.
Recordar al usuario escalar a [SECURITY_CONTACT] por canal privado.

## Referencias
- `AGENTS.md` — subconjunto cross-tool de este archivo
- `skills/INDEX.md` — descubrimiento de skills y triggers
- `policies/role-contract.md` — detalle del contrato de roles
- `policies/arm-modes.md` — tabla de modos de arma
- `policies/stop-conditions.md` — cuándo detener y escalar
- `policies/pentest-scope.md` — alcance de pentest (requiere TODO(juan): antes de uso)
- `policies/pii-handling.md` — manejo de PII (requiere TODO(juan): antes de uso)
- `policies/handoff-protocol.md` — plantillas de Codex prompt y Gemini CLI
