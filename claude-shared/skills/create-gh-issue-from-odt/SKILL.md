---
name: create-gh-issue-from-odt
description: Skill create-gh-issue-from-odt.
version: 2026-05-20
applies-to:
  - claude-code
  - codex
  - junie
fail-closed: "Si falta contexto crítico, detener y pedir input a Juan antes de continuar."
---

# Skill: create-gh-issue-from-odt

## When to use
Al tener un reporte `.odt` con imágenes embebidas y texto descriptivo que deben publicarse
como GitHub Issues de tipo bug visual. Invocar con `/create-gh-issue-from-odt`.
Claude produce los borradores y los comandos; Juan ejecuta el posting.

## Prerequisitos del entorno
- `unzip`: para extraer imágenes embebidas del ODT (un ODT es un archivo ZIP)
- `soffice` (LibreOffice headless): para extraer texto — `soffice --version`
- `gh extension install drogers0/gh-image`: para subir imágenes al CDN de GitHub sin
  commitear — verificar con `gh extension list | grep gh-image`
- Si falta alguno → abortar y mostrar la instrucción de instalación exacta

## Inputs required
- Ruta al archivo `.odt` (relativa al repo root o absoluta)
- `owner/repo` de destino (ej. `owner/repo`)
- Labels adicionales separadas por coma (opcional; `bug` y `ux visual validation` se
  aplican siempre)

## Process
1. Verificar prerequisitos (`unzip`, `soffice --version`, `gh extension list | grep gh-image`);
   abortar con mensaje claro si falta alguno

2. Extraer imágenes embebidas del ODT — un ODT es un ZIP; las imágenes viven en `Pictures/`:
   ```bash
   unzip -o <archivo.odt> "Pictures/*" -d /tmp/odt-issue/
   ```
   Las imágenes quedan en `/tmp/odt-issue/Pictures/` con nombres como `100002010000...png`

3. Extraer texto estructurado del ODT:
   ```bash
   soffice --headless --convert-to txt:Text --outdir /tmp/odt-issue/ <archivo.odt>
   ```
   El texto generado asocia el contenido escrito a cada sección del documento

4. Correlacionar texto e imágenes — leer el `content.xml` del ODT para mapear qué texto
   rodea a cada imagen (`<draw:image>` referencia el archivo de `Pictures/`) y así saber
   qué texto corresponde a cada imagen

5. Por cada imagen + texto asociado:
   a. Subir la imagen al CDN de GitHub (sin commitear):
      ```bash
      gh image upload /tmp/odt-issue/Pictures/<imagen> --repo owner/repo
      ```
   b. Capturar la URL markdown devuelta
   c. Elaborar descripción detallada: combinar el texto extraído + análisis de la imagen
      (qué muestra, qué problema visual evidencia, componente/pantalla afectada,
      comportamiento esperado vs observado)
   d. Componer borrador de issue en `qa/reports/gh-issue-<slug>-<n>-<YYYY-MM-DD>.md`

6. Producir un comando `gh issue create` por cada issue compuesto

7. Listar el comando de limpieza de temporales; Claude **no lo ejecuta**

## Formato del issue (fijo)

Labels siempre presentes: `bug`, `ux visual validation`

```markdown
## Descripción

<texto extraído del ODT correspondiente a esta imagen>

## Evidencia visual

![evidencia](<URL CDN GitHub>)

## Detalle

<descripción elaborada por Claude: componente afectado, comportamiento observado,
comportamiento esperado, severidad visual estimada>

## Pasos para reproducir

<derivados del texto del ODT si están presentes; omitir sección si no hay información>
```

## Output format

Por cada imagen en el ODT, un archivo:
```
qa/reports/gh-issue-<slug>-<n>-<YYYY-MM-DD>.md
```

Output al usuario al finalizar:
```
Issues preparados: <N> a partir de <archivo.odt>

Issue 1 — qa/reports/gh-issue-<slug>-1-<fecha>.md
  Imagen subida: ![evidencia](https://github.com/.../assets/...)
  Comando:
    gh issue create \
      --repo owner/repo \
      --title "<título derivado del texto>" \
      --body-file qa/reports/gh-issue-<slug>-1-<fecha>.md \
      --label "bug,ux visual validation"

Issue 2 — ...

Limpieza (opcional):
  rm -rf /tmp/odt-issue/
```

## Handoff
Claude produce los borradores y los comandos `gh issue create`. **Juan ejecuta** el posting.
Claude **no postea** directamente en GitHub.
Si el ODT contiene PII (nombres, correos, CURP, NSS) → advertir y rutear a
`qa/private/security-findings/<fecha>-<slug>.md` en lugar de Issues públicos.
