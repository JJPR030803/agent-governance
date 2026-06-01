---
name: verify-flow
description: Compila un flow.json grabado con flow-atlas, ejecuta el spec de Playwright generado, lee los screenshots resultantes y reporta el resultado paso a paso con evidencia visual. Usar cuando se quiera verificar si un flujo grabado sigue funcionando correctamente contra el entorno actual.
---

# verify-flow

Automatiza la verificación de un flujo grabado con flow-atlas: compila → ejecuta → analiza screenshots → reporta.

## Cuándo usar

- Verificar si un escalado/PR no rompió un flujo existente
- Validar checklist de QA de un issue de GitHub contra un flujo grabado
- Smoke test rápido de un flujo antes de mergear

## Flujo de ejecución

### 1. Resolver el flow.json

Si el usuario pasa un path directo, úsalo. Si pasa solo un nombre de flujo (ej. `my-app`), busca el run más reciente en `flow-atlas/output/`:

```bash
ls -t flow-atlas/output/ | grep "^<nombre>" | head -1
```

Confirma que el archivo existe antes de continuar.

### 2. Compilar

```bash
pnpm --dir flow-atlas atlas compile --flow <path-al-flow.json>
```

Si falla, reporta el error y detente. No continúes sin un spec válido.

### 3. Ejecutar el spec

```bash
pnpm --dir flow-atlas exec playwright test <path-al-spec.ts> --reporter=json 2>&1
```

Captura stdout completo. Si el comando falla con exit code != 0, es un fallo de test — igual continúa al análisis para reportar qué pasos fallaron.

### 4. Leer verify-report.json

El spec genera `verify-report.json` junto al spec. Léelo:

```bash
cat <run-dir>/verify-report.json
```

### 5. Analizar screenshots con visión

Los screenshots están en `<run-dir>/verify-screenshots/`. Para cada paso fallido (o todos si el usuario quiere análisis completo):

- Lee el PNG con Read
- Describe brevemente qué muestra: URL visible, componentes cargados, errores en pantalla
- Marca evidencia concreta: "el botón X no aparece", "la página muestra error 403", "la URL es /dashboard en lugar de /my-path"

### 6. Reportar

Genera un resumen estructurado:

```
## Resultado: PASS/FAIL — flujo <nombre> (<fecha del run>)

| Paso | Tipo       | Estado | Notas                        |
|------|------------|--------|------------------------------|
|  1   | navigation | ✓      |                              |
|  3   | navigation | ✗      | API /api/v1/my-resource ausente |
|  5   | click      | ✓      |                              |

**Screenshots analizados:** 5/5
**APIs verificadas:** X de Y presentes
**Errores de consola:** 0

### Evidencia por paso fallido
- Paso 3 (screenshot `03-navigation.png`): <descripción visual>
```

Si el usuario menciona un issue de GitHub, mapea los pasos al checklist del issue usando el URL del paso como referencia.

## Parámetros

- `--flow <nombre-o-path>` — nombre del flujo (busca el run más reciente) o path directo al flow.json
- `--issue <número>` — (opcional) número de issue de GitHub para mapear resultados al checklist
- `--all-screenshots` — (opcional) analizar visualmente todos los screenshots, no solo los fallidos

## Reglas

- Nunca edites el spec generado manualmente — si hay problemas de selectors, re-graba el flujo
- Si el spec no se puede compilar porque el flow.json es inválido, sugiere re-grabar el flujo
- Si storageState no existe (`flow-atlas/auth/storageState.json`), indica que el usuario debe ejecutar `pnpm atlas record` primero para guardar la sesión
- Los errores de consola del tipo `[webpack]` o extensiones del browser pueden ignorarse — solo reportar errores de la aplicación