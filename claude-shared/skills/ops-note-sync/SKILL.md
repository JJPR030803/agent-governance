---
name: ops-note-sync
description: Flujo operativo privado para sincronización manual de notas seguras con confirmación explícita y controles fail-closed.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta confirmación explícita del usuario, falla la carga cifrada o no se puede garantizar cleanup, detener y escalar."
---

# Skill: ops-note-sync

## When to use
Trigger canónico: `/ops-note-sync`.
También aplica cuando Juan pida actualizar una nota privada operativa y solicite flujo con confirmación previa.

## Requires
- Contexto contractual cargado (`.claude-shared/AGENTS.md`, `CLAUDE.md`, `policies/*`, `skills/INDEX.md`).
- Payload cifrado disponible en `payload.md.gpg`.
- GPG funcional en terminal (`gpg` con `--pinentry-mode loopback`).

## Process
1. Cargar instrucciones privadas desde payload cifrado con:
   `./.claude-shared/scripts/decrypt-skill-payload.sh .claude-shared/skills/ops-note-sync/payload.md.gpg`
2. Revisar el contenido descifrado en memoria/tmp efímero.
3. Mostrar borrador al usuario y pedir confirmación explícita antes de cualquier escritura.
4. Ejecutar operación atómica según instrucciones del payload.
5. Verificar cleanup de temporales (trap + shred) y cerrar.

## Guardrails
- Nunca persistir plaintext fuera de tmp efímero.
- Nunca guardar passphrase en variables o archivos.
- Si decrypt falla, abortar sin side-effects.
