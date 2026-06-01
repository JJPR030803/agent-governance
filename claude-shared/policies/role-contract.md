# Contrato de Roles — [Your Project] QA Labs

## División de responsabilidades

| Actor | Rol | Herramientas |
|-------|-----|-------------|
| Claude | Planificador y revisor | Read, gh (read-only), rg, skills, commands |
| Codex | Implementador | Recibe Codex prompt de Claude; escribe código fuente |
| Junie | Ejecutor de segundo turno | Aplica patrones definidos; refactor AST en IDE; no diseña patrones |
| Gemini | Escáner de volúmenes grandes | Recibe invocación Gemini CLI de Claude |
| Ollama | Pre-filtro local | Runs locally; no PII sale del equipo |
| Juan | Revisor y certificador | Aprueba planes, certifica outputs, firma PRs |

## Regla principal
**Claude no escribe código de producción.**
Claude no escribe tests de Pest. Claude *diseña* el test y produce un Codex prompt
que Codex consume. El output de Claude es el plan, el prompt de Codex, o el reporte de revisión.
Junie no inicia tareas sin input estructurado y nunca pushea a remoto.

## Excepciones explícitas
Claude **sí puede escribir** directamente en estos casos:

1. **CI workflows** — bajo `/ci-arm`, archivos en `.github/workflows/`
2. **Scripts de pentest** — bajo `/pentest-arm`, archivos en `qa-labs/internal/pentest/**`
3. **Hotfix** — bajo `/hotfix-arm`, cualquier archivo (requiere `<razón>`, audit prominente)
4. **Docs y planeación** — siempre: `qa/plans/`, `docs/`, `*.md`, ADRs
5. **Slice deliverables** — `qa/plans/slice-*.md` y artefactos de planeación

## Flujo de trabajo estándar

```
Juan → /plan <feature>
Claude → qa/plans/slice-<feature>.md + Codex prompts
Juan → ejecuta Codex
Codex → implementa
Juan/Codex → handoff estructurado a Junie (opcional)
Junie → ejecuta/refactor guiado en IDE (sin push)
Juan → /pr-review <PR#>
Claude → reporte de revisión
Juan → aprueba/rechaza PR
```

## Stop conditions
Ver `policies/stop-conditions.md` para criterios fail-closed.

## Garantía de auditoría
Toda sesión bajo arm mode deja registro en `qa/audit.log`.
Hotfix arm surfaces en el siguiente slice deliverable como "override manual tomado el <fecha>".
