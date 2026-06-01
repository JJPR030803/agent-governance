---
name: analyze-data-insights
description: Skill analyze-data-insights.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: analyze-data-insights

## When to use
Al interpretar un reporte `.txt` generado por `ml_data.sentry.reporter` + `interpreter`.
Invocar con `/analyze-data-insights` o cuando el usuario comparte un `findings/*.txt` de Sentry analytics
y necesita una lectura ejecutiva para stakeholders sin background técnico.

## Inputs required
- Ruta al archivo `findings/<nombre>.txt` generado por el notebook
- Contexto del negocio: ¿qué decisión soporta este análisis? (deploy, incidente, planning)

## Umbrales de referencia para diagnóstico rapido

| Métrica | Umbral | Interpretación |
|---|---|---|
| p95 latencia | > 2,000 ms | El usuario percibe la app como lenta |
| p99 / p95 | > 5x | Alta varianza — el servicio es impredecible |
| z-score anomalía | > 3σ | Investigar como posible incidente |
| Trace max_span | > 5,000 ms | Experiencia de usuario degradada |
| SQL p95 | > 500 ms | Query candidata a índice o refactor |
| Frontend externo | > 300 ms acumulado | Terceros penalizando la carga |

## Process

1. Leer el `.txt` completo — identificar cuántas secciones tiene y su estructura
2. Por cada sección aplicar el umbral correspondiente de la tabla de arriba
3. Identificar los 3 hallazgos más críticos ordenados por impacto en usuario final
4. Para anomalías: correlacionar fechas con deploys o incidentes conocidos si el usuario los menciona
5. Para SQL lento: buscar patrones N+1 (misma tabla, count alto, p95 bajo → muchas queries pequeñas)
6. Redactar sección `HALLAZGOS PARA STAKEHOLDERS` en español no técnico:
   - Quién se ve afectado (usuarios de qué servicio / funcionalidad)
   - Cuánto están esperando en términos reales (segundos, no ms)
   - Qué es urgente vs qué es mejora de calidad
   - Una recomendación accionable por hallazgo crítico

## Reglas de redacción para no técnicos

- No usar: p95, p99, z-score, desviación estándar, percentil, latencia, span, trace
- Sí usar: "1 de cada 20 usuarios", "en horas pico", "la pantalla tarda X segundos en cargar"
- Si hay un problema claro, nombrarlo directamente — no suavizarlo
- Máximo 3 bullets de hallazgos críticos + 1 párrafo de contexto

## Output format

Agregar al final del `.txt` existente:

```
==============================
HALLAZGOS PARA STAKEHOLDERS
Fecha de análisis: YYYY-MM-DD
==============================

Resumen ejecutivo:
  <1 párrafo en lenguaje simple>

Los 3 problemas más importantes:
  1. <servicio/funcionalidad> — <impacto en usuario> — <recomendación>
  2. ...
  3. ...

Lo que está funcionando bien:
  - <servicio> responde en menos de X segundos en el 95% de los casos
  - ...

Próximo paso sugerido:
  <una acción concreta, quién la haría, cuándo>
```

## Handoff
- Si el análisis requiere cruzar con datos de negocio (tickets, usuarios activos) → pedir al usuario
- Si se identifican anomalías graves → sugerir abrir un bug report con `/create-gh-issue-from-odt`
- Reporte de seguridad o PII en los datos → activar `/pii-audit` antes de continuar
