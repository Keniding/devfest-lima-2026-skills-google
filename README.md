# Taller DevFest Open Lima 2026 · Skills de Google para developers

**Henry Tarazona** · Sábado 19-dic-2026 · Casa de la Juventud y la Cultura, Callao · Sala *Workshops* (11:15 y 12:00, 45 min c/u)

Objetivo: que cada asistente **use, evalúe y cree Agent Skills** (`SKILL.md`), con el repositorio oficial [`google/skills`](https://github.com/google/skills) como caso real, usando **Antigravity CLI** (el agente de Google) o Claude Code, y salga sabiendo dónde seguir en [skills.google](https://www.skills.google) y los codelabs de Google.

## Lee en este orden
| Doc | Contenido |
|---|---|
| [docs/01-marco-teorico.md](docs/01-marco-teorico.md) | Qué es una skill, especificación, divulgación progresiva, skills vs MCP, ecosistema Google, seguridad |
| [docs/02-guia-paso-a-paso.md](docs/02-guia-paso-a-paso.md) | El taller de 45 min con comandos ejecutados y resultados reales |
| [docs/03-casos.md](docs/03-casos.md) | Casos con evidencia: A/B de skill de Google, skill propia, agente ADK, ruta skills.google |
| [docs/04-estructura-del-repo.md](docs/04-estructura-del-repo.md) | Mapa de carpetas y entornos |
| [docs/05-riesgos-y-plan-b.md](docs/05-riesgos-y-plan-b.md) | Lo que falló al prepararlo y qué hacer |
| [docs/06-fuentes.md](docs/06-fuentes.md) | Fuentes y fecha de consulta |
| [docs/07-antigravity-cli.md](docs/07-antigravity-cli.md) | Instalar y validar `agy` (Antigravity CLI) con skills |
| [docs/08-comandos-de-exito.md](docs/08-comandos-de-exito.md) | Todos los comandos de éxito con su aserción y resultado |
| [docs/10-preguntas-y-comandos.md](docs/10-preguntas-y-comandos.md) | Preguntas directas y comandos `/skill` con su respuesta real (8 casos validados en Claude Code y Antigravity) |
| [docs/11-codelabs-con-claude.md](docs/11-codelabs-con-claude.md) | Los codelabs de Google sobre skills (Antigravity, Gemini CLI, ADK) hechos con Claude Code, con aserciones |
| [docs/09-uso-con-claude.md](docs/09-uso-con-claude.md) | Cómo se usa una skill con Claude Code: preguntar directo, invocar con `/`, verificar activación |

## Inicio rápido
```powershell
# 1) Requisitos: Node (npx), uv, y un agente: Antigravity CLI (agy) o Claude Code
# 2) Catálogo oficial (sin instalar nada)
npx skills add google/skills --list                                   # 243 skills
# 3) Instalar UNA skill para UN agente (Antigravity -> .agents/skills/)
mkdir demo; cd demo
npx skills add google/skills -s gemini-api -a antigravity -y
# 4) Preguntar (Antigravity en modo no interactivo)
agy -p "¿Qué ID de modelo Gemini uso por defecto y qué paquete pip instalo?"
```

## Validar todo
```powershell
pwsh tests\validar-taller.ps1            # rápido, sin modelos
pwsh tests\validar-taller.ps1 -Live      # + Claude Code, agy y Gemini API reales
pwsh scripts\preparar-demos.ps1          # regenera demos\ (no se versionan las skills de terceros)
pwsh tests\capturar-respuestas.ps1       # ejecuta preguntas y /comandos y regenera docs\10-preguntas-y-comandos.md
```

## Estado de validación (2026-12-19)
| Pieza | Estado |
|---|---|
| Catálogo `google/skills` (243 skills), `npx skills add/list/init` para 4 agentes | [OK] ejecutado (suite) |
| Instalar `gemini-api` y activarla: Claude Code **y Antigravity CLI** | [OK] ejecutado (A/B con log de herramientas) |
| Código recomendado por la skill con `gemini-4-hydrogen` | [OK] ejecutado |
| Skill propia `revisar-skill` (validar, instalar, activar) en Claude Code y `agy` | [OK] ejecutado |
| Antigravity CLI 1.6.1 instalada (script oficial inspeccionado, SHA-512) | [OK] |
| Agente ADK del codelab | [PARCIAL] carga y orquesta; el flujo completo choca con la cuota gratuita (5 req/min) — ver [08](docs/08-comandos-de-exito.md) |
| Gemini CLI | [NO USABLE] con cuenta personal (retirado 18-jun-2026) |
| Login interactivo de `agy`, TUI `/skills`, Skill Registry | [NO VERIFICADO] |
| Cursos/labs de skills.google y créditos | [NO VERIFICADO] solo leído; sin cuenta |

## Secretos
La única credencial es `GOOGLE_API_KEY`, en `agents/bloggeragent/.env`, **ignorado por git** (`.gitignore` bloquea `.env*`, claves, credenciales y las skills instaladas). Usa `agents/bloggeragent/.env.example` como plantilla. Cada asistente debe crear su propia key en [Google AI Studio](https://aistudio.google.com).

## Principio de este material
Todo lo afirmado está marcado: [OK] ejecutado aquí, [FUENTE] leído en fuente oficial, [NO VERIFICADO]. Lo que no pude probar **está declarado como pendiente**.
