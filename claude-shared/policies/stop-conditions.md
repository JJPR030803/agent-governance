# Stop Conditions — Agentes de IA

Detener ejecución y pedir input a Juan cuando ocurra cualquiera:

1. Falta un dato contractual marcado como `TODO(juan):`.
2. El task requiere escribir fuera de rutas permitidas por modo activo.
3. Se detecta PII en contexto público o salida que iría a Issues/chat externo.
4. Hay contradicción entre `AGENTS.md` de repo y `policies/*.md`.
5. Se solicita push, merge o PR sin autorización explícita de Juan.
6. La evidencia es insuficiente para decidir sin riesgo de regresión.

Regla fail-closed:
Si hay duda de seguridad, alcance o permisos, **no ejecutar** y escalar.
