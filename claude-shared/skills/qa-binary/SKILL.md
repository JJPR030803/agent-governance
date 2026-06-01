---
name: qa-binary
description: Úsala cuando el trabajo impacta cmd/qa o internal/qa; define cómo construir módulos hoja de calidad, agregadores self-reexec y contrato JSON compartido.
version: 2026-05-20
when_to_use:
  - Cambios en cmd/qa/**
  - Cambios en internal/qa/**
  - Integraciones de herramientas de calidad consumidas por ci vía --json
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---
# Skill: qa-binary

## Misión del binario `qa`

Concentrar en un solo binario toda la lógica de ejecución/parsing de herramientas
QA, con dos caras del mismo módulo:

- Modo humano local (salida coloreada, español, código de salida útil para dev).
- Modo máquina (`--json`) para que `ci` agregue resultados de forma estable.

## Árbol de subcomandos planificado completo

```text
qa
├── lint                    (self-reexec a hojas en paralelo)
│   ├── phpstan
│   ├── pint
│   └── biome
├── format                  (self-reexec a hojas — default: --check)
│   ├── pint                (--fix solo local)
│   └── biome               (--fix solo local)
├── security                (self-reexec a hojas en paralelo)
│   ├── gitleaks
│   └── phpcs-security
├── test                    (self-reexec a hojas en paralelo)
│   ├── pest
│   └── vitest
└── audit                   (self-reexec a hojas en paralelo)
    ├── composer
    └── npm
```

## Patrón de módulo hoja

Estructura recomendada por herramienta:

- `internal/qa/<category>/<tool>/options.go`
- `internal/qa/<category>/<tool>/run.go`
- `internal/qa/<category>/<tool>/parse.go`
- `internal/qa/<category>/<tool>/testdata/...`
- `internal/qa/<category>/<tool>/*_test.go`

API pública mínima por hoja:

```go
func Run(ctx context.Context, opts Options) ([]finding.Finding, error)
```

Flags estándar por hoja:

- `--json` (salida `finding.ModuleResult` por stdout, sin ANSI)
- `--input <path|target>`
- flags específicos de herramienta (mínimos y documentados)

## Patrón self-reexec para agregadores

Cada agregador (`qa lint`, `qa format`, `qa security`, `qa test`, `qa audit`) no
parcea herramientas directamente. Debe:

1. Construir lista de hojas hijas.
2. Reinvocar al mismo binario `qa` por subproceso por cada hoja.
3. Ejecutar en paralelo con límites de concurrencia/memoria.
4. Agregar `ModuleResult` por módulo.

## Regla de exit codes

- `0`: módulo ejecutó OK y no hay findings.
- `1`: módulo ejecutó OK y hay findings (solo modo humano).
- `2`: fallo del módulo (tool missing, timeout, parse fatal, ejecución fallida).

Con `--json`:

- Si ejecutó y hay findings: `exit 0`.
- Si no hay findings: `exit 0`.
- Si el módulo falla: `exit 2`.

## Localización de herramientas externas

- Siempre `exec.LookPath("<tool>")`.
- Nunca path hardcodeado.
- Si falta herramienta:
  - Modo JSON: `ModuleResult{Status:"failed", Error:"..."}` + `exit 2`.
  - Modo humano: mensaje claro en español + `exit 2`.

## Catálogo de traducciones

- El contrato vive en `internal/shared/finding/`.
- El stub inicial de traducción vive en `internal/shared/finding/i18n.go`.
- Extensiones futuras: agregar catálogo por dominio sin romper API `Translator`.

## Tests obligatorios

Por herramienta (`internal/qa/<category>/<tool>/`):

- `testdata/<tool>/` o `testdata/` local con mínimo 3 casos:
  - sin findings
  - con findings
  - output malformado
- Tests table-driven.
- `t.Parallel()` donde aplique.
- `go test -race` limpio.
- Fuzzing obligatorio para parser de salida externa (`testing.F`) con mínimo 3 seeds.

## Herramientas prohibidas en tests

Nunca invocar en tests reales (siempre mock/fake):

- Truora
- Nubarium
- Yaydoo
- Psicoweb
- OpenAI
- DeepSeek
- Whisper

## Convenciones heredadas del repo

- Identificadores Go en inglés.
- Mensajes al usuario en español.
- Texto dev-facing (stdout/stderr/markdown) siempre desde `internal/style`.
- Errores internos no expuestos al usuario pueden ir en inglés.
- APIs públicas con godoc.
- No panic en runtime de negocio.
- `make verify` antes de PR.
