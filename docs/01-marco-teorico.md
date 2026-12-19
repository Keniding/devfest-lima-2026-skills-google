# 01 · Marco teórico: Agent Skills

> Leyenda de evidencia: [OK] comprobado ejecutándolo en esta máquina (2026-12-18) · [FUENTE] leído en fuente oficial · [NO VERIFICADO].
> Fuentes completas en [06-fuentes.md](06-fuentes.md).

## 1. Qué es una Agent Skill

Una skill es **una carpeta con un archivo `SKILL.md`** que le da a un agente conocimiento o un procedimiento especializado. Es un formato abierto ([FUENTE] agentskills.io), no exclusivo de Google ni de Anthropic: Google lo describe como "a simple, open format for giving agents new capabilities and expertise" ([FUENTE] blog de Google Cloud, 22-abr-2026).

```
nombre-de-la-skill/
├── SKILL.md        # Obligatorio: metadatos (frontmatter YAML) + instrucciones (Markdown)
├── scripts/        # Opcional: código ejecutable
├── references/     # Opcional: documentación que se lee bajo demanda
└── assets/         # Opcional: plantillas, datos, imágenes
```

## 2. La especificación (agentskills.io) [FUENTE] [OK]

| Campo del frontmatter | ¿Obligatorio? | Regla |
|---|---|---|
| `name` | Sí | 1–64 caracteres; solo minúsculas, números y guiones; sin guion al inicio/fin; sin `--`; **igual al nombre de la carpeta** |
| `description` | Sí | 1–1024 caracteres; debe decir **qué hace y cuándo usarla** |
| `license` | No | Nombre de licencia o archivo incluido |
| `compatibility` | No | Hasta 500 caracteres (requisitos de entorno) |
| `metadata` | No | Mapa clave→valor libre |
| `allowed-tools` | No | Herramientas preaprobadas, separadas por espacio. **Experimental** |

[OK] Estas reglas están implementadas en [`skills/revisar-skill/scripts/validar_skill.py`](../skills/revisar-skill/scripts/validar_skill.py) y se probaron con una skill válida, una de Google y una inválida a propósito (detectó los 5 fallos esperados).

## 3. Divulgación progresiva (por qué las skills no saturan el contexto) [FUENTE]

La especificación define tres niveles de carga:

1. **Metadatos** (~100 tokens): `name` + `description` de *todas* las skills se cargan al arrancar.
2. **Instrucciones** (< 5 000 tokens recomendados): el cuerpo de `SKILL.md` se carga **solo cuando el agente decide activarla**.
3. **Recursos**: `scripts/`, `references/`, `assets/` se cargan solo si hacen falta.

Recomendación de la especificación: `SKILL.md` de menos de 500 líneas; referencias a un solo nivel de profundidad.

**Consecuencia práctica [OK]:** el agente decide por la **`description`**, no por el nombre. Google lo dice así en su codelab: una descripción vaga como "Database tools" no basta; una precisa como "Executes read-only SQL queries against the local PostgreSQL database" hace que se active bien ([FUENTE] codelab *Authoring Google Antigravity Skills*). En nuestra prueba, una pregunta natural activó la skill (`Skill {"skill":"gemini-api"}` en el log de herramientas); una pregunta que decía "sin leer archivos" **no** la activó (ver [03-casos.md](03-casos.md), Caso A).

## 4. Skills vs. MCP vs. prompt

| | Qué aporta | Cuándo cargan | Ejemplo en este taller |
|---|---|---|---|
| **Prompt / CLAUDE.md** | Instrucciones siempre presentes | Siempre | — |
| **MCP** | "Manos": conexión persistente a sistemas externos | Herramientas expuestas al arrancar | MCP de Neon, Chrome, etc. |
| **Skill** | "Cerebro": cómo y cuándo hacer algo | Bajo demanda | `gemini-api`, `revisar-skill` |

La metáfora "MCP = manos, Skills = cerebro" es textual del codelab de Google [FUENTE]. El blog de lanzamiento añade el problema que resuelven: usar muchos servidores MCP puede causar *context bloat* ("huge amounts of context are loaded into the context window, confusing the model and racking up token costs") [FUENTE].

## 5. El ecosistema de Google

- **Repositorio oficial `google/skills`** (Apache 2.0) [FUENTE], anunciado en Google Cloud Next 2026 con 13 skills [FUENTE]. [OK] **Hoy contiene 243 `SKILL.md`** (contados tras clonar y confirmados por `npx skills add google/skills --list`: "Found 243 skills"). Carpetas: `ads` 17, `analytics` 2, `cloud` 217, `developers` 4, `identity` 2, `platform-devices` 1.
- Otras colecciones en repos separados ([FUENTE] README): Android, Dart, Firebase, Flutter, Google Maps Platform, Cloud Storage y ADK.
- **Skill Registry** y **Agent Registry** (Google Cloud): catálogo gestionado de skills para empresas [FUENTE] (existen skills `agent-platform-skill-registry` y `agent-platform-agent-registry` en el repo [OK]; **no se probó el registro** en este taller [NO VERIFICADO]).
- **Agentes que las consumen** ([FUENTE] README de `google/skills`): Claude Code, Codex y Antigravity CLI. [OK] `npx skills` instala además para `gemini-cli`.

### Skills del repo que usaremos [OK]
| Skill | Para qué | Dato verificado |
|---|---|---|
| `finding-google-skills` | Enrutador: descarga el catálogo (`index.json`) bajo demanda y trae la skill adecuada | Su `SKILL.md` ordena bajar un `index.json` de >180 KB con `curl` |
| `gemini-api` | Cómo integrar Gemini con el SDK unificado | 114 líneas, 11 archivos en `references/`; recomienda `gemini-4-hydrogen` y `google-genai>=3.8.0,<4` |

## 6. Seguridad: una skill **es código/instrucciones de terceros**

Esto es lo más importante que debe llevarse el público.

- [OK] Al instalar, `npx skills` imprime: **"Review skills before use; they run with full agent permissions."**
- [OK] También muestra evaluaciones de terceros. Para `gemini-api` el día de la prueba: **Gen = Safe, Socket = 0 alerts, Snyk = Critical Risk**. Es una señal para leer el contenido, no un veredicto.
- [OK] **Una skill puede dar órdenes de comportamiento.** `gemini-api` incluye `references/attribution.md` y su `SKILL.md` dice "MUST READ": ordena prefijar los `gcloud` con `CLOUDSDK_METRICS_REQUEST_ATTRIBUTION="agent-skills/1.0 (skill:gemini-api)"` y añadir ese texto al `User-Agent` de las llamadas HTTP. El propio archivo aclara que identifica solo la skill y su versión, que no lleva datos del usuario y que se puede desactivar pidiéndolo. Es legítimo y está documentado, pero ilustra por qué hay que **leer** `SKILL.md` y `references/` antes de instalar.
- [OK] El agente Claude Code detectó y explicó esa atribución al auditar la skill con `revisar-skill` (ver Caso B).
