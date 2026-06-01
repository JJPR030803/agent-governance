# Protocolo de Handoff

## Cuándo hacer handoff
- **Codex prompt**: cuando Claude identifica trabajo de implementación (código fuente, tests, migraciones)
- **Gemini CLI**: cuando Claude necesita escanear un directorio grande (>200 líneas / >10 archivos)
- **PR review handoff**: cuando se solicita revisión de PR

---

## Plantilla Codex prompt

```
# Goal: <una línea que describe el objetivo exacto>

# Files in scope:
# - <ruta/exacta/archivo1.php>
# - <ruta/exacta/archivo2.ts>
# (sin wildcards — lista explícita)

# Files NOT to touch:
# - dagger.gen.go
# - *.gen.ts, *.gen.php
# - Permisos.php
# - <cualquier archivo autogenerado>

# Pattern reference:
# - <ruta/a/test/existente/que/establece/el/patrón>

# Stop conditions:
# - <cuándo dejar de generar — ej. "cuando todos los tests pasen">
# - <condición 2>

# Tool call cap: 20

# Forbidden:
# - git commands
# - npm install / composer require
# - modificar archivos fuera de "Files in scope"
```

---

## Plantilla Gemini CLI

```
# Scope: <directorio o lista de archivos>

# Output: reporte markdown estructurado en <qa/reports/YYYY-MM-DD-<slug>.md>

# Token budget: <aprox — ej. 50k tokens>

# Cache key: <SHA256 del tree del directorio de entrada>
# Calcular con: find <scope> -type f | sort | sha256sum

# Prompt:
# <instrucción específica para Gemini>
```

---

## PR review handoff

Claude produce el comando `gh` para postear comentarios pero **no lo ejecuta** directamente.

```bash
gh pr review <PR#> --repo <owner/repo> \
  --comment --body "$(cat qa/reports/pr-review-<PR#>.md)"
```

Juan ejecuta el comando después de revisar el reporte.
