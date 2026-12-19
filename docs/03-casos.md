# 03 · Casos con evidencia

Fecha de ejecución: 2026-12-18. Cada caso indica **qué se ejecutó, qué salió y qué NO se pudo comprobar**.

---

## Caso A · ¿Cambia una skill de Google la respuesta del agente? (A/B) [OK]

**Hipótesis:** con `gemini-api` instalada, el agente responde con la guía vigente de Google en lugar de su memoria.

**Montaje:** dos carpetas idénticas salvo por `.claude/skills/gemini-api` (`demos/ab-control` vs `demos/ab-gemini-api`). Misma pregunta, `claude -p`, registro de herramientas con `--output-format stream-json --verbose`.

**Resultado (1 corrida por brazo):**

| | Control | Con skill |
|---|---|---|
| Herramientas llamadas | `ToolSearch` + `WebSearch` | **`Skill {"skill":"gemini-api"}`** |
| Modelo recomendado | `gemini-2.5-flash` ("no pude confirmar si hay uno más nuevo") | `gemini-4-hydrogen` |
| SDK | `pip install --upgrade google-genai` | `pip install "google-genai>=3.8.0,<4"`, y no usar SDKs obsoletos |
| Tiempo / turnos / costo | 13 s · 3 · USD 0.076 | 5 s · 3 · USD 0.192 |

**Comprobación independiente:** la lista de modelos de una API key de AI Studio (`client.models.list()`) incluye `gemini-4-hydrogen` [OK], y el código recomendado se ejecutó con éxito (21 s) con `google-genai 3.12.0` [OK] (ver Paso 5 de la guía).

**Lecciones:**
1. La skill **sí cambió** la respuesta hacia información que el modelo base no tenía (el control recomendó un modelo que la propia skill califica de deprecado).
2. **No es gratis**: cargar el `SKILL.md` subió el costo ~2,5× en esta corrida.
3. Un primer intento con el prompt *"sin leer archivos"* **no activó** la skill: la activación depende de que el agente pueda y quiera leerla.
4. n = 1 por brazo. Es una demostración, no un benchmark; los LLM varían entre corridas.

**No verificado [NO VERIFICADO]:** que `gemini-4-hydrogen` sea la mejor opción para el caso de cada asistente; solo que existe y responde.

---

## Caso B · Mi propia skill: `revisar-skill` (crear, instalar, activar, auditar) [OK]

**Qué es:** una skill con `SKILL.md` + `scripts/validar_skill.py` que comprueba la especificación y marca señales de riesgo.

**Pruebas ejecutadas:**

| Entrada | Resultado |
|---|---|
| `skills/revisar-skill` (la propia) | 8 reglas OK; 7 señales (son los patrones de su propio código y texto: ruido esperado) |
| `gemini-api` de Google | Todas las reglas OK (name 10 car., descripción 870/1024, 114 líneas, 11 referencias existen); 37 señales a revisar a mano |
| Skill inválida a propósito (`Mala--Skill`, descripción vacía, referencia rota) | **5 fallos detectados**, exit code 1 |
| Scaffold de `npx skills init` | Todas OK |

**Instalada y usada por el agente** (Paso 7–8 de la guía): el log mostró `Skill → Bash`, y la respuesta final distinguió lo importante (la atribución de uso) de los falsos positivos (`base64` de imágenes, "token" del modelo).

**Límite honesto:** el script busca **patrones de texto**; no es un antivirus ni reemplaza leer la skill. Por eso el `SKILL.md` de `revisar-skill` obliga a decir que las señales "no son un veredicto".

---

## Caso C · Agente multi-agente con ADK (codelab oficial) [PARCIAL]

Codelab: *Build an AI Agent with Google ADK* ([FUENTE] 30 min). Código reproducido tal cual en `agents/bloggeragent/` con `google-adk==2.2.0`.

**Comprobado [OK]**
- `uv sync` instala `google-adk 2.2.0` (Python 3.12.6); `adk --version` → 2.2.0.
- El agente carga offline: raíz `Blogger` (LlmAgent) con dos herramientas, `RobustBlogPlanner` y `RobustBlogWriter` (cada una un `LoopAgent` de máx. 3 iteraciones).
- `adk web agents --port 8765` arranca y `GET /list-apps` devuelve `["bloggeragent"]` (con `adk web` en la raíz del repo devolvía también `docs`: ver [05](05-riesgos-y-plan-b.md) #8).
- **Ejecución con modelo real (parcial):** con `MODEL=gemini-3.5-flash` el agente raíz respondió y **llamó a la herramienta `RobustBlogPlanner` (42 s)**, es decir, la orquestación funciona. Inmediatamente después, el sub-agente recibió `503 UNAVAILABLE: This model is currently experiencing high demand`.

**NO comprobado [NO VERIFICADO] (causa identificada)**
- Que el flujo completo termine (outline → artículo → 3 títulos alternativos). Ninguna de mis corridas terminó:
  - 2026-12-18: 503/504 por alta demanda del servicio (`gemini-flash-latest`, `gemini-4-hydrogen`, `gemini-3.5-flash`).
  - 2026-12-19: **`429 RESOURCE_EXHAUSTED`**. El error del servicio indica `quotaId: GenerateRequestsPerMinutePerProjectPerModel-FreeTier`, `quotaValue: 5` → **5 solicitudes/min/modelo en free tier**. Con `PACED=1` (reintentos con espera de hasta 65 s, 10 intentos por llamada) esperé 601 s y siguió en 429.
  - Conclusión: con una key gratuita este agente (>10 llamadas por tema) **no es viable**. Hace falta una key con facturación o la vía Vertex AI/ADC del codelab con créditos de GCP ([NO VERIFICADO] no la probé).
- El despliegue a Cloud Run del codelab (requiere proyecto con facturación; no se probó).

**Observación de código (leída, no ejecutada) [NO VERIFICADO]:** en el código del codelab, los "checkers" devuelven `"ok"`/`"retry"` como texto pero el `LoopAgent` no tiene un mecanismo para salir antes (solo `max_iterations=3`), así que probablemente siempre ejecuta las 3 iteraciones. Es una hipótesis a confirmar con una corrida completa; no lo afirmes en el escenario sin comprobarlo.

**Riesgo para el taller:** cada tema consume decenas de llamadas al modelo (2 `LoopAgent` × hasta 3 iteraciones × 2 agentes). Con servicio saturado y muchas personas, **no lo uses como demo central**; es un extra.

---

## Caso D · Ruta de aprendizaje en skills.google [FUENTE] ([NO VERIFICADO] sin cuenta, sin ejecutar labs)

Datos leídos de las páginas (la plataforma es dinámica; verifica en vivo):

| Recurso | Dato leído |
|---|---|
| Curso **Build Agent Skills with Google** (`course_templates/1832`) | Intermedio · 2 h 15 min · ciclo completo de creación de skills (scaffolding local y pruebas → escalado y compartición con Antigravity, ADK y Skill Registry) · usa Google Agents CLI · hay *challenge labs* para saltar al *skill badge* |
| Ruta **Develop Agents with ADK** (`paths/3545`) | 6 actividades; badge con el challenge lab *Engineer AI Agents with ADK* |
| Lab **Get Started with ADK** (`catalog_lab/32017`) | 90 min; objetivos: arquitectura ADK, entorno local, agentes con herramientas, Dev UI/Python/CLI |
| Challenge lab **Engineer AI Agents with ADK** (`catalog_lab/34038`) | Intermedio · 90 min · escenario Cymbal Travel: arreglar 3 agentes (Google Search, esquemas JSON, pipeline multi-agente) y desplegar |
| **GEAR** | La portada dice "35 créditos mensuales para el aprendizaje práctico en Google Skills, sin costo para ti" |

**Discrepancias a resolver antes del taller [NO VERIFICADO]:**
- Una búsqueda describió *"Create Agent Skills with Google"* como otro curso; **no localicé su página**. Solo documento *Build*.
- El nivel del lab *Get Started with ADK* aparece como "Advanced" en la página y otra fuente lo daba como curso intermedio: confirma en pantalla.
- El costo en créditos de cada lab **no aparece** en el texto que pude leer. Lo de "5 créditos" que vi en un resumen de búsqueda **no lo pude confirmar**: no lo uses.
- Los créditos de GCP "que se les va a entregar" (mensaje de la organización) no están descritos en lo que leí; pregunta a los organizadores el mecanismo exacto.
