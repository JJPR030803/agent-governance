---
name: notebook-cell-format
description: Estandariza estructura de celdas para notebooks de analytics con salida legible para negocio y exportación a IA.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si no puedes confirmar estructura o objetivo del notebook, detener y pedir contexto antes de reestructurar."
---

# Skill: notebook-cell-format

## When to use
Al crear o revisar notebooks de analytics. Invocar con `/notebook-cell-format`
para asegurar formato consistente entre contexto, ejecución y hallazgos.

## Requires
- Notebook con dataset cargado o fuente de datos definida
- Objetivo de negocio explícito del análisis

## Inputs required
- Ruta del `.ipynb`
- Tipo de análisis (Sentry, Mixpanel, SQL, otro)
- Secciones existentes que deben conservarse

## Process
1. Verificar que el notebook inicie con 2 celdas base: título/objetivo (MD) y metadatos dinámicos (Code).
2. Para cada análisis accionable, aplicar patrón de 4 celdas: contexto (MD), datos+gráfica (Code), exportación IA (Code), resultados no técnicos (MD).
3. Separar responsabilidades: no mezclar `report.add()` con transformación de datos.
4. Exigir `print(report.sections[-1].data_text)` en cada celda de exportación.
5. Validar lenguaje de negocio en resultados (sin jerga estadística).
6. Mantener naming consistente (`df_<tema>`, `fig_<tema>` opcional, variables descriptivas).
7. Si una sección es solo setup/carga o visual informativa, usar formato corto de 2 celdas (MD+Code).

## Output format
- Notebook actualizado con estructura consistente.
- Checklist de cumplimiento aplicado por sección.
- Si hay desviaciones, reporte breve con celdas a corregir.

## External references
- `docs/skills/notebook-cell-format-reference.md` (guía completa y ejemplos)
