# 06 · Fuentes (consultadas el 2026-12-18)

Las páginas se leyeron con una herramienta que resume el contenido; las cifras clave se contrastaron ejecutando (ver [OK] en los otros documentos).

## Estándar y repositorio
- Especificación: https://agentskills.io/specification
- Repo oficial de skills de Google: https://github.com/google/skills (README: https://raw.githubusercontent.com/google/skills/HEAD/README.md)
- Anuncio (22-abr-2026): https://cloud.google.com/blog/topics/developers-practitioners/level-up-your-agents-announcing-googles-official-skills-repository
- CLI `skills` (ayuda local `npx skills --help`); catálogo: https://skills.sh/google/skills

## Codelabs de Google
- *Build an AI Agent with Google ADK* (30 min, fija `google-adk==2.2.0`): https://codelabs.developers.google.com/build-ai-agent-google-adk
- *How to use AI Agent Skills (with Gemini CLI and Agent Skills for Firebase)*: https://codelabs.developers.google.com/gemini-cli/how-to-create-agent-skills-for-gemini-cli
- *Authoring Google Antigravity Skills*: https://codelabs.developers.google.com/getting-started-with-antigravity-skills
- *ADK: From Basics to Multi-Tool Agents*: https://codelabs.developers.google.com/multi-tools-ai-agent-adk

## skills.google (plataforma de la invitación)
- Ruta *Develop Agents with Agent Development Kit (ADK)*: https://www.skills.google/paths/3545
- Curso *Build Agent Skills with Google* (intermedio, 2 h 15 min): https://www.skills.google/course_templates/1832
- Curso ADK (6 h 45 min, intermedio; dato de resultado de búsqueda): https://www.skills.google/course_templates/1382
- Lab *Get Started with Agent Development Kit (ADK)* (90 min, nivel avanzado según la página): https://www.skills.google/catalog_lab/32017
- Challenge lab *Engineer AI Agents with ADK* (90 min, intermedio): https://www.skills.google/catalog_lab/34038
- Programa GEAR: la página principal dice "35 créditos mensuales para el aprendizaje práctico en Google Skills, sin costo para ti": https://www.skills.google/?locale=es

## Estado de Gemini CLI
- Issue oficial con declaración de un mantenedor de Google: https://github.com/google-gemini/gemini-cli/issues/28229
- Guía de deprecación citada en el issue: https://developers.google.com/gemini-code-assist/docs/deprecations/code-assist-individuals
- Descarga de Antigravity indicada en el issue: https://antigravity.google/download
- Instalador oficial leído antes de ejecutarlo: https://antigravity.google/cli/install.ps1 (versión mostrada en la página: v1.5.30; instalada: 1.6.1)
- Alcance de skills en Antigravity (workspace `.agents/skills/`, CLI global `~/.gemini/antigravity-cli/skills/`): codelab *Authoring Google Antigravity Skills* (arriba)
- Cuotas del free tier: https://aistudio.google.com/docs/rate-limits (enlace que da el propio error 429)

## Paquetes
- google-adk: https://pypi.org/project/google-adk/ (2.2.0 requiere Python ≥3.10; 2.17.1, publicada 2026-12-17, requiere ≥3.11)
