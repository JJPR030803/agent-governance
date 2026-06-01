---
name: ci-binary
description: Convenciones del binario `ci` en qa-labs — orquestador modular del CI de Ingenia. Usa esta skill cuando trabajes con cmd/ci/, internal/parsers/, internal/orchestrator/, internal/render/, internal/github/, o cuando hables de agregar un módulo nuevo, modificar el contrato JSON, o cambiar el renderer del comment del PR. NO uses esta skill para qa-lab v4 (ing) — esa tiene su propia skill aparte.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---
# `ci` — Convenciones del proyecto

`ci` es el orquestador del CI del tu equipo, binario hermano de `ing` dentro
de `qa-labs`. Provee análisis paralelo, traducción al español de errores, y
reportes accionables como PR comments.

## Antes de tocar nada

1. Lee `docs/ci/STATE.md` para el estado actual.
2. Lee `docs/ci/DECISIONS.md` para entender qué decisiones ya están cerradas.
3. Lee `docs/ci/ROADMAP.md` para entender en qué fase del sprint estamos.
4. El doc canónico de diseño es `ci_scope_v3_15may2026.md`. Vive fuera del repo —
   si necesitas consultarlo, pregunta a Juan dónde está.

## Estructura

```
qa-labs/
├── cmd/ci/                # subcomandos Cobra: pr_report.go, parse_*.go, scan_*.go
├── internal/
│   ├── parsers/           # contrato JSON + un parser por herramienta
│   ├── orchestrator/      # runner.go (subprocess), budget.go (memoria), aggregate.go
│   ├── render/            # markdown.go, fingerprint.go
│   └── github/            # client.go (HTTP), comments.go (find/create/update)
├── testdata/              # fixtures reales, una carpeta por herramienta
└── docs/ci/               # docs vivos
```

## Patrón de subcomando módulo

Cada módulo es un subcomando Cobra en `cmd/ci/parse_<tool>.go` o `scan_<tool>.go`.
Firma estándar:

```go
func newParseToolCmd() *cobra.Command {
    var inputPath, outputPath string

    cmd := &cobra.Command{
        Use:   "parse-tool",
        Short: "Parsea output de la herramienta X",
        RunE: func(cmd *cobra.Command, args []string) error {
            // 1. Leer input (archivo o stdin)
            // 2. Parsear con internal/parsers/tool.go
            // 3. Construir ModuleResult
            // 4. Escribir JSON a stdout (o outputPath)
            // 5. Exit 0 (no encontró nada), 1 (encontró findings), 2 (módulo falló)
        },
    }
    cmd.Flags().StringVar(&inputPath, "input", "", "Path al reporte JSON")
    cmd.Flags().StringVar(&outputPath, "output", "", "Path de output (default stdout)")
    return cmd
}
```

## Contrato JSON (NO modificar sin entrada nueva en DECISIONS.md)

Definido en `internal/parsers/contract.go`. Tipos centrales:

- `ModuleResult` — lo que cada módulo emite a stdout.
- `Finding` — un hallazgo individual.
- `ModuleError` — cuando el módulo mismo falla.

Contrato versionado en campo `version` del JSON. v1.0 hoy. Cambios compatibles
bump a v1.x. Breaking bump a v2.0 + entrada en DECISIONS.md.

## Reglas de código (no negociables)

1. **Errores con contexto:** `fmt.Errorf("hacer X: %w", err)`. NUNCA `return err`
   desnudo desde función pública.
2. **No panic en runtime.** Solo en `init()` para bugs del programador.
3. **godoc en cada función pública.**
4. **Subprocesos siempre con `context.WithTimeout`.** Sin excepción.
5. **Goroutines con dueño claro.** Nunca huérfanas.
6. **Fixtures en `testdata/`**, no hardcoded en `_test.go`.
7. **Subtests con `t.Run("nombre descriptivo")`** y `t.Parallel()` cuando puro.
8. **`make verify` pasa antes de cada PR.**

## Cómo agregar un módulo nuevo

(Documento detallado en `docs/ci/add-module.md` — pendiente. Por ahora resumen:)

1. Copia el patrón de un módulo existente en `cmd/ci/parse_*.go`.
2. Crea el parser real en `internal/parsers/<tool>.go`.
3. Agrega fixture real en `testdata/<tool>/<caso>.json`.
4. Escribe test en `internal/parsers/<tool>_test.go` que use la fixture.
5. Registra el subcomando en `cmd/ci/main.go`.
6. Agrega entrada al orquestador en `internal/orchestrator/runner.go` (si aplica).
7. Si la decisión es no-trivial, registra en `docs/ci/DECISIONS.md`.
8. Actualiza `docs/ci/STATE.md` con el módulo nuevo.

## Verificación antes de PR

`make verify` — corre lint + test con race detector + docs-check. Pasa antes de
abrir PR. Si falla algo, no pushees.

## Cuándo actualizar los docs vivos

- **DECISIONS.md** — decisión que afecta el shape del proyecto. Append-only.
- **STATE.md** — completaste algo significativo o cambiaron bloqueadores. Sobrescribe.
- **ROADMAP.md** — al pasar de semana, marca lo hecho. Al cerrar sprint, agrega
  fase siguiente.
- **LEARNINGS.md** — descubriste algo no obvio. Append-only.

Cadencia mínima: 15 min cada viernes. No menos.
