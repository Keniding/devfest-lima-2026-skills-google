# 05 · Riesgos observados y plan B

Todo lo de esta lista **ocurrió realmente** durante la preparación (2026-12-18, Windows 11, Python 3.12.6, uv 0.9.21, Node 24.1.0).

| # | Qué pasó | Causa (verificada) | Qué hacer en el taller |
|---|---|---|---|
| 1 | **Gemini CLI 0.72.0 falló**: *"This client is no longer supported for Gemini Code Assist for individuals… migrate to the Antigravity suite"* | Desde el 18-jun-2026 Gemini CLI dejó de servir a cuentas personales (AI Pro/Ultra/Code Assist gratuito). Mantenerlo requiere cuenta Enterprise o API key de pago. Un mantenedor de Google lo confirma en el issue #28229 (1-jul-2026). Además `~/.gemini/settings.json` tenía `oauth-personal`, que ignora `GEMINI_API_KEY` | **No uses Gemini CLI como agente de la demo.** Usa **Antigravity CLI (`agy`)**, ya instalado y validado ([07](07-antigravity-cli.md)), o Claude Code |
| 2 | `gemini-flash-latest` → **404** con `google-genai 3.12` | El SDK 3.x usa API `v1` por defecto; el alias solo existe en `v1beta` ("not found for API version v1") | Con SDK 3.x usa IDs concretos (`gemini-4-hydrogen`, `gemini-3.5-flash`). El codelab de ADK fija `google-adk==2.2.0`, que trae `google-genai 2.34`, y ahí el alias sí funcionó |
| 3 | **503 UNAVAILABLE / 504 DEADLINE_EXCEEDED** intermitentes | Alta demanda del modelo ("experiencing high demand") | Código con `timeout` y `HttpRetryOptions` (ver `demos/gemini-api-run/main.py`). Tener un 2º modelo listo. Con 100+ personas compartiendo cuota, **cada asistente debe usar su propia key** |
| 4 | `npx skills install github.com/google/skills` **instaló 207 skills sin preguntar** en mi carpeta | En un entorno de agente la CLI instala en modo no interactivo y sin filtro; el blog de Google usa ese comando, el README usa `add` | Usa siempre `npx skills add google/skills -s <skill> -a <agente>` (explícito). Ejecuta `--list` primero |
| 5 | `skills add` y `skills install` dan resultados distintos en documentación | Blog (22-abr-2026): `npx skills install github.com/google/skills`. README actual: `npx skills add google/skills`. Ayuda de la CLI lista **`add`** | Enseña `add` |
| 6 | `google-genai>=3.8` no instala con `requires-python >=3.10` | Esa versión exige Python ≥3.11 | `requires-python = ">=3.11"` en proyectos con skill `gemini-api`. ADK 2.2.0 sí admite 3.10 |
| 7 | Última `google-adk` en PyPI es **2.17.1** (exige ≥3.11); el codelab fija **2.2.0** | Codelab sin actualizar | Usamos 2.2.0 (la del codelab, probada). Subir a 2.17.1 [NO VERIFICADO] no se probó |
| 8 | `adk web` listó la carpeta `docs` como agente | `adk web` trata **cada subcarpeta** como app | Ejecuta `adk web agents` (carpeta que solo contiene agentes) [OK] |
| 9 | Gemini CLI pidió confiar la carpeta en modo headless | Protección de *trusted folders* (las skills del workspace pueden ejecutar cosas) | No la desactives en máquinas ajenas |
| 10 | Mi máquina mostró skills de `~/.agents/skills` (neon, aws…) | Las skills **de usuario** se suman a las del proyecto | Prepara un perfil limpio o muestra `skills list` antes de la demo |
| 11 | `skills.google` no es renderizable por herramientas de texto | Páginas dinámicas | Los datos de cursos salen de resúmenes de páginas; [NO VERIFICADO] verifica en vivo con tu cuenta |
| 12 | ADK Blogger: **`429 RESOURCE_EXHAUSTED`** | La key es free tier: `GenerateRequestsPerMinutePerProjectPerModel-FreeTier`, **5 solicitudes/min/modelo** (dato del propio error). El agente hace >10 llamadas por tema | No lo uses como demo central con keys gratuitas. Con créditos de GCP (Vertex AI, ADC) el límite es otro ([NO VERIFICADO]) |

| 13 | `429` por **cuota diaria** del free tier | El error del servicio indica `GenerateRequestsPerDayPerProjectPerModel-FreeTier` con `quotaValue: 20`: **20 solicitudes por día por modelo** (y 5 por minuto). Mis pruebas agotaron `gemini-4-hydrogen` el 2026-12-19; `retryDelay` ~4236 s | Cada asistente con su propia key y pocas llamadas. Cada modelo tiene cuota propia: `gemini-3.5-flash-lite` seguía disponible. Claude Code y `agy` no usan esta cuota |

## Plan B si falla la red o el modelo
1. Tener **pre-grabadas** (o capturas de) las salidas de `docs/03-casos.md`.
2. `demos/ab-gemini-api/` y `demos/own-skill/` ya contienen las skills instaladas: se pueden mostrar sin descargar nada.
3. Si el modelo devuelve 503, mostrar el log de herramientas (qué skill se activó) — eso es lo que se enseña, no la prosa.

## Pendiente antes de subir al escenario ([NO VERIFICADO])
- `agy login` interactivo y la TUI (`/skills`): en esta máquina ya había sesión; en la de cada asistente no se sabe. Prueba `agy login --status`.
- Hacer en vivo, con una cuenta nueva, el flujo de **skills.google** (registro, GEAR, créditos).
- Probar con el **WiFi del evento** `npx skills add` (clona ~2 000 archivos de GitHub).
