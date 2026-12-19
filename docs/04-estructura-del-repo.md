# 04 · Estructura del repositorio

```
devfest/
├── README.md                      Punto de entrada
├── pyproject.toml / uv.lock       Entorno uv del agente ADK (google-adk==2.2.0, python-dotenv)
├── .gitignore                     Excluye .venv, .env, .adk, __pycache__
├── docs/                          Documentación del taller (esta carpeta)
│   ├── 01-marco-teorico.md        Qué es una skill, especificación, seguridad, ecosistema Google
│   ├── 02-guia-paso-a-paso.md     Run of show de 45 min, con comandos probados
│   ├── 03-casos.md                Casos con resultados reales (A, B, C, D)
│   ├── 04-estructura-del-repo.md  Este archivo
│   ├── 05-riesgos-y-plan-b.md     Qué falló al preparar y qué hacer
│   ├── 06-fuentes.md              URLs y fecha de consulta
│   ├── 07-antigravity-cli.md      Instalar y validar agy con skills
│   ├── 08-comandos-de-exito.md    Mapa de comandos de éxito + aserciones
│   ├── 09-uso-con-claude.md       Cómo se usa una skill con Claude Code
│   └── 10-preguntas-y-comandos.md Preguntas directas y /comandos con su respuesta real (generado)
├── skills/
│   └── revisar-skill/             Skill propia del taller
│       ├── SKILL.md
│       └── scripts/validar_skill.py   Valida contra agentskills.io (solo stdlib)
├── agents/
│   └── bloggeragent/              Agente ADK del codelab de Google (Caso C)
│       ├── agent.py, __init__.py, requirements.txt
│       └── .env.example           (el .env real NO se versiona)
├── scripts/
│   └── preparar-demos.ps1         Regenera demos\ instalando skills reales (Claude Code y Antigravity)
├── demos/                         (las carpetas con skills instaladas NO se versionan; ver .gitignore)
│   ├── claude/                    gemini-api + revisar-skill para Claude Code (preguntas y /comandos)
│   ├── ab-control/, agy-control/  Carpetas SIN skills (control del A/B; Claude Code / Antigravity)
│   ├── ab-gemini-api/             gemini-api de google/skills para Claude Code (.claude/skills)
│   ├── own-skill/                 revisar-skill desde ruta local (Claude Code)
│   ├── agy/                       gemini-api + revisar-skill para Antigravity (.agents/skills)
│   └── gemini-api-run/            Código recomendado por la skill, entorno uv propio (google-genai 3.x)
└── tests/
    ├── validar-taller.ps1         Suite con aserciones PASS/FAIL de todos los comandos de éxito
    ├── capturar-respuestas.ps1    Ejecuta preguntas y /comandos y genera docs/10-preguntas-y-comandos.md
    └── run_blogger.py             Ejecuta el agente ADK sin UI (PACED=1 reintenta 429 del free tier)
```

## Por qué hay dos entornos Python
| Entorno | `google-genai` | Python mínimo | Motivo |
|---|---|---|---|
| raíz (`pyproject.toml`) | 2.34.0 (arrastrado por `google-adk==2.2.0`) | 3.10 | Reproducir el codelab de ADK tal cual |
| `demos/gemini-api-run` | 3.12.0 | 3.11 | La skill `gemini-api` pide `google-genai>=3.8.0,<4` |

## Comandos de uso
```powershell
uv sync                                         # entorno ADK (raíz)
uv run adk web agents --port 8765               # UI de ADK; ¡usar la carpeta agents!
uv run python tests\run_blogger.py "<tema>"     # prueba del agente sin UI
uv run --no-project python skills\revisar-skill\scripts\validar_skill.py <carpeta-skill>
```

## Secretos
- La única credencial es `GOOGLE_API_KEY` en `agents/bloggeragent/.env` (ignorado por git). No se imprime en ningún script.
