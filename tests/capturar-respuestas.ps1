<#
Ejecuta cada pregunta directa y cada comando /skill contra Claude Code y Antigravity CLI,
valida con una aserción y escribe docs\10-preguntas-y-comandos.md con las respuestas REALES.
Uso: pwsh tests\capturar-respuestas.ps1
Requiere: demos regenerados (scripts\preparar-demos.ps1), claude y agy instalados.
#>
$ErrorActionPreference = 'Continue'
$Repo = Split-Path -Parent $PSScriptRoot
$Out = Join-Path $Repo 'docs\10-preguntas-y-comandos.md'
$Agy = if (Get-Command agy -ErrorAction SilentlyContinue) { 'agy' } else { Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe' }
$ClaudeDir = Join-Path $Repo 'demos\claude'
$AgyDir = Join-Path $Repo 'demos\agy'

function Limpiar([string]$t) {
    # Quita rutas locales para poder publicar el documento
    $v = @($Repo, $Repo.Replace('\', '/'), $Repo.Replace('\', '\\'), $env:USERPROFILE, $env:USERPROFILE.Replace('\', '/'), $env:USERPROFILE.Replace('\', '\\'))
    $i = 0
    foreach ($x in $v) { if ($x) { $t = $t.Replace($x, $(if ($i -lt 3) { '<repo>' } else { '<usuario>' })) }; $i++ }
    $t
}

function Run-Claude([string]$dir, [string]$prompt) {
    Push-Location $dir
    try {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $l = claude -p $prompt --output-format stream-json --verbose --max-turns 12 --allowedTools 'Skill' 'Bash(python:*)' 'Bash(uv:*)' 'Read' 2>$null
        $o = $l | Where-Object { "$_".StartsWith('{') } | ForEach-Object { try { "$_" | ConvertFrom-Json } catch {} }
        $tools = $o | Where-Object type -eq 'assistant' | ForEach-Object { $_.message.content } | Where-Object type -eq 'tool_use' | ForEach-Object {
            if ($_.name -eq 'Skill') { "Skill($($_.input.skill))" } elseif ($_.name -eq 'Bash') { "Bash: $((("$($_.input.command)") -replace '\s+', ' ').Substring(0, [Math]::Min(110, ("$($_.input.command)").Length)))" } else { $_.name } }
        $r = $o | Where-Object type -eq 'result' | Select-Object -Last 1
        [pscustomobject]@{ Seg = [int]$sw.Elapsed.TotalSeconds; Tools = @($tools); Resp = "$($r.result)"; Ok = ($r.subtype -eq 'success' -and "$($r.result)".Trim().Length -gt 0) }
    } finally { Pop-Location }
}
function Run-Agy([string]$dir, [string]$prompt) {
    Push-Location $dir
    try {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $l = & $Agy -p $prompt --output-format stream-json --print-timeout 240s 2>$null
        $o = $l | Where-Object { "$_".StartsWith('{') } | ForEach-Object { try { "$_" | ConvertFrom-Json } catch {} }
        $tools = $o | Where-Object { $_.event -eq 'step_update' -and $_.step_update.step_type -eq 'tool' -and $_.step_update.state -eq 'ACTIVE' } | ForEach-Object {
            $p = $_.step_update.tool_info.parameters; $d = if ($p.Path) { $p.Path } elseif ($p.CommandLine) { $p.CommandLine } elseif ($p.query) { $p.query } else { ($p | ConvertTo-Json -Compress) }
            "$($_.step_update.tool_name): $d" }
        $r = ($o | Where-Object event -eq 'result' | Select-Object -Last 1).result
        [pscustomobject]@{ Seg = [int]$sw.Elapsed.TotalSeconds; Tools = @($tools); Resp = "$($r.response)"; Ok = ($r.status -eq 'SUCCESS' -and "$($r.response)".Trim().Length -gt 0) }
    } finally { Pop-Location }
}

# --- Casos: Id, agente, tipo, carpeta, prompt, regex de respuesta, regex de herramientas ---
$Casos = @(
    @{ Id = 'C1'; Ag = 'claude'; Tipo = 'Pregunta directa'; Skill = 'gemini-api'
       P = 'Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas.'
       RespRx = 'gemini-4-hydrogen'; ToolRx = 'Skill\(gemini-api\)'; Crit = 'invoca la herramienta Skill(gemini-api) y responde gemini-4-hydrogen' }
    @{ Id = 'C2'; Ag = 'claude'; Tipo = 'Pregunta directa'; Skill = 'gemini-api'
       P = 'Dame un ejemplo mínimo en Python para generar texto con Gemini usando una API key en una variable de entorno.'
       RespRx = 'genai\.Client'; ToolRx = 'Skill\(gemini-api\)'; Crit = 'invoca Skill(gemini-api) y el código usa genai.Client' }
    @{ Id = 'C3'; Ag = 'claude'; Tipo = 'Comando /skill'; Skill = 'gemini-api'
       P = '/gemini-api ¿Qué modelo uso por defecto para texto general? Responde en una línea.'
       RespRx = 'gemini-4-hydrogen'; ToolRx = '.*'; Crit = 'el comando /gemini-api responde gemini-4-hydrogen' }
    @{ Id = 'C4'; Ag = 'claude'; Tipo = 'Pregunta directa'; Skill = 'revisar-skill'
       P = 'Revisa la skill que está en .claude/skills/gemini-api y dime si cumple la especificación y qué señales debo mirar a mano. Sé breve.'
       RespRx = '(?i)cumple|0 fallos|sin fallos'; ToolRx = 'validar_skill\.py'; Crit = 'ejecuta validar_skill.py y concluye que cumple la especificación' }
    @{ Id = 'C5'; Ag = 'claude'; Tipo = 'Comando /skill'; Skill = 'revisar-skill'
       P = '/revisar-skill .claude/skills/gemini-api'
       RespRx = '(?i)cumple|0 fallos|sin fallos'; ToolRx = 'validar_skill\.py'; Crit = 'el comando /revisar-skill ejecuta validar_skill.py y reporta 0 fallos' }
    @{ Id = 'C6'; Ag = 'agy'; Tipo = 'Pregunta directa'; Skill = 'gemini-api'
       P = 'Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas.'
       RespRx = 'gemini-4-hydrogen'; ToolRx = 'gemini-api[\\/]+SKILL\.md'; Crit = 'lee .agents/skills/gemini-api/SKILL.md y responde gemini-4-hydrogen' }
    @{ Id = 'C7'; Ag = 'agy'; Tipo = 'Pregunta directa'; Skill = 'revisar-skill'
       P = 'Revisa la skill que está en .agents/skills/gemini-api y dime si cumple la especificación y qué señales debo mirar a mano. Sé breve.'
       RespRx = '(?i)cumple|0 fallos|sin fallos'; ToolRx = 'validar_skill\.py'; Crit = 'ejecuta validar_skill.py y concluye que cumple' }
    @{ Id = 'C8'; Ag = 'agy'; Tipo = 'Comando /skill'; Skill = 'revisar-skill'
       P = '/revisar-skill .agents/skills/gemini-api'
       RespRx = '(?i)cumple|0 fallos|sin fallos'; ToolRx = 'validar_skill\.py'; Crit = 'el comando /revisar-skill ejecuta validar_skill.py en agy' }
)

$Res = @()
foreach ($c in $Casos) {
    $dir = if ($c.Ag -eq 'claude') { $ClaudeDir } else { $AgyDir }
    $r = $null; $ok = $false; $n = 0
    do {
        $n++
        $r = if ($c.Ag -eq 'claude') { Run-Claude $dir $c.P } else { Run-Agy $dir $c.P }
        $ok = $r.Ok -and ($r.Resp -match $c.RespRx) -and (($r.Tools -join "`n") -match $c.ToolRx)
    } while (-not $ok -and $n -lt 3)
    $Res += [pscustomobject]@{ C = $c; R = $r; Ok = $ok; Intentos = $n }
    Write-Host ("[{0}] {1} {2,-6} {3,-17} {4,3}s intentos={5}  {6}" -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $c.Id, $c.Ag, $c.Tipo, $r.Seg, $n, $c.Crit)
}

# --- Documento ---
$pass = @($Res | Where-Object Ok).Count
$sb = [Text.StringBuilder]::new()
[void]$sb.AppendLine('# 10 · Preguntas directas y comandos `/skill`, con su respuesta real')
[void]$sb.AppendLine()
[void]$sb.AppendLine("Generado automáticamente por ``tests\capturar-respuestas.ps1`` el $(Get-Date -Format 'yyyy-MM-dd HH:mm') (Claude Code $((claude --version 2>$null | Select-Object -First 1)), Antigravity CLI $((& $Agy --version 2>$null | Select-Object -First 1))). Cada caso se ejecutó de verdad y se validó con una aserción. **Resultado: $pass de $($Res.Count) casos PASS.**")
[void]$sb.AppendLine()
[void]$sb.AppendLine('Las respuestas son de un modelo de lenguaje y varían entre corridas; lo que se valida es que la skill se active y que la respuesta contenga lo esperado. Las rutas locales se sustituyeron por `<repo>` y `<usuario>`.')
[void]$sb.AppendLine()
[void]$sb.AppendLine('## Cómo se escribe cada cosa')
[void]$sb.AppendLine('| Forma | Qué escribes | Ejemplo |')
[void]$sb.AppendLine('|---|---|---|')
[void]$sb.AppendLine('| Pregunta directa | Lenguaje natural, sin nombrar la skill | `Dame un ejemplo mínimo en Python para generar texto con Gemini...` |')
[void]$sb.AppendLine('| Comando `/skill` | `/` + nombre de la skill + lo que quieres | `/revisar-skill .claude/skills/gemini-api` |')
[void]$sb.AppendLine('| Desde terminal | `claude -p "<texto>"` o `agy -p "<texto>"` | los mismos textos de abajo |')
[void]$sb.AppendLine()
[void]$sb.AppendLine('Nota sobre los comandos `/skill`: Claude Code inyecta el contenido de la skill directamente en la conversación, así que en C3 no aparece una llamada a la herramienta `Skill` (0 herramientas). La señal de que la skill se usó es el contenido de la respuesta: `gemini-4-hydrogen` solo sale de la skill; sin ella, la misma pregunta se respondió con `gemini-2.5-flash` (ver docs/03-casos.md, Caso A).')
[void]$sb.AppendLine()
[void]$sb.AppendLine('## Resumen')
[void]$sb.AppendLine('| Caso | Agente | Forma | Skill | Tiempo | Intentos | Resultado | Criterio |')
[void]$sb.AppendLine('|---|---|---|---|---|---|---|---|')
foreach ($x in $Res) { [void]$sb.AppendLine("| $($x.C.Id) | $($x.C.Ag) | $($x.C.Tipo) | ``$($x.C.Skill)`` | $($x.R.Seg) s | $($x.Intentos) | $(if ($x.Ok) { 'PASS' } else { 'FAIL' }) | $($x.C.Crit) |") }
foreach ($x in $Res) {
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## $($x.C.Id) · $($x.C.Tipo) con $($x.C.Ag) ($($x.C.Skill)) · $(if ($x.Ok) { 'PASS' } else { 'FAIL' })")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('Escribes:')
    [void]$sb.AppendLine('```text'); [void]$sb.AppendLine($x.C.P); [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("Herramientas que usó el agente ($($x.R.Tools.Count)):")
    foreach ($t in ($x.R.Tools | Select-Object -First 10)) { [void]$sb.AppendLine("- ``$(Limpiar $t)``") }
    if ($x.R.Tools.Count -eq 0) { [void]$sb.AppendLine('- (ninguna registrada)') }
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("Respuesta literal ($($x.R.Seg) s):")
    [void]$sb.AppendLine('````text'); [void]$sb.AppendLine((Limpiar $x.R.Resp).Trim()); [void]$sb.AppendLine('````')
}
[IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
Write-Host "`nGenerado: $Out  ($pass/$($Res.Count) PASS)"
exit $(if ($pass -eq $Res.Count) { 0 } else { 1 })
