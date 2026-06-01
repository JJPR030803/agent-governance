# Comando: /pr-review

## Purpose
Revisar un Pull Request y producir un reporte estructurado listo para que Juan postee.

## Triggers
`/pr-review <PR#>` — ej. `/pr-review 142`
`/pr-review <URL>` — URL completa del PR

## Preconditions
- `gh auth status` debe estar autenticado
- El PR debe existir y ser accesible con el token actual

## Steps Claude takes
1. Obtener diff: `gh pr diff <PR#>`
2. Obtener contexto: `gh pr view <PR#> --json title,body,files,reviews`
3. Invocar skill `review-pr` con diff y contexto
4. Revisar dimensiones: corrección, seguridad, tests, autogenerados, PII
5. Escribir reporte en `qa/reports/pr-review-<PR#>.md`
6. Producir comando `gh pr review` para que Juan ejecute

## Expected output
- `qa/reports/pr-review-<PR#>.md` con reporte completo
- Comando listo para copiar:
  ```bash
  gh pr review <PR#> --repo <owner/repo> \
    --comment --body "$(cat qa/reports/pr-review-<PR#>.md)"
  ```
- Veredicto: Approve / Request changes / Comment

Claude **no postea** el review directamente. Juan ejecuta el comando.
