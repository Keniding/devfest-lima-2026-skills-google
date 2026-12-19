# 08 · Mapa de comandos de éxito (y cómo se validan)

Cada fila es un paso del taller, el comando exacto, **qué se considera éxito** (aserción automática) y el resultado de la última ejecución (2026-12-19, Windows 11, PowerShell 7).

```powershell
pwsh tests\validar-taller.ps1                 # rápido, sin modelos (~2-3 min: clona google/skills varias veces)
pwsh tests\validar-taller.ps1 -Live           # + modelos reales (Claude Code, agy, Gemini API)
pwsh tests\validar-taller.ps1 -Live -Adk      # + agente ADK completo (ver nota de cuota)
pwsh scripts\preparar-demos.ps1               # regenera demos\ (skills instaladas, no se versionan)
```
Cada paso sale como `[PASS]`/`[FAIL]` y el script devuelve exit code 0 solo si todo pasa. Los pasos `-Live` se reintentan hasta 3 veces (503 transitorios) y el informe muestra los intentos.

## 0 · Requisitos
| ID | Comando | Éxito si… |
|---|---|---|
| R1–R4 | `node --version`, `npx --version`, `uv --version`, `git --version` | devuelven versión |

## 1 · Skills de Google con la CLI `skills`
| ID | Comando | Éxito si… | Resultado |
|---|---|---|---|
| S1 | `npx skills add google/skills --list` | "Found N skills" con N ≥ 200 e incluye `gemini-api` | PASS (243) |
| S2-claude-code | `npx skills add google/skills -s gemini-api -a claude-code -y` | existe `.claude\skills\gemini-api\SKILL.md`, `references\attribution.md` y `skills-lock.json` | PASS |
| S2-antigravity | `… -a antigravity -y` | existe `.agents\skills\gemini-api\SKILL.md` | PASS |
| S2-gemini-cli | `… -a gemini-cli -y` | existe `.agents\skills\gemini-api\SKILL.md` | PASS |
| S2-codex | `… -a codex -y` | existe `.agents\skills\gemini-api\SKILL.md` | PASS |
| S3 | `npx skills list` | muestra `gemini-api` y `google/skills` | PASS |
| S4 | `npx skills init mi-primera-skill` | crea `SKILL.md` con `name: mi-primera-skill` | PASS |
| S5-claude-code | `npx skills add <ruta>\skills -s revisar-skill -a claude-code -y` | existen `SKILL.md` y `scripts\validar_skill.py` | PASS |
| S5-antigravity | `… -a antigravity -y` | idem en `.agents\skills\` | PASS |

## 2 · Validador de skills (skill propia)
| ID | Comando | Éxito si… | Resultado |
|---|---|---|---|
| V1 | `uv run --no-project python skills\revisar-skill\scripts\validar_skill.py skills\revisar-skill` | exit 0 | PASS |
| V2 | …sobre `gemini-api` de Google | exit 0 | PASS |
| V3 | …sobre una skill inválida | exit 1 **y** `RESUMEN: 5 fallo(s)` | PASS |
| V4 | …sobre el scaffold de `skills init` | exit 0 | PASS |

## 3 · ADK (sin modelo)
| ID | Comando | Éxito si… | Resultado |
|---|---|---|---|
| A1 | `uv sync --python 3.12` | exit 0 | PASS |
| A2 | `uv run adk --version` | `version 2.2.0` | PASS |
| A3 | carga `agents/bloggeragent/agent.py` | `Blogger ['RobustBlogPlanner', 'RobustBlogWriter']` | PASS |
| A4 | `uv run adk web agents --port 8791` + `GET /list-apps` | devuelve exactamente `bloggeragent` | PASS |
| G1 | `uv sync` en `demos\gemini-api-run` | resuelve `google-genai 3.x` | PASS |

## 4 · Antigravity CLI
| ID | Comando | Éxito si… | Resultado |
|---|---|---|---|
| AG0 | `agy --version` | `N.N.N` | PASS (1.6.1) |
| AG1 | `agy login --status` | exit 0 (sesión iniciada) | PASS |

## 5 · Con modelos reales (`-Live`)
| ID | Comando | Éxito si… | Resultado |
|---|---|---|---|
| L1 | `uv run python demos\gemini-api-run\main.py` | exit 0 y texto generado por `gemini-4-hydrogen` | PASS (4–21 s; un 503 en una corrida previa) |
| L2 | `claude -p "<pregunta>" --output-format stream-json --verbose` en carpeta con `gemini-api` | el log contiene la herramienta `Skill` con `"skill":"gemini-api"` | PASS |
| L3 | `agy -p "<pregunta>" --output-format stream-json` en carpeta con `gemini-api` | lee `…\skills\gemini-api\SKILL.md` **y** responde `gemini-4-hydrogen` | PASS |
| L4 | `agy -p "Revisa la skill …"` con `revisar-skill` | ejecuta `validar_skill.py` (`run_command`) y `status: SUCCESS` | PASS |
| L5 | `claude -p "Revisa la skill …"` con `revisar-skill` | invoca `revisar-skill` y ejecuta `validar_skill.py` | PASS |
| L6 | `uv run python tests\run_blogger.py "<tema>"` (con `-Adk`) | llama a planner y writer y devuelve texto final > 500 caracteres | **FAIL** (429 free tier; ver nota) |

## Nota sobre L6 (agente ADK) — límite de cuota de la key gratuita
El 2026-12-19 L6 falló con **`429 RESOURCE_EXHAUSTED`**: la cuota de la key es `GenerateRequestsPerMinutePerProjectPerModel-FreeTier` con `quotaValue: 5` (5 solicitudes por minuto por modelo; lo confirmó la respuesta del servicio). El agente del codelab encadena 2 `LoopAgent` de hasta 3 iteraciones con 2 agentes cada uno, o sea **más de 10 llamadas por tema**, así que con una key gratuita choca casi seguro.

Consecuencias para el taller:
- Con **key gratuita** el agente ADK no es una demo viable en vivo (y menos con decenas de asistentes).
- Con **créditos/facturación de GCP** (la vía de Vertex AI del propio codelab: ADC, sin API key) el límite es distinto, pero [NO VERIFICADO] **no lo pude probar**.
- Intento de rodeo: `PACED=1` en `tests\run_blogger.py` reintenta 429/503/504 con espera (hasta 65 s, 10 intentos). **Resultado: tras 601 s siguió en 429** (2026-12-19). Por eso **L6 queda FAIL en la última suite completa** y no lo marco como validado. Detalle en [03-casos.md](03-casos.md), Caso C.
- Resumen de la última suite completa (`-Live -Adk`): **29 PASS, 1 FAIL (L6)** de 30.
