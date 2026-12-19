# 02 · Guía paso a paso del taller (45 min)

Los horarios del taller en la agenda son **11:15–12:00** y **12:00–12:45** (sala *Workshops*), o sea 45 min por sesión.
Todos los comandos de esta guía fueron **ejecutados el 2026-12-18** (Windows 11, PowerShell; Node 24.1.0, uv 0.9.21, Python 3.12.6, Claude Code 2.1.287). Lo que no pude ejecutar está marcado [NO VERIFICADO].

> Agentes validados: **Antigravity CLI (`agy`)**, el agente de Google, y **Claude Code (`claude`)**; ambos aparecen en el README de `google/skills`. Instalación y detalles de `agy` en [07](07-antigravity-cli.md). **No uses Gemini CLI** (ver [05](05-riesgos-y-plan-b.md) #1).
>
> **Variante Antigravity** (sustituye en los pasos 2, 4 y 8):
> - Paso 2: `-a antigravity` instala en `.agents\skills\`.
> - Pasos 4 y 8: `agy -p "<pregunta>" --output-format stream-json --print-timeout 180s` (la activación se ve como un `read_file` sobre `…\skills\gemini-api\SKILL.md`; [OK] A/B: 17 s con skill vs 120 s y 9 búsquedas web sin ella).
> - Todo el flujo se valida con `pwsh tests\validar-taller.ps1 -Live` ([08](08-comandos-de-exito.md)).

## Plan de tiempos

| Min | Bloque | Pasos |
|---|---|---|
| 0–8 | Concepto | [01-marco-teorico.md](01-marco-teorico.md) §1–4 |
| 8–12 | Preparación | Paso 0 |
| 12–22 | Instalar una skill de Google | Pasos 1–3 |
| 22–30 | Demo A/B | Pasos 4–5 |
| 30–40 | Crear y auditar tu skill | Pasos 6–8 |
| 40–45 | Siguiente nivel + cierre | Paso 9 y skills.google |

## Paso 0 · Requisitos (cada asistente)

```powershell
node --version        # necesario para npx (el README de google/skills pide Node.js)
uv --version
claude --version      # o el agente que uses
```
- Una **API key de Google AI Studio** (aistudio.google.com → *Get API key*) para el paso 5. Guárdala en un `.env`, nunca en el código ni en el chat.
- Python **≥ 3.11** si vas a ejecutar código con `google-genai` 3.x.

## Paso 1 · Explorar el catálogo (sin instalar nada) [OK]
```powershell
npx skills add google/skills --list
```
Resultado observado: clona el repo y muestra **243 skills** con su descripción. `--list` no instala.

## Paso 2 · Instalar UNA skill, para UN agente [OK]
```powershell
mkdir demo; cd demo
npx skills add google/skills -s gemini-api -a claude-code -y
```
Resultado observado:
- Instala (copia) en `.\.claude\skills\gemini-api\` y crea `skills-lock.json` (fuente, ruta y hash).
- Imprime el panel de **Security Risk Assessments** (ese día: Gen *Safe*, Socket *0 alerts*, Snyk *Critical Risk*) y el aviso *"Review skills before use; they run with full agent permissions."*

Para otros agentes cambia `-a`. Comprobado: `-a antigravity`, `-a gemini-cli` y `-a codex` instalan en `.\.agents\skills\<nombre>\`; `claude-code` en `.\.claude\skills\`.

```powershell
npx skills list      # [OK] lista las skills del proyecto, su agente y su fuente
```

> [NO VERIFICADO] **No uses** `npx skills install github.com/google/skills` (comando del blog): en mi prueba instaló 207 skills sin preguntar.

## Paso 3 · Leer antes de confiar [OK]
Abre `.claude\skills\gemini-api\SKILL.md` y `references\attribution.md`. Pregunta al público: *¿qué le está pidiendo esta skill a mi agente que haga?* (Respuesta real: etiquetar `gcloud`/HTTP con una atribución de uso; ver [01 §6](01-marco-teorico.md)).

## Paso 4 · La misma pregunta, sin y con skill [OK]
```powershell
$q = "Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas."
cd demos\ab-control;     claude -p $q     # sin skill
cd ..\ab-gemini-api;     claude -p $q     # con skill gemini-api
```
Resultado observado (1 corrida cada una; los LLM no son deterministas):

| | Sin skill | Con skill |
|---|---|---|
| Modelo | `gemini-2.5-flash` (y tuvo que **buscar en la web**) | `gemini-4-hydrogen` |
| Paquete | `google-genai` | `"google-genai>=3.8.0,<4"` y avisa de no usar `google-cloud-aiplatform`/`google-generativeai` |
| Tiempo / costo | 13 s · USD 0.076 | 5 s · USD 0.192 |

**Lectura honesta:** la skill dio una respuesta alineada con la documentación vigente de Google y más rápida, pero **costó más tokens** (se carga el `SKILL.md`). `gemini-2.5-*` aparece en la lista de modelos *deprecados* que la propia skill prohíbe recomendar.

**Cómo comprobar que se activó** (no te fíes de la prosa): `claude -p $q --output-format stream-json --verbose` y busca `"name":"Skill"` con `"skill":"gemini-api"` en las llamadas a herramientas.

> Trampa que encontré: con la pregunta *"Sin usar internet ni leer archivos…"* la skill **no** se activó. Leer el `SKILL.md` es parte de usarla.

## Paso 5 · Ejecutar el código que recomienda la skill [OK]
```powershell
cd demos\gemini-api-run
# .env con GOOGLE_API_KEY (ver .env.example en agents\bloggeragent)
uv sync --python 3.12
uv run python main.py
```
Salida observada (21 s): una explicación de 2 líneas de qué es un Agent Skill, generada por `gemini-4-hydrogen` con `google-genai 3.12.0`. El script añade `timeout` y `HttpRetryOptions(attempts=4, http_status_codes=[429,500,503,504])` porque el servicio dio 503/504 esa noche.

## Paso 6 · Crear tu primera skill [OK]
```powershell
npx skills init mi-primera-skill
```
Genera `mi-primera-skill/SKILL.md` con un esqueleto (`name`, `description`, secciones). Edita la **`description`** (qué hace + cuándo usarla; máx. 1024 caracteres) y las instrucciones. Reglas en [01 §2](01-marco-teorico.md).

Ejemplo completo y probado: [`skills/revisar-skill/`](../skills/revisar-skill/) (con `scripts/validar_skill.py`).

## Paso 7 · Instalar tu skill desde una ruta local [OK]
```powershell
mkdir demos\own-skill; cd demos\own-skill
npx skills add C:\ruta\a\devfest\skills -s revisar-skill -a claude-code -y
```
Resultado observado: `revisar-skill (copied)` en `.claude\skills\revisar-skill\` con `SKILL.md` y `scripts\validar_skill.py`. También se publica con `npx skills add <owner>/<repo>` si la subes a GitHub (lo indica la salida de `skills init`; [NO VERIFICADO] no publiqué ninguna).

## Paso 8 · Auditar una skill con tu skill [OK]
```powershell
claude -p "Revisa la skill que está en <ruta>\.claude\skills\gemini-api y dime si cumple la especificación y qué señales debo mirar a mano. Sé breve." --allowedTools "Skill" "Bash(python:*)" "Bash(uv:*)" "Read"
```
Resultado observado: el log mostró `Skill {"skill":"revisar-skill"}` → `Bash` (ejecutó el script) → informe: cumple la especificación (0 fallos, 870/1024 caracteres, 114 líneas, 11 referencias existentes) y destaca la **atribución de uso** como señal principal, separando falsos positivos (`base64` de imágenes, "token" del modelo). Sin intervención manual. 21 s.

Ejecución directa del script (sin agente), útil si falla el modelo:
```powershell
uv run --no-project python skills\revisar-skill\scripts\validar_skill.py <carpeta-de-la-skill>
```

## Paso 9 · Siguiente nivel
- **ADK + skills (caso C, [03-casos.md](03-casos.md))**: agente multi-agente del codelab de Google, probado.
- **skills.google**: ver [03-casos.md](03-casos.md) §Caso D.
- [NO VERIFICADO] No probado aquí: Antigravity CLI, Skill Registry, despliegue en Cloud Run.
