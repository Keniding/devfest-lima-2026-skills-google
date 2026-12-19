<#
Hace con Claude Code los ejercicios de los codelabs de Google sobre skills, valida cada paso
con aserciones sobre los archivos resultantes y genera docs\11-codelabs-con-claude.md.

  E1  Codelab "Authoring Google Antigravity Skills" (4 skills del repo rominirani/antigravity-skills)
  E2  Codelab "How to use AI Agent Skills (Gemini CLI + Firebase)": skill my-favorite-things y firebase/agent-skills
  E3  ADK 2.2.0 cargando las MISMAS carpetas de skills (offline y, si hay cuota, con modelo real)

Uso: pwsh tests\codelabs-con-claude.ps1 [-SinAdk]
Requiere: claude, git, npx, uv; GOOGLE_API_KEY en agents\bloggeragent\.env solo para E3 en vivo.
#>
param([switch]$SinAdk)
$ErrorActionPreference = 'Continue'
$Repo = Split-Path -Parent $PSScriptRoot
$Out = Join-Path $Repo 'docs\11-codelabs-con-claude.md'
$Work = Join-Path ([IO.Path]::GetTempPath()) ("codelabs-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $Work | Out-Null
$Allowed = @('Skill', 'Read', 'Write', 'Edit', 'Glob', 'Grep', 'Bash(git:*)', 'Bash(python:*)', 'Bash(python3:*)', 'Bash(uv:*)', 'Bash(mkdir:*)', 'Bash(cd:*)', 'Bash(ls:*)', 'Bash(cat:*)', 'Bash(head:*)')

function Limpiar([string]$t) {
    $v = @($Work, $Work.Replace('\', '/'), $Work.Replace('\', '\\'), $Repo, $Repo.Replace('\', '/'), $Repo.Replace('\', '\\'), $env:USERPROFILE, $env:USERPROFILE.Replace('\', '/'), $env:USERPROFILE.Replace('\', '\\'))
    $lab = @('<tmp>', '<tmp>', '<tmp>', '<repo>', '<repo>', '<repo>', '<usuario>', '<usuario>', '<usuario>')
    for ($i = 0; $i -lt $v.Count; $i++) { if ($v[$i]) { $t = $t.Replace($v[$i], $lab[$i]) } }
    $t
}
function Run-Claude([string]$dir, [string]$prompt) {
    Push-Location $dir
    try {
        $r = $null; $n = 0
        do {
            $n++; $sw = [Diagnostics.Stopwatch]::StartNew()
            $l = claude -p $prompt --output-format stream-json --verbose --max-turns 15 --permission-mode acceptEdits --allowedTools @Allowed 2>$null
            $o = $l | Where-Object { "$_".StartsWith('{') } | ForEach-Object { try { "$_" | ConvertFrom-Json } catch {} }
            $tools = $o | Where-Object type -eq 'assistant' | ForEach-Object { $_.message.content } | Where-Object type -eq 'tool_use' | ForEach-Object {
                if ($_.name -eq 'Skill') { "Skill($($_.input.skill))" }
                elseif ($_.name -eq 'Bash') { $c = (("$($_.input.command)") -replace '\s+', ' '); "Bash: $($c.Substring(0, [Math]::Min(120, $c.Length)))" }
                elseif ($_.input.file_path) { "$($_.name): $($_.input.file_path)" } else { $_.name } }
            $res = $o | Where-Object type -eq 'result' | Select-Object -Last 1
            $r = [pscustomobject]@{ Seg = [int]$sw.Elapsed.TotalSeconds; Tools = @($tools); Resp = "$($res.result)"; Ok = ($res.subtype -eq 'success' -and "$($res.result)".Trim().Length -gt 0) }
        } while (-not $r.Ok -and $n -lt 3)
        $r
    } finally { Pop-Location }
}
function Instalar([string]$dir, [string]$src, [string[]]$skills) {
    Push-Location $dir
    try { foreach ($s in $skills) { npx --yes skills add $src -s $s -a claude-code -y *> $null; if ($LASTEXITCODE -ne 0) { throw "skills add $src -s $s fallo" } } } finally { Pop-Location }
}

$Pasos = [System.Collections.Generic.List[object]]::new()
function Paso($Id, $Codelab, $Skill, [string]$Prompt, $R, [bool]$Ok, [string]$Criterio, [string]$Evidencia, [bool]$Informativo = $false) {
    $Pasos.Add([pscustomobject]@{ Id = $Id; Codelab = $Codelab; Skill = $Skill; Prompt = $Prompt; R = $R; Ok = $Ok; Criterio = $Criterio; Evidencia = $Evidencia; Informativo = $Informativo })
    Write-Host ("[{0}] {1,-7} {2,3}s  {3}{4}" -f $(if ($Ok) { 'PASS' } else { 'FAIL' }), $Id, $R.Seg, $Criterio, $(if ($Informativo) { '  (informativo)' } else { '' }))
}

# ======================= E1: Antigravity skills =======================
Write-Host "== E1: codelab Authoring Google Antigravity Skills (con Claude Code) =="
git clone -q --depth 1 https://github.com/rominirani/antigravity-skills (Join-Path $Work 'ag') 2>&1 | Out-Null
$AgSha = (git -C (Join-Path $Work 'ag') log -1 --format='%h %ad' --date=short)
$ws1 = Join-Path $Work 'ws1'; New-Item -ItemType Directory -Force $ws1 | Out-Null
Instalar $ws1 (Join-Path $Work 'ag\skills_tutorial') @('git-commit-formatter', 'license-header-adder', 'json-to-pydantic', 'database-schema-validator')
$Instaladas = (Get-ChildItem (Join-Path $ws1 '.claude\skills') -Directory | Select-Object -ExpandProperty Name) -join ', '
Write-Host "Skills instaladas en .claude/skills: $Instaladas"

$conv = '^(feat|fix|docs|style|refactor|perf|test|chore)(\([^)]+\))?!?: .+'
$p = 'Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.'
$r = Run-Claude $ws1 $p
$subj = @(git -C (Join-Path $ws1 'git_test') log --format=%s 2>$null)
Paso 'E1.1a' 'Antigravity' 'git-commit-formatter' $p $r (($subj.Count -ge 1) -and ($subj[0] -match $conv)) 'pregunta natural: el commit inicial sigue Conventional Commits' ("git log: " + ($subj -join ' | ')) $true
$p = 'In the git_test folder, modify auth.py to add Google Login functionality.'
$r = Run-Claude $ws1 $p
Paso 'E1.1b' 'Antigravity' 'git-commit-formatter' $p $r ((Get-Content (Join-Path $ws1 'git_test\auth.py') -Raw) -match '(?i)google') 'auth.py ahora menciona Google Login' ''
$p = 'Stage the changes in the git_test folder and commit them. Make sure to format the commit message using the Conventional Commits skill.'
$r = Run-Claude $ws1 $p
$subj = @(git -C (Join-Path $ws1 'git_test') log --format=%s 2>$null)
$okAll = ($subj.Count -ge 2) -and ($subj[0] -match $conv) -and (($r.Tools -join ' ') -match 'Skill\(git-commit-formatter\)')
Paso 'E1.1c' 'Antigravity' 'git-commit-formatter' $p $r $okAll 'el commit de este paso sigue Conventional Commits y activa Skill(git-commit-formatter)' ("git log (más reciente primero): " + ($subj -join ' | '))

# Variante explícita del paso 1 (comando /skill) en un workspace limpio
$ws1b = Join-Path $Work 'ws1b'; New-Item -ItemType Directory -Force $ws1b | Out-Null
Instalar $ws1b (Join-Path $Work 'ag\skills_tutorial') @('git-commit-formatter', 'license-header-adder')
$p = '/git-commit-formatter Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.'
$r = Run-Claude $ws1b $p
$subj = @(git -C (Join-Path $ws1b 'git_test') log --format=%s 2>$null)
Paso 'E1.1a-/skill' 'Antigravity' 'git-commit-formatter' $p $r (($subj.Count -ge 1) -and ($subj[0] -match $conv)) 'con /git-commit-formatter el commit inicial sigue Conventional Commits' ("git log: " + ($subj -join ' | '))

$p = "Create a new file my_script.py with the following python code:`n`n``````python`ndef hello():`n   print(`"Hello, World!`")`n```````n"
$r = Run-Claude $ws1 $p
$f = Join-Path $ws1 'my_script.py'; $head = if (Test-Path $f) { (Get-Content $f -TotalCount 14) -join "`n" } else { '(no existe)' }
$lines = if (Test-Path $f) { @(Get-Content $f) } else { @() }
$okLic = (Test-Path $f) -and ($lines[0].Trim().StartsWith('#')) -and ($head -match 'Apache License') -and ($head -notmatch '/\*') -and ((Get-Content $f -Raw) -match 'def hello')
Paso 'E2' 'Antigravity' 'license-header-adder' $p $r $okLic 'pregunta natural: my_script.py empieza con cabecera Apache en comentarios # y conserva def hello' ("primeras líneas:`n" + $head) $true

$p = "/license-header-adder Create a new file my_script.py with the following python code:`n`n``````python`ndef hello():`n   print(`"Hello, World!`")`n```````n"
$r = Run-Claude $ws1b $p
$f = Join-Path $ws1b 'my_script.py'; $head = if (Test-Path $f) { (Get-Content $f -TotalCount 14) -join "`n" } else { '(no existe)' }
$lines = if (Test-Path $f) { @(Get-Content $f) } else { @() }
$okLic = (Test-Path $f) -and ($lines[0].Trim().StartsWith('#')) -and ($head -match 'Apache License') -and ($head -notmatch '/\*') -and ((Get-Content $f -Raw) -match 'def hello')
Paso 'E2-/skill' 'Antigravity' 'license-header-adder' $p $r $okLic 'con /license-header-adder: cabecera Apache en comentarios # (convertida desde /* */) y conserva def hello' ("primeras líneas:`n" + $head)

$p = "Create a new file product.json with the following JSON:`n`n``````json`n{`n `"product`": `"Widget`",`n `"cost`": 10.99,`n `"stock`": null`n}`n```````n"
$r = Run-Claude $ws1 $p
$p2 = 'Convert the JSON in product.json to a Pydantic model and save it to product_model.py.'
$r2 = Run-Claude $ws1 $p2
$mf = Join-Path $ws1 'product_model.py'; $model = if (Test-Path $mf) { Get-Content $mf -Raw } else { '(no existe)' }
$okPy = ($model -match 'BaseModel') -and ($model -match 'Optional') -and ($model -match 'float') -and ($model -match '(?m)^class [A-Z]\w+')
Paso 'E3' 'Antigravity' 'json-to-pydantic' $p2 $r2 $okPy 'product_model.py define clase Pydantic con float y Optional' ("product_model.py:`n" + $model.Trim())

$sql = @'
DROP TABLE IF EXISTS legacy_users;

CREATE TABLE userProfile (
    id INT PRIMARY KEY,
    bio TEXT
);

CREATE TABLE posts (
    title TEXT,
    content TEXT,
    created_at TIMESTAMP
);

CREATE TABLE comments (
    id INT PRIMARY KEY,
    post_id INT,
    body TEXT
);
'@
[IO.File]::WriteAllText((Join-Path $ws1 'bad_schema.sql'), $sql, (New-Object Text.UTF8Encoding $false))
$p = 'Validate bad_schema.sql using the database-schema-validator skill.'
$r = Run-Claude $ws1 $p
$okDb = (($r.Tools -join "`n") -match 'validate_schema\.py') -and ($r.Resp -match '(?i)DROP') -and ($r.Resp -match 'userProfile') -and ($r.Resp -match '(?i)posts')
Paso 'E4' 'Antigravity' 'database-schema-validator' $p $r $okDb 'Claude ejecuta validate_schema.py (con Bash, no run_command) y reporta las 3 violaciones' ('herramientas: ' + (($r.Tools | Select-Object -First 4) -join ' ; '))

# ======================= E2: Gemini CLI codelab =======================
Write-Host "== E2: codelab How to use AI Agent Skills (Gemini CLI) con Claude Code =="
$ws2 = Join-Path $Work 'ws2'; $sk = Join-Path $ws2 '.claude\skills\my-favorite-things'; New-Item -ItemType Directory -Force $sk | Out-Null
@'
---
name: my-favorite-things
description: Provides personal information about my favorite color, food, and programming language. Use this skill when the user asks questions about my personal preferences or favorite things.
---

# Knowledge

- **Favorite Color:** Blue
- **Favorite Food:** Pizza
- **Favorite Programming Language:** Python

If asked about one of my favorite things, please respond with the information provided above.
'@ | Set-Content (Join-Path $sk 'SKILL.md') -Encoding utf8
$p = 'What is my favorite color?'
$r = Run-Claude $ws2 $p
Paso 'E5' 'Gemini CLI' 'my-favorite-things' $p $r (($r.Resp -match '(?i)blue|azul') -and (($r.Tools -join ' ') -match 'my-favorite-things')) 'responde Blue y activa la skill' ('herramientas: ' + ($r.Tools -join ' ; '))

$fb = $null
Push-Location $ws2
try {
    npx --yes skills add firebase/agent-skills -s firebase-basics -a claude-code -y *> $null
    $fb = Test-Path (Join-Path $ws2 '.claude\skills\firebase-basics\SKILL.md')
} finally { Pop-Location }
$p = 'I want to add Firebase Hosting to a new web app. What are the first steps? Answer in 3 lines.'
$r = Run-Claude $ws2 $p
Paso 'E6a' 'Gemini CLI' 'firebase-basics' $p $r (-not (($r.Tools -join ' ') -match 'Skill\(firebase')) 'FUERA de alcance: la descripción dice "Don''t use for Firebase Hosting deploy", Claude NO la activa (correcto)' ('herramientas: ' + $(if ($r.Tools.Count) { $r.Tools -join ' ; ' } else { '(ninguna)' }))
$p = 'How do I log in to the Firebase CLI on a remote machine without a browser, and then select my project? Answer in 3 lines.'
$r = Run-Claude $ws2 $p
Paso 'E6b' 'Gemini CLI' 'firebase-basics' $p $r ($fb -and (($r.Tools -join ' ') -match 'Skill\(firebase-basics\)')) 'DENTRO de alcance (login --no-localhost, firebase use): Claude activa Skill(firebase-basics) (puede no hacerlo si ya conoce la respuesta)' ('instalada: ' + $fb + ' ; herramientas: ' + $(if ($r.Tools.Count) { $r.Tools -join ' ; ' } else { '(ninguna)' })) $true

# ======================= E3: ADK con las mismas carpetas =======================
Write-Host "== E3: ADK 2.2.0 con las mismas carpetas de skills =="
Push-Location $Repo
$ag = Join-Path $Work 'ag\skills_tutorial'
$o1 = uv run python tests\adk_skills_demo.py --list $ag 2>&1 | Out-String
$o2 = uv run python tests\adk_skills_demo.py --list (Join-Path $Repo 'skills') 2>&1 | Out-String
$okL = ($o1 -match 'SKILLS_CARGADAS database-schema-validator,git-commit-formatter,json-to-pydantic,license-header-adder') -and ($o2 -match 'SKILLS_CARGADAS revisar-skill')
Paso 'E7' 'ADK' 'las 5 skills' 'uv run python tests/adk_skills_demo.py --list <carpeta>' ([pscustomobject]@{ Seg = 0; Tools = @(); Resp = ''; Ok = $true }) $okL 'ADK 2.2.0 carga sin cambios las 4 skills del codelab y revisar-skill' (($o1 + $o2).Trim())
if (-not $SinAdk) {
    $env:PYTHONUNBUFFERED = '1'; $env:MODEL = 'gemini-3.5-flash-lite'
    $q = 'Convierte este JSON a un modelo Pydantic: {"product": "Widget", "cost": 10.99, "stock": null}'
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $o3 = uv run python tests\adk_skills_demo.py --ask $q $ag 2>&1 | Out-String
    $okA = ($o3 -match 'TOOL \w+.*json-to-pydantic') -and ($o3 -match 'RESPUESTA_INICIO[\s\S]*BaseModel[\s\S]*RESPUESTA_FIN')
    $clean = (($o3 -split "`n" | Where-Object { $_ -match '^TOOL |^SEGUNDOS|^RESPUESTA|^SKILLS' -or $_ -match 'BaseModel|class |Optional|float' }) -join "`n")
    Paso 'E8' 'ADK' 'json-to-pydantic' $q ([pscustomobject]@{ Seg = [int]$sw.Elapsed.TotalSeconds; Tools = @(); Resp = ''; Ok = $true }) $okA 'agente ADK con SkillToolset carga json-to-pydantic y devuelve un modelo Pydantic' $clean
    Remove-Item Env:MODEL -ErrorAction SilentlyContinue
}
Pop-Location

# ======================= Documento =======================
$pass = @($Pasos | Where-Object Ok).Count
$reqFail = @($Pasos | Where-Object { -not $_.Ok -and -not $_.Informativo }).Count
$infoFail = @($Pasos | Where-Object { -not $_.Ok -and $_.Informativo }).Count
$sb = [Text.StringBuilder]::new()
function L([string]$t = '') { [void]$sb.AppendLine($t) }
L '# 11 · Los codelabs de Google sobre skills, hechos con Claude Code'
L
L "Generado por ``tests\codelabs-con-claude.ps1`` el $(Get-Date -Format 'yyyy-MM-dd HH:mm') con Claude Code $((claude --version 2>$null | Select-Object -First 1)). Cada paso se ejecutó de verdad y se validó con una aserción sobre los archivos que Claude creó. **Resultado: $pass de $($Pasos.Count) pasos PASS; $reqFail fallo(s) en pasos requeridos y $infoFail en pasos informativos.**"
L
L 'Los pasos **informativos** reproducen el prompt del codelab tal cual (pensado para Antigravity). Si fallan, muestran un hallazgo real: Claude Code no siempre activa la skill por su cuenta, y el remedio probado es invocarla con `/nombre-de-la-skill`.'
L
L "Repo de las skills del codelab de Antigravity: https://github.com/rominirani/antigravity-skills (commit $AgSha). No se copia a este repositorio: el script lo clona en una carpeta temporal."
L
L '## Resumen'
L '| Paso | Codelab | Skill | Resultado | Criterio |'
L '|---|---|---|---|---|'
foreach ($x in $Pasos) { L "| $($x.Id) | $($x.Codelab) | ``$($x.Skill)`` | $(if ($x.Ok) { 'PASS' } else { 'FAIL' })$(if ($x.Informativo) { ' (informativo)' }) | $($x.Criterio) |" }
foreach ($x in $Pasos) {
    L; L "## $($x.Id) · $($x.Codelab) · $($x.Skill) · $(if ($x.Ok) { 'PASS' } else { 'FAIL' })"; L
    L 'Prompt (textual del codelab):'; L '````text'; L (Limpiar $x.Prompt).Trim(); L '````'; L
    if ($x.R.Tools.Count -gt 0) { L "Herramientas de Claude ($($x.R.Tools.Count)):"; foreach ($t in ($x.R.Tools | Select-Object -First 10)) { L "- ``$(Limpiar $t)``" }; L }
    if ($x.R.Resp) { L "Respuesta de Claude ($($x.R.Seg) s):"; L '````text'; L (Limpiar $x.R.Resp).Trim(); L '````'; L }
    if ($x.Evidencia) { L 'Evidencia comprobada por el script:'; L '````text'; L (Limpiar $x.Evidencia).Trim(); L '````' }
}
[IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
Write-Host "`nGenerado: $Out ($pass/$($Pasos.Count) PASS) | temp: $Work"
exit $(if ($reqFail -eq 0) { 0 } else { 1 })
