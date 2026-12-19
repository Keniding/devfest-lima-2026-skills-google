# 09 · Cómo se usa una skill con Claude Code

Respuesta corta: **sí, se pregunta directo, en lenguaje natural.** No hay que nombrar la skill. Claude lee solo el nombre y la descripción de cada skill instalada y decide si le sirve; si le sirve, carga el `SKILL.md` completo.

Todo lo marcado [OK] se ejecutó con Claude Code 2.1.287 el 2026-12-19.

## 1. Instalar (una vez por proyecto)
```powershell
cd mi-proyecto
npx skills add google/skills -s gemini-api -a claude-code -y
```
Queda en `mi-proyecto\.claude\skills\gemini-api\`. [OK]

## 2. Preguntar directo
```powershell
claude
```
y dentro de la sesión, escribe como hablarías con un compañero:

> Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo?

Qué pasa por dentro [OK]: Claude invoca la herramienta `Skill` con `gemini-api`, lee el `SKILL.md` y responde con lo que dice la skill (`gemini-4-hydrogen`, `google-genai>=3.8.0,<4`). Sin la skill, en la misma pregunta Claude respondió `gemini-2.5-flash` tras buscar en la web.

En modo no interactivo es igual: `claude -p "<pregunta>"`.

## 3. Cómo saber que se activó
No te fíes del texto de la respuesta. Mira que aparezca la llamada a la herramienta `Skill` en la sesión, o en modo script:
```powershell
claude -p "<pregunta>" --output-format stream-json --verbose
```
y busca `"name":"Skill"` con `"skill":"gemini-api"`. [OK]

## 4. Invocarla explícitamente
Si quieres forzarla, escribe `/` y el nombre de la skill, seguido de lo que quieres:
```
/revisar-skill .claude/skills/gemini-api
```
[OK] Probado en modo `claude -p`: ejecutó el script y devolvió el informe (2 turnos). En la sesión interactiva el menú de `/` no lo probé [NO VERIFICADO].

## 5. Qué hace que se active o no
- **Se activa por la `description`**, no por el nombre. Una descripción vaga ("herramientas de base de datos") casi no se activa; una precisa dice qué hace y cuándo usarla.
- **Un prompt que le prohíbe leer archivos la desactiva.** [OK] Con "Sin usar internet ni leer archivos: ..." la skill `gemini-api` no se cargó y Claude respondió de memoria.
- **No es gratis en tokens.** [OK] Cargar `gemini-api` subió el costo de la respuesta de USD 0.076 a 0.192 en una corrida; a cambio la respuesta fue más rápida (5 s contra 13 s) y alineada con la documentación de Google. Una corrida por caso, no es un benchmark.

## 5b. Qué pasó al hacer los codelabs de Google con Claude (ver [11](11-codelabs-con-claude.md))
- Las skills del codelab de Antigravity funcionan sin modificar con Claude Code, incluso las que nombran `run_command` o `view_file`: Claude usa sus propias herramientas.
- **La activación automática no es determinista.** Con el prompt textual del codelab, `git-commit-formatter` se activó en 2 de 4 corridas y `license-header-adder` en 0 de 4. Con `/nombre-de-la-skill` pasó en todas las corridas.
- **Recomendación para el taller:** en los ejercicios usa `/skill` al inicio del prompt; deja la pregunta natural como demostración de cómo decide el agente.
- Una skill bien acotada no se activa fuera de su alcance, y eso es correcto (`firebase-basics` no se activó para una pregunta de Hosting porque su descripción lo excluye).

## 6. Ejemplos listos para el taller
| Quieres… | Pregunta o comando |
|---|---|
| Que Claude use la skill de Google | "¿Cómo llamo a Gemini desde Python en una app nueva en Google Cloud?" |
| Auditar una skill antes de instalarla | `/revisar-skill <carpeta-de-la-skill>` |
| Ver qué skills tienes | `npx skills list` (desde fuera de Claude) [OK] |
| Crear la tuya | `npx skills init mi-skill`, editas el `SKILL.md` y la instalas con `npx skills add <ruta> -s mi-skill -a claude-code` [OK] |

## 7. Pendiente de probar [NO VERIFICADO]
- Instalar una skill con la sesión de Claude ya abierta: en mis pruebas cada `claude -p` fue una sesión nueva. Si no la ve, reinicia la sesión.
- Alcance global (`~/.claude/skills/`) para tenerla en todos los proyectos.
