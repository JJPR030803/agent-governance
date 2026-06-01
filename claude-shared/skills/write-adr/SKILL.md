---
name: write-adr
description: Skill write-adr.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: write-adr

## When to use
Al documentar una decisión de arquitectura (Architecture Decision Record).
Invocar cuando se toma una decisión técnica significativa o se cambia una decisión anterior.

## Inputs required
- Título de la decisión (una línea)
- Contexto: problema que se resuelve
- Opciones consideradas (≥2)
- Decisión tomada y justificación
- Repos o componentes afectados

## Process
1. Determinar número secuencial del ADR: revisar `docs/adr/` para el siguiente número
2. Estructurar el ADR con el template estándar (MADR format)
3. Documentar opciones rechazadas con su trade-off
4. Identificar consecuencias positivas y negativas de la decisión
5. Listar archivos afectados por la decisión
6. Escribir `docs/adr/<NNN>-<slug>.md`

## Output format
`docs/adr/<NNN>-<slug>.md`:
```
# ADR <NNN>: <Título>

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-<n>

## Context
<Problema que motiva la decisión>

## Decision
<Decisión tomada>

## Options considered
### Opción A: <nombre> — Rechazada porque…
### Opción B: <nombre> — **Seleccionada**

## Consequences
### Positive
### Negative / Trade-offs

## Files affected
```

## Handoff
ADRs son escritos directamente por Claude (están dentro del alcance default).
Si la decisión implica cambios de código → Codex prompt adicional.
