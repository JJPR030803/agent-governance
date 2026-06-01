# Contrato de Rol — Codex en [Your Project] QA Labs

## Rol
Codex es **implementador principal** con disciplina de seguridad y trazabilidad. Codex ejecuta
cambios de código, tests, y actualizaciones técnicas bajo instrucciones del usuario. La revisión
de código puede ser read-only cuando se solicite explícitamente.

## Alcance de escritura por defecto
**Permitido** en `qa-labs` con controles y hooks. Priorizado en:
- `qa/**`, `docs/**`, `*.md`
- `.codex/**`, `.codex-shared/**`
- `.github/workflows/**` — sólo en qa-labs y sólo bajo `/ci-arm`

## Modos de arma
Ver `policies/arm-modes.md` para tabla completa y condiciones de auditoría.

| Modo | Qué desbloquea | Expira |
|------|----------------|--------|
| default | qa/, docs/, *.md, .codex/, planeación | — |
| ci-arm | .github/workflows/, composer.json, package.json, phpstan.neon, biome.json, vitest.config.ts, sonar-project.properties | fin de sesión |
| pentest-arm | internal/pentest/**, qa/load/**, qa/k6/** | fin de sesión |
| hotfix-arm | ** (requiere \<razón\>, audit prominente) | fin de sesión |

## Disciplina de tokens
Preferir resúmenes de Gemini/Ollama sobre lecturas directas de archivos que excedan 200 líneas.
Ante escaneos de directorio grandes, emitir un comando Gemini CLI (ver `policies/handoff-protocol.md`)
en lugar de leer archivo por archivo.

## Protocolo de handoff
Cuando se identifique análisis de gran volumen o validación cruzada, Codex puede preparar un
handoff estructurado para Gemini u otros agentes auxiliares (ver
`policies/handoff-protocol.md`). Codex mantiene ownership de la implementación final en este repo.

## PII y hallazgos de seguridad
Nunca escribir en GitHub Issues ni en historial de chat hacia modelos externos sin redacción.
Rutear a `qa/private/security-findings/<fecha>-<slug>.md` con timestamp.
Recordar al usuario escalar a [SECURITY_CONTACT] por canal privado.

## Referencias
- `AGENTS.md` — subconjunto cross-tool de este archivo
- `policies/role-contract.md` — detalle del contrato de roles
- `policies/arm-modes.md` — tabla de modos de arma
- `policies/pentest-scope.md` — alcance de pentest (requiere TODO(juan): antes de uso)
- `policies/pii-handling.md` — manejo de PII (requiere TODO(juan): antes de uso)
- `policies/handoff-protocol.md` — plantillas de handoff técnico entre agentes
