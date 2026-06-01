---
name: export-notebook-html
description: Skill export-notebook-html.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: export-notebook-html

## Cuándo usar

Al querer compartir un notebook de analytics con stakeholders o equipo técnico.
Invocar con `/export-notebook-html` cuando:
- Se termina de ejecutar un notebook con gráficas Plotly y se quiere exportar para compartir
- El usuario pide "exportar", "compartir" o "generar reporte" desde un `.ipynb`
- Se necesita un archivo standalone que funcione sin Jupyter

---

## Formato recomendado: HTML (no MD, no PDF)

| Formato | Gráficas Plotly | Dependencias | Cuándo usarlo |
|---------|----------------|--------------|---------------|
| **HTML** ✓ | Interactivas (zoom, hover, filtros) | Ninguna extra | Compartir con stakeholders, demos, reportes |
| MD | PNGs planos | kaleido (no instalado) | Documentación en wikis o git |
| PDF | Imágenes estáticas | kaleido o browser headless | Impresión, documentos formales |

**HTML es la única opción donde Plotly conserva interactividad.** `nbconvert` incluye
`plotly.js` inline — el archivo funciona offline sin ninguna instalación en el receptor.

---

## Cómo invocar

```bash
./scripts/export-notebook-html data-analytics/notebooks/mi_notebook.ipynb
# → genera: data-analytics/notebooks/mi_notebook.html

./scripts/export-notebook-html data-analytics/notebooks/mi_notebook.ipynb data-analytics/findings/
# → genera: data-analytics/findings/mi_notebook.html
```

---

## Proceso

1. Verificar que el notebook existe y tiene celdas ejecutadas (o ejecutar con `--execute`)
2. Correr el script: `./scripts/export-notebook-html <ruta-al-notebook> [output-dir]`
3. El script:
   - Limpia metadata interna (`jetTransient`) que rompe la exportación
   - Re-ejecuta el notebook completo en el entorno del repo
   - Exporta a HTML self-contained con `--embed-images`
   - Imprime la ruta del archivo generado
4. Compartir el `.html` — el receptor solo necesita un navegador

---

## Qué incluye el HTML generado

- Todas las gráficas Plotly: **completamente interactivas** (hover, zoom, pan, filtros)
- Todos los outputs de texto y tablas
- `plotly.js` embebido inline — sin dependencia de CDN
- Imágenes estáticas embebidas como base64
- Tamaño típico: 3-10 MB según cantidad de gráficas

---

## Checklist pre-exportación

- [ ] El notebook corre sin errores desde cero (`Kernel → Restart & Run All`)
- [ ] Cell 0 tiene fecha de análisis actualizada
- [ ] No hay credenciales ni datos PII en outputs visibles
- [ ] El notebook sigue el patrón de 4 celdas (`/notebook-cell-format`)

---

## Troubleshooting

**`missing export dependencies`** → correr `uv sync` para instalar `nbconvert` y `plotly`

**Plotly muestra `[Chart]` en vez de la gráfica** → asegurar que las celdas tengan
`fig.show()` y no solo `fig` como última expresión; o que `plotly` esté instalado

**El notebook falla al re-ejecutar** → exportar sin `--execute` editando el script
(quitar la flag); el HTML usará los outputs ya guardados en el `.ipynb`
