# Manejo de PII — [Your Project] QA Labs

## Marco legal
La **LFPDPPP** (Ley Federal de Protección de Datos Personales en Posesión de los Particulares)
rige el tratamiento de datos personales en México. TODO: describe your organization's PII scope,
lo que incluye categorías sensibles. El tratamiento requiere consentimiento, finalidad declarada,
y medidas de seguridad adecuadas.

## Categorías de PII en el sistema

| Categoría | Ejemplos | Sensibilidad |
|-----------|---------|-------------|
| Identificación oficial | INE/IFE (imagen y datos) | **Alta** |
| CURP | Número completo | **Alta** |
| RFC | Número completo | **Alta** |
| Datos de contacto | Nombre completo, dirección, teléfono | **Media** |
| Datos biométricos | Transcripciones de Whisper, video de entrevista | **Muy alta** |
| Datos laborales | CV, historial de empleo | **Media** |

## Reglas de almacenamiento
- **Nunca** en git (ningún repo, ninguna rama)
- **Nunca** en GitHub Issues (ni cifrado, ni redactado)
- **Nunca** en historial de chat hacia modelos externos (OpenAI, DeepSeek, etc.) sin redacción
- **Nunca** en logs de aplicación sin redacción
- Archivos de hallazgos van a `qa/private/security-findings/<fecha>-<slug>.md` (gitignored)

## Redacción en logs — patrones regex

```
# CURP
[A-Z]{4}\d{6}[HM][A-Z]{5}[A-Z0-9]\d  →  [CURP-REDACTED]

# RFC persona física
[A-Z]{4}\d{6}[A-Z0-9]{3}  →  [RFC-REDACTED]

# Teléfono MX
(\+52|52)?[\s\-]?1?[\s\-]?\(?\d{3}\)?[\s\-]?\d{3}[\s\-]?\d{4}  →  [TEL-REDACTED]
```

## Escalación de hallazgos
1. Claude escribe hallazgo en `qa/private/security-findings/<YYYY-MM-DD>-<slug>.md`
2. Claude recuerda a Juan escalar a **[SECURITY_CONTACT]** por canal privado

```
TODO(juan): definir canal privado de escalación con [SECURITY_CONTACT] (¿Slack DM? ¿Signal?)
```

3. No abrir Issue en GitHub
4. No mencionar detalles del hallazgo en PRs ni commits

## Pre-arm check
`pre-arm-todo-check.sh` bloquea `/pii-audit` si este archivo tiene `TODO(juan):` abiertos.
