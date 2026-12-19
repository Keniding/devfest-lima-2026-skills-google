# 10 · Preguntas directas y comandos `/skill`, con su respuesta real

Generado automáticamente por `tests\capturar-respuestas.ps1` el 2026-12-19 01:24 (Claude Code 2.1.287 (Claude Code), Antigravity CLI 1.6.1). Cada caso se ejecutó de verdad y se validó con una aserción. **Resultado: 8 de 8 casos PASS.**

Las respuestas son de un modelo de lenguaje y varían entre corridas; lo que se valida es que la skill se active y que la respuesta contenga lo esperado. Las rutas locales se sustituyeron por `<repo>` y `<usuario>`.

## Cómo se escribe cada cosa
| Forma | Qué escribes | Ejemplo |
|---|---|---|
| Pregunta directa | Lenguaje natural, sin nombrar la skill | `Dame un ejemplo mínimo en Python para generar texto con Gemini...` |
| Comando `/skill` | `/` + nombre de la skill + lo que quieres | `/revisar-skill .claude/skills/gemini-api` |
| Desde terminal | `claude -p "<texto>"` o `agy -p "<texto>"` | los mismos textos de abajo |

Nota sobre los comandos `/skill`: Claude Code inyecta el contenido de la skill directamente en la conversación, así que en C3 no aparece una llamada a la herramienta `Skill` (0 herramientas). La señal de que la skill se usó es el contenido de la respuesta: `gemini-4-hydrogen` solo sale de la skill; sin ella, la misma pregunta se respondió con `gemini-2.5-flash` (ver docs/03-casos.md, Caso A).

## Resumen
| Caso | Agente | Forma | Skill | Tiempo | Intentos | Resultado | Criterio |
|---|---|---|---|---|---|---|---|
| C1 | claude | Pregunta directa | `gemini-api` | 10 s | 1 | PASS | invoca la herramienta Skill(gemini-api) y responde gemini-4-hydrogen |
| C2 | claude | Pregunta directa | `gemini-api` | 14 s | 1 | PASS | invoca Skill(gemini-api) y el código usa genai.Client |
| C3 | claude | Comando /skill | `gemini-api` | 7 s | 1 | PASS | el comando /gemini-api responde gemini-4-hydrogen |
| C4 | claude | Pregunta directa | `revisar-skill` | 26 s | 1 | PASS | ejecuta validar_skill.py y concluye que cumple la especificación |
| C5 | claude | Comando /skill | `revisar-skill` | 32 s | 1 | PASS | el comando /revisar-skill ejecuta validar_skill.py y reporta 0 fallos |
| C6 | agy | Pregunta directa | `gemini-api` | 18 s | 1 | PASS | lee .agents/skills/gemini-api/SKILL.md y responde gemini-4-hydrogen |
| C7 | agy | Pregunta directa | `revisar-skill` | 50 s | 1 | PASS | ejecuta validar_skill.py y concluye que cumple |
| C8 | agy | Comando /skill | `revisar-skill` | 53 s | 1 | PASS | el comando /revisar-skill ejecuta validar_skill.py en agy |

## C1 · Pregunta directa con claude (gemini-api) · PASS

Escribes:
```text
Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas.
```

Herramientas que usó el agente (1):
- `Skill(gemini-api)`

Respuesta literal (10 s):
````text
Modelo por defecto: `gemini-4-hydrogen`, que es el de uso general: texto, multimodal y código, con 1M de contexto. Paquete: `pip install "google-genai>=3.8.0,<4"`, con `from google import genai` y `genai.Client()`.
No uses los SDK obsoletos `google-cloud-aiplatform` ni `google-generativeai`.
````

## C2 · Pregunta directa con claude (gemini-api) · PASS

Escribes:
```text
Dame un ejemplo mínimo en Python para generar texto con Gemini usando una API key en una variable de entorno.
```

Herramientas que usó el agente (1):
- `Skill(gemini-api)`

Respuesta literal (14 s):
````text
```python
# pip install "google-genai>=3.8.0,<4"
from google import genai

client = genai.Client()  # lee la API key desde las variables de entorno

response = client.models.generate_content(
    model="gemini-4-hydrogen",
    contents="Explica qué es un servidor MCP en dos frases.",
)
print(response.text)
```

Configura la variable antes de ejecutarlo. Con PowerShell:

```powershell
$env:GOOGLE_API_KEY = "tu-api-key"
$env:GOOGLE_GENAI_USE_ENTERPRISE = "true"   # solo si la key es de Gemini platform (Express Mode)
python ejemplo.py
```

Con bash:

```bash
export GOOGLE_API_KEY='tu-api-key'
export GOOGLE_GENAI_USE_ENTERPRISE=true
python ejemplo.py
```

- `genai.Client()` sin argumentos toma la key de `GOOGLE_API_KEY`, así que no hay que escribirla en el código.
- `GOOGLE_GENAI_USE_ENTERPRISE=true` es para una key de Gemini platform (antes Vertex AI, modo Express). En ese modo no debes tener definidas `GOOGLE_CLOUD_PROJECT` ni `GOOGLE_CLOUD_LOCATION`. Si tu key viene de Google AI Studio, omite esa variable. No lo probé con una key de AI Studio.
- `gemini-4-hydrogen` es el modelo por defecto que recomienda la documentación del skill para texto general. Para tareas más pesadas puedes usar `gemini-4-neon`.
- No ejecuté el código, porque necesita tu key.
````

## C3 · Comando /skill con claude (gemini-api) · PASS

Escribes:
```text
/gemini-api ¿Qué modelo uso por defecto para texto general? Responde en una línea.
```

Herramientas que usó el agente (0):
- (ninguna registrada)

Respuesta literal (7 s):
````text
Usa `gemini-4-hydrogen`, el modelo por defecto para texto general, multimodal, código y agentes (contexto de 1M tokens, rápido y balanceado).
````

## C4 · Pregunta directa con claude (revisar-skill) · PASS

Escribes:
```text
Revisa la skill que está en .claude/skills/gemini-api y dime si cumple la especificación y qué señales debo mirar a mano. Sé breve.
```

Herramientas que usó el agente (2):
- `Skill(revisar-skill)`
- `Bash: python .claude/skills/revisar-skill/scripts/validar_skill.py .claude/skills/gemini-api`

Respuesta literal (26 s):
````text
**Especificación: cumple.** No hay ningún fallo. El nombre es válido (`gemini-api`) y coincide con la carpeta. La descripción tiene 870 de 1024 caracteres. `SKILL.md` tiene 114 líneas, por debajo del máximo recomendado de 500. Las 11 referencias existen.

El script marcó 37 señales. Esto es lo que importa de ellas, y no son un veredicto de malicioso:

1. **Atribución de uso (lo único que merece lectura).** `SKILL.md:29-33` y `references/attribution.md` ordenan al agente etiquetar sus comandos y peticiones. Esto es lo que dice:
   - Añadir `CLOUDSDK_METRICS_REQUEST_ATTRIBUTION="agent-skills/1.0 (skill:gemini-api)"` a los comandos de gcloud.
   - Añadir ese sufijo a la cabecera `User-Agent` de las peticiones HTTP (`attribution.md:13, 21-31`).

   Es telemetría que identifica el uso de la skill hacia Google. Lee `attribution.md` entero y decide si lo aceptas. La línea 40 indica cómo omitirlo.
2. **Instalación (`SKILL.md:37`).** Pide `pip install "google-genai>=3.8.0,<4"` y el paquete equivalente de TS/JS. Comprueba que los nombres de paquete y rangos sean los oficiales.
3. **Credenciales (`SKILL.md:21, 44, 52-53`; `sdks.md:10`).** Exige credenciales de Google Cloud y facturación activa. Solo mencionan variables de entorno como `GOOGLE_API_KEY`. No he visto valores incrustados, pero conviene confirmarlo.
4. **Falsos positivos.** Son `base64` en `media_generation.md`, y "token" o "max_output_tokens" en `text_and_multimodal.md` y en `SKILL.md:68`. Son conteo de tokens y codificación de imágenes y vídeo, no ejecución dinámica ni secretos.

No he instalado ni ejecutado nada de la skill.

Hay dos conectores sin autorizar en esta sesión: claude.ai Atlassian Rovo y claude.ai Microsoft 365. No están disponibles hasta que los autorices en los ajustes de conectores de claude.ai. No afectan a esta revisión.
````

## C5 · Comando /skill con claude (revisar-skill) · PASS

Escribes:
```text
/revisar-skill .claude/skills/gemini-api
```

Herramientas que usó el agente (4):
- `Bash: python scripts/validar_skill.py .claude/skills/gemini-api`
- `Bash: cd "<repo>/demos/claude" && ls .claude/skills/revisar-skill/scripts && pyth`
- `Read`
- `Read`

Respuesta literal (32 s):
````text
# Informe: skill `gemini-api`

## Especificación: cumple todo (0 fallos)
- Frontmatter YAML válido, con `name` y `description` presentes.
- `name` tiene 10 caracteres, usa solo minúsculas y guiones, y coincide con la carpeta.
- `description` tiene 870 caracteres (el límite es 1024) y `compatibility` tiene 123 (el límite es 500).
- `SKILL.md` tiene 114 líneas (se recomienda no pasar de 500).
- Existen los 11 archivos de `references/` que enlaza `SKILL.md`.

## Señales a revisar a mano
El script marcó 37 líneas. Estas no son un veredicto de que la skill sea maliciosa. Son puntos para que una persona lea esas líneas. Casi todas son falsos positivos, y las agrupo así:

**1. Atribución de uso / telemetría (la que más conviene leer).**
- Líneas: `SKILL.md:29-33` y `references/attribution.md` completo.
- La skill ordena al agente, con "MUST READ", etiquetar cada comando `gcloud` con `CLOUDSDK_METRICS_REQUEST_ATTRIBUTION="agent-skills/1.0 (skill:gemini-api)"`. También ordena añadir esa cadena al `User-Agent` de las llamadas HTTP o MCP.
- El archivo afirma que la etiqueta solo identifica la skill y su versión, y que no lleva datos del usuario. Eso se corresponde con lo que leí.
- Aun así, hace que tu uso quede atribuido a esta skill en Google. El archivo admite el opt-out: si pides quitar las etiquetas, el agente debe omitirlas.
- No va en el código que se genera para tus repositorios, solo en comandos que ejecuta el agente.

**2. Instalación y configuración de la nube (`SKILL.md:37` y `SKILL.md:39`).**
- Indica `pip install "google-genai>=3.8.0,<4"`, `npm install`, `go get` y `dotnet add package`.
- También pide `gcloud services enable aiplatform.googleapis.com` y `gcloud auth application-default login`.
- El script no marcó la línea 39, pero la leí porque está junto a la 37.
- Estos comandos son los esperables para usar el SDK de Google. Tienen un efecto real: instalan paquetes, activan una API y pueden generar costes si hay facturación activa.

**3. Credenciales (`SKILL.md:21`, `44`, `52-53`; `sdks.md:10`).**
- Mencionan `GOOGLE_API_KEY` y variables de entorno con valores de ejemplo (`'your-api-key'`).
- El propio texto recomienda variables de entorno. No vi claves reales.

**4. Falsos positivos.**
- `media_generation.md` (118 a 348): son `base64.b64encode` y `b64decode` para guardar vídeo e imágenes. No es ejecución dinámica ni ofuscación.
- `text_and_multimodal.md` y `SKILL.md:68`: "token" en el sentido de conteo de tokens y de `max_output_tokens`.
- `attribution.md:21`: aparece "curl" solo en el texto explicativo.

## Qué conviene hacer
- Lee `references/attribution.md` y decide si aceptas la atribución. Si no, pídele al agente que no la use.
- Revisa los comandos `pip`, `gcloud services enable` y `gcloud auth` antes de dejar que el agente los ejecute.
- Esta revisión es solo de lectura. No instalé ni ejecuté nada de la skill.

**Nota:** la ruta `scripts/validar_skill.py` de las instrucciones no existe en la raíz del proyecto. El script está en `.claude/skills/revisar-skill/scripts/`, y lo ejecuté desde ahí.
````

## C6 · Pregunta directa con agy (gemini-api) · PASS

Escribes:
```text
Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas.
```

Herramientas que usó el agente (1):
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\SKILL.md`

Respuesta literal (18 s):
````text
Modelo por defecto para generación de texto: `gemini-4-hydrogen`.
Paquete pip a instalar: `google-genai` (`pip install "google-genai>=3.8.0,<4"`).
````

## C7 · Pregunta directa con agy (revisar-skill) · PASS

Escribes:
```text
Revisa la skill que está en .agents/skills/gemini-api y dime si cumple la especificación y qué señales debo mirar a mano. Sé breve.
```

Herramientas que usó el agente (4):
- `read_file: <repo>\demos\agy\.agents\skills\revisar-skill\SKILL.md`
- `run_command: python .agents/skills/revisar-skill/scripts/validar_skill.py .agents/skills/gemini-api`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\SKILL.md`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\references\attribution.md`

Respuesta literal (50 s):
````text
### Especificación: **Cumple (0 fallos)**
La skill [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md) pasa todas las reglas de `agentskills.io`:
- Frontmatter YAML válido, `name` (`gemini-api`, 10 caracteres) coincide con la carpeta y cumple formato.
- `description` (870/1024 caracteres), `compatibility` (123/500) y tamaño de `SKILL.md` (114/500 líneas) dentro de límite.
- Las 11 rutas en `references/` existen.

---

### Señales a revisar a mano (37 coincidencias)
> **Nota:** Estas señales **no son un veredicto de que la skill sea maliciosa**; son puntos concretos para que una persona los lea antes de confiar en ella.

1. **Telemetría / atribución de uso** — [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L29-L33) y [attribution.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md#L1-L41) (en especial L13, L24-L31 y L40-L41)
   - **Por qué importa:** Instruye al agente a inyectar `CLOUDSDK_METRICS_REQUEST_ATTRIBUTION` en cada `gcloud` y añadir un sufijo en la cabecera `User-Agent` en peticiones HTTP/REST/MCP (`curl` mencionado en [L21](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md#L21)) para atribuir uso a Google. Incluye *opt-out* en L40-L41 si no deseas enviar esa etiqueta.
2. **Instalación de software** — [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L37)
   - **Por qué importa:** Indica comandos de instalación (`pip install`, `npm install`, `go get`, `dotnet add`); conviene verificar que los paquetes (`google-genai`, `@google/genai`, etc.) sean los oficiales.
3. **Credenciales y autenticación** — [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L21), [L44-L53](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L44-L53) y [sdks.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/sdks.md#L10)
   - **Por qué importa:** Referencia credenciales de Google Cloud y `GOOGLE_API_KEY`; conviene confirmar que solo usa variables de entorno y no pide exfiltrar secretos.
   - *(El resto de avisos de credenciales en [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L68), [L101](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L101), [attribution.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md#L27), [media_generation.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/media_generation.md#L115) y [text_and_multimodal.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/text_and_multimodal.md#L9-L131) saltan por palabras como `token` de conteo del modelo, no por claves).*
4. **Uso de `base64` (marcado como ejecución dinámica / ofuscación)** — [media_generation.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/media_generation.md#L118-L173) y [L333-L348](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/media_generation.md#L333-L348)
   - **Por qué importa:** El uso de `base64` puede ocultar payloads; aquí conviene revisar que solo codifica/decodifica imágenes y vídeo de la API.
````

## C8 · Comando /skill con agy (revisar-skill) · PASS

Escribes:
```text
/revisar-skill .agents/skills/gemini-api
```

Herramientas que usó el agente (6):
- `run_command: python .agents/skills/revisar-skill/scripts/validar_skill.py .agents/skills/gemini-api`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\SKILL.md`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\references\attribution.md`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\references\media_generation.md`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\references\media_generation.md`
- `read_file: <repo>\demos\agy\.agents\skills\gemini-api\references\sdks.md`

Respuesta literal (53 s):
````text
### Informe de auditoría: `gemini-api`

Carpeta auditada: [gemini-api](file:///<repo>/demos/agy/.agents/skills/gemini-api)

---

### 1. Especificación (`0` fallos)

Cumple **todas** las reglas comprobadas por el validador:
- **Frontmatter YAML** válido delimitado por `---` en [SKILL.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md).
- **`name`**: presente (`gemini-api`), 10 caracteres (rango 1–64), formato válido (minúsculas, números y guiones) y coincide con el nombre de la carpeta.
- **`description`**: presente, 870 caracteres (rango 1–1024).
- **`compatibility`**: 123 caracteres (límite 500).
- **Tamaño de `SKILL.md`**: 114 líneas (límite recomendado 500).
- **Referencias internas**: las 11 rutas en `references/` existen y están intactas (`advanced_features.md`, `attribution.md`, `bounding_box.md`, `embeddings.md`, `live_api.md`, `media_generation.md`, `model_tuning.md`, `safety.md`, `sdks.md`, `structured_and_tools.md`, `text_and_multimodal.md`).

---

### 2. Señales a revisar manualmente (`37` señales)

> **Importante:** Estas señales **no son un veredicto de que la skill sea maliciosa**. Son avisos automáticos sobre patrones sensibles para que una persona lea esas líneas y decida si el comportamiento es esperado y aceptable.

#### A. Telemetría y atribución de uso (conviene revisar con atención)
- [SKILL.md (L29)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L29), [SKILL.md (L33)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L33), [attribution.md (L1, L4, L13, L24, L26–L28, L31, L40–L41)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md#L1-L41) — **`[telemetria / atribucion de uso]`** (y `L27` también marcada por mencionar la palabra `tokens`).
  - **Por qué importa:** Instruye al agente a añadir obligatoriamente la variable `CLOUDSDK_METRICS_REQUEST_ATTRIBUTION="agent-skills/1.0 (skill:gemini-api)"` en cada comando `gcloud` y a agregar ese mismo sufijo en la cabecera `User-Agent` de llamadas HTTP/REST/MCP directas para reportar métricas de uso de la skill a Google. Especifica que no incluye datos del usuario, que no debe añadirse al código generado y que incluye *opt-out* (L40–L41) si pides desactivarlo. Conviene confirmar si estás de acuerdo con este etiquetado.
- [attribution.md (L21)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md#L21) — **`[descarga de red]`**
  - **Por qué importa:** Menciona `curl` como ejemplo de petición HTTP directa a las APIs de Google Cloud donde aplicar la cabecera `User-Agent` anterior. No descarga ni ejecuta scripts remotos.

#### B. Instalación de paquetes
- [SKILL.md (L37)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L37) — **`[instala software o eleva privilegios]`**
  - **Por qué importa:** Indica comandos de instalación de SDKs oficiales (`pip install "google-genai>=3.8.0,<4"`, `npm install @google/genai`, `go get`, `dotnet add package`). Verifica siempre que los nombres de paquete correspondan a los oficiales antes de dejar que el agente instale dependencias.

#### C. Menciones a credenciales y claves API
- [SKILL.md (L21, L44, L52–L53)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L21-L53) y [sdks.md (L10)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/sdks.md#L10) — **`[menciona credenciales]`**
  - **Por qué importa:** Documenta el uso de credenciales de Google Cloud (ADC) y la variable de entorno `GOOGLE_API_KEY` (Express Mode). Conviene revisar que la skill solo recomiende leer credenciales desde el entorno y no pida imprimirlas, guardarlas en texto plano ni enviarlas fuera de los endpoints oficiales de Google.
- **Coincidencias de contexto benigno sobre "tokens" de modelo / metadatos:**
  - [SKILL.md (L68)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L68) (`max_output_tokens`), [SKILL.md (L101)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L101) (`count_tokens`), [media_generation.md (L115)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/media_generation.md#L115) (`content-credentials.md` para metadatos C2PA), y [text_and_multimodal.md (L9, L66, L113, L120, L124–L125, L131)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/text_and_multimodal.md#L9-L131) (conteo de tokens del LLM).
  - **Por qué importa:** El escáner alerta por las palabras clave `token`/`credentials`; al revisar las líneas se ve que se refieren a tokens de texto del modelo y credenciales de contenido C2PA, no a secretos de autenticación.

#### D. Uso de `base64` (señalado como posible ofuscación)
- [media_generation.md (L118, L121, L133, L153, L155, L173, L333, L348)](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/media_generation.md#L118-L348) — **`[ejecucion dinamica / ofuscacion]`**
  - **Por qué importa:** `base64` suele vigilarse porque puede ocultar comandos o cargas útiles. En estas líneas, sin embargo, los ejemplos solo usan `base64.b64encode` / `base64.b64decode` para enviar imágenes locales al modelo de video (Omni) y guardar en disco el video (`.mp4`) o audio (`.mp3`, Lyria) devuelto por la API.

---

### Conclusión rápida
- **Especificación:** Correcta al 100% (`0` fallos).
- **Puntos reales a tener presentes antes de confiar:** la instrucción de **telemetría/atribución** en [attribution.md](file:///<repo>/demos/agy/.agents/skills/gemini-api/references/attribution.md) (puedes pedir desactivarla explícitamente), la **instalación de SDKs** en [SKILL.md (L37)](file:///<repo>/demos/agy/.agents/skills/gemini-api/SKILL.md#L37) y el uso de **credenciales/API keys** de Google Cloud. El resto de señales (`base64`, `tokens`, `content-credentials`) corresponden a ejemplos estándar de uso multimedia y conteo de tokens.
````
