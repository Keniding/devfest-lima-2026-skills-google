# 07 · Antigravity CLI (`agy`): instalación y validación

Antigravity CLI es el sucesor de Gemini CLI para cuentas personales (ver [05](05-riesgos-y-plan-b.md) #1). Todo lo marcado [OK] se ejecutó el 2026-12-19 en Windows 11 con `agy 1.6.1`.

## 1. Instalación [FUENTE] [OK]
Comandos oficiales (página https://antigravity.google/download, versión mostrada allí: v1.5.30; instalé 1.6.1 porque se autoactualiza):

| SO | Comando |
|---|---|
| Windows PowerShell | `irm https://antigravity.google/cli/install.ps1 \| iex` |
| Windows CMD | `curl -fsSL https://antigravity.google/cli/install.cmd -o install.cmd && install.cmd && del install.cmd` |
| macOS / Linux | `curl -fsSL https://antigravity.google/cli/install.sh \| bash` |

**Lo que hice (más seguro que `\| iex` a ciegas) [OK]:** descargué `install.ps1` (172 líneas), lo leí y comprobé que: baja un manifiesto desde `antigravity-cli-auto-updater-…run.app`, verifica el **SHA-512** del binario, lo copia a `%LOCALAPPDATA%\agy\bin\agy.exe` (sin administrador) y ejecuta `agy install`. Luego lo ejecuté con `--skip-aliases --skip-path` para no tocar el perfil del shell.

```powershell
# descarga, lee y ejecuta
curl.exe -fsSL -o agy-install.ps1 https://antigravity.google/cli/install.ps1
notepad agy-install.ps1
.\agy-install.ps1 --skip-aliases --skip-path
```
> Con `--skip-path` el instalador avisa *"not in your active PATH"*. Opciones: llamar `"$env:LOCALAPPDATA\agy\bin\agy.exe"` o añadir esa carpeta al PATH de usuario (o instalar sin `--skip-path`). **No modifiqué tu PATH.**

## 2. Comandos verificados [OK]
| Comando | Resultado observado |
|---|---|
| `agy --version` | `1.6.1` |
| `agy login --status` | exit 0 si hay sesión (la había); `agy login` / `agy login --no-browser` para iniciar ([NO VERIFICADO] no probé el login) |
| `agy models` | lista modelos `gemini-4-neon-*`, `gemini-4-carbon-*` |
| `agy usage` | cuotas semanales y de 5 horas |
| `agy -p "<prompt>" --print-timeout 180s` | modo no interactivo; respondió `ok` |
| `agy -p … --output-format stream-json` | eventos NDJSON: `init`, `step_update` (con `tool_name` y `tool_info`), `result` |
| `agy plugin --help` | existen `plugin list/import/install/validate…`; **`plugin import gemini\|claude`** [NO VERIFICADO] |

`agy skills` **no es un subcomando** (muestra la ayuda general). Las skills se descubren por carpeta; el codelab de Google indica el comando `/skills` *dentro* de la sesión interactiva ([FUENTE], [NO VERIFICADO] en TUI).

## 3. Dónde instalar las skills [OK]
`npx skills add … -a antigravity` instala en **`<proyecto>/.agents/skills/<nombre>/`** (alcance de proyecto; es la ruta que el codelab de Google da para workspace [FUENTE]).

```powershell
mkdir demo; cd demo
npx skills add google/skills -s gemini-api -a antigravity -y
npx skills add C:\ruta\devfest\skills -s revisar-skill -a antigravity -y
```
Alcance global según el codelab [FUENTE] [NO VERIFICADO] (no probado): `~/.gemini/antigravity-cli/skills/` para la CLI; `npx skills` global deja en `~/.agents/skills` y "requiere reubicación manual".

## 4. Prueba de activación (A/B) [OK]
Misma pregunta que en el Caso A, ejecutada con `agy -p … --output-format stream-json`:

| | Sin skill (`demos/agy-control`) | Con skill (`demos/agy`) |
|---|---|---|
| Herramientas | **9 × `search_web`** | **1 × `read_file` → `.agents/skills/gemini-api/SKILL.md`** |
| Tiempo | 120 s | 17 s |
| Respuesta | `gemini-4-hydrogen` (o `gemini-3.8-flash`), `pip install --upgrade google-genai` | `gemini-4-hydrogen`, `pip install "google-genai>=3.8.0,<4"`, evitar SDKs obsoletos |

**Matiz honesto:** aquí el control **también** llegó a `gemini-4-hydrogen`, pero tras 9 búsquedas web y 7 veces más tiempo, y sin el pin de versión del SDK. La skill acorta el camino y da la versión exacta; no es que el modelo base "no pueda".

**Cómo se ve la activación en Antigravity:** a diferencia de Claude Code (que registra una herramienta `Skill`), en `agy` la señal es un paso `read_file` sobre `…\.agents\skills\<skill>\SKILL.md`.

## 5. Mi skill en Antigravity [OK]
Con `revisar-skill` instalada, `agy -p "Revisa la skill que está en .agents/skills/gemini-api…"` hizo: `read_file` de `revisar-skill/SKILL.md` → **`run_command`: `python .agents/skills/revisar-skill/scripts/validar_skill.py .agents/skills/gemini-api`** → lectura de `attribution.md` → informe (0 fallos de especificación, 37 señales, atribución de uso como la importante). 46 s. Funcionó **sin** `--dangerously-skip-permissions` (no uses ese flag en el taller).

## 6. Pendiente [NO VERIFICADO]
- Login interactivo (`agy login`) y la TUI (`/skills`).
- Alcance global de skills y `agy plugin import`.
- Registro de skills en Skill Registry.
