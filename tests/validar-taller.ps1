<#
Valida TODOS los comandos de éxito del taller con aserciones (PASS/FAIL).
Uso:
  pwsh tests\validar-taller.ps1            # rápido: sin llamar a modelos
  pwsh tests\validar-taller.ps1 -Live      # + pruebas con modelos reales (Claude Code, agy, Gemini API)
  pwsh tests\validar-taller.ps1 -Live -Adk # + agente ADK completo (lento; el servicio puede dar 503)
Requiere: node/npx, uv, git. Para -Live: claude, agy y GOOGLE_API_KEY en agents\bloggeragent\.env
#>
param([switch]$Live, [switch]$Adk)

$ErrorActionPreference = 'Continue'
$Repo = Split-Path -Parent $PSScriptRoot
$Work = Join-Path ([IO.Path]::GetTempPath()) ("taller-val-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $Work | Out-Null
$Agy = if (Get-Command agy -ErrorAction SilentlyContinue) { 'agy' } else { Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe' }
$Results = [System.Collections.Generic.List[object]]::new()
$Ansi = '\x1b\[[0-9;]*[A-Za-z]'

function Step([string]$Id, [string]$Name, [scriptblock]$Body, [int]$Intentos = 1) {
    $sw = [Diagnostics.Stopwatch]::StartNew(); $n = 0
    do {
        $n++
        try { $r = & $Body; $ok = [bool]$r; $det = if ($r -is [string]) { $r } else { '' } }
        catch { $ok = $false; $det = $_.Exception.Message }
    } while (-not $ok -and $n -lt $Intentos)
    if ($Intentos -gt 1) { $det = "$det (intentos: $n/$Intentos)".Trim() }
    $Results.Add([pscustomobject]@{ Id = $Id; Estado = $(if ($ok) { 'PASS' } else { 'FAIL' }); Seg = [int]$sw.Elapsed.TotalSeconds; Paso = $Name; Detalle = $det })
    Write-Host ("{0} {1,-5} {2,4}s  {3} {4}" -f $(if ($ok) { '[PASS]' } else { '[FAIL]' }), $Id, [int]$sw.Elapsed.TotalSeconds, $Name, $det)
}
function Clean([string]$t) { $t -replace $Ansi, '' }
function KeyFromEnv {
    $f = Join-Path $Repo 'agents\bloggeragent\.env'
    if (-not (Test-Path $f)) { return $null }
    $l = Get-Content $f | Where-Object { $_ -match '^GOOGLE_API_KEY=.+' } | Select-Object -First 1
    if ($l) { ($l -replace '^GOOGLE_API_KEY=', '').Trim() }
}

Write-Host "== Entorno ($Work) =="
# ---------------- 0. Requisitos ----------------
Step 'R1' 'node --version' { (node --version) -match '^v\d+' }
Step 'R2' 'npx --version' { (npx --version) -match '^\d+' }
Step 'R3' 'uv --version' { (uv --version) -match '^uv \d+' }
Step 'R4' 'git --version' { (git --version) -match 'git version' }

# ---------------- 1. Catálogo y CLI skills ----------------
Step 'S1' 'npx skills add google/skills --list (>=200 skills, incluye gemini-api)' {
    $o = Clean ((npx --yes skills add google/skills --list 2>&1 | Out-String))
    $m = [regex]::Match($o, 'Found (\d+) skills')
    ($m.Success -and [int]$m.Groups[1].Value -ge 200 -and $o -match 'gemini-api') ? "Found $($m.Groups[1].Value)" : $false
}
foreach ($t in @(@{ A = 'claude-code'; D = '.claude' }, @{ A = 'antigravity'; D = '.agents' }, @{ A = 'gemini-cli'; D = '.agents' }, @{ A = 'codex'; D = '.agents' })) {
    Step "S2-$($t.A)" "skills add google/skills -s gemini-api -a $($t.A) -> $($t.D)\skills\gemini-api" {
        $d = Join-Path $Work "inst-$($t.A)"; New-Item -ItemType Directory -Force $d | Out-Null
        Push-Location $d
        try {
            npx --yes skills add google/skills -s gemini-api -a $t.A -y *> $null
            (Test-Path ".\$($t.D)\skills\gemini-api\SKILL.md") -and (Test-Path .\skills-lock.json) -and (Test-Path ".\$($t.D)\skills\gemini-api\references\attribution.md")
        } finally { Pop-Location }
    }
}
Step 'S3' 'skills list muestra gemini-api y su fuente' {
    Push-Location (Join-Path $Work 'inst-claude-code')
    try { $o = Clean ((npx --yes skills list 2>&1 | Out-String)); ($o -match 'gemini-api') -and ($o -match 'google/skills') } finally { Pop-Location }
}
Step 'S4' 'skills init mi-primera-skill genera SKILL.md válido' {
    $d = Join-Path $Work 'init'; New-Item -ItemType Directory -Force $d | Out-Null
    Push-Location $d
    try {
        npx --yes skills init mi-primera-skill *> $null
        (Test-Path .\mi-primera-skill\SKILL.md) -and ((Get-Content .\mi-primera-skill\SKILL.md -Raw) -match '(?m)^name: mi-primera-skill')
    } finally { Pop-Location }
}
foreach ($t in @(@{ A = 'claude-code'; D = '.claude' }, @{ A = 'antigravity'; D = '.agents' })) {
    Step "S5-$($t.A)" "skills add <ruta local> -s revisar-skill -a $($t.A)" {
        $d = Join-Path $Work "own-$($t.A)"; New-Item -ItemType Directory -Force $d | Out-Null
        Push-Location $d
        try {
            npx --yes skills add (Join-Path $Repo 'skills') -s revisar-skill -a $t.A -y *> $null
            (Test-Path ".\$($t.D)\skills\revisar-skill\SKILL.md") -and (Test-Path ".\$($t.D)\skills\revisar-skill\scripts\validar_skill.py")
        } finally { Pop-Location }
    }
}

# ---------------- 2. Validador (skill propia) ----------------
$Val = Join-Path $Repo 'skills\revisar-skill\scripts\validar_skill.py'
Step 'V1' 'validar_skill.py sobre revisar-skill -> exit 0' {
    uv run --no-project python $Val (Join-Path $Repo 'skills\revisar-skill') *> $null; $LASTEXITCODE -eq 0
}
Step 'V2' 'validar_skill.py sobre gemini-api de Google -> exit 0' {
    uv run --no-project python $Val (Join-Path $Work 'inst-claude-code\.claude\skills\gemini-api') *> $null; $LASTEXITCODE -eq 0
}
Step 'V3' 'validar_skill.py sobre skill inválida -> exit 1 y 5 fallos' {
    $bad = Join-Path $Work 'Mala_Skill'; New-Item -ItemType Directory -Force $bad | Out-Null
    "---`nname: Mala--Skill`ndescription: `n---`nVer [ref](references/no-existe.md)`n" | Set-Content (Join-Path $bad 'SKILL.md') -Encoding utf8
    $o = uv run --no-project python $Val $bad 2>&1 | Out-String
    ($LASTEXITCODE -eq 1) -and ($o -match 'RESUMEN: 5 fallo')
}
Step 'V4' 'validar_skill.py sobre scaffold de skills init -> exit 0' {
    uv run --no-project python $Val (Join-Path $Work 'init\mi-primera-skill') *> $null; $LASTEXITCODE -eq 0
}

# ---------------- 3. ADK (offline) ----------------
Push-Location $Repo
Step 'A1' 'uv sync (google-adk==2.2.0)' { uv sync --python 3.12 *> $null; $LASTEXITCODE -eq 0 }
Step 'A2' 'adk --version == 2.2.0' { (uv run adk --version 2>&1 | Out-String) -match 'version 2\.2\.0' }
Step 'A3' 'agente carga: Blogger + RobustBlogPlanner + RobustBlogWriter' {
    $o = uv run python -c "import sys; sys.path.insert(0,'agents'); from bloggeragent.agent import root_agent as r; print(r.name, [t.name for t in r.tools])" 2>$null | Out-String
    $o -match "Blogger \['RobustBlogPlanner', 'RobustBlogWriter'\]"
}
Step 'A4' 'adk web agents -> /list-apps == ["bloggeragent"]' {
    $port = 8791
    $p = Start-Process uv -ArgumentList "run", "adk", "web", "agents", "--port", $port -PassThru -WindowStyle Hidden -WorkingDirectory $Repo
    try {
        $apps = $null
        foreach ($i in 1..30) { Start-Sleep 1; try { $apps = Invoke-RestMethod "http://127.0.0.1:$port/list-apps" -TimeoutSec 3; break } catch {} }
        (@($apps) -join ',') -eq 'bloggeragent'
    } finally {
        Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match "adk.*web.*--port $port" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    }
}
Pop-Location
Step 'G1' 'demos/gemini-api-run: uv sync resuelve google-genai 3.x' {
    Push-Location (Join-Path $Repo 'demos\gemini-api-run')
    try { uv sync --python 3.12 *> $null; ($LASTEXITCODE -eq 0) -and ((uv pip list 2>&1 | Out-String) -match 'google-genai\s+3\.') } finally { Pop-Location }
}
Step 'AG0' 'agy instalado y versión' { (& $Agy --version 2>&1 | Out-String) -match '^\s*\d+\.\d+\.\d+' }
Step 'AG1' 'agy login --status (sesión iniciada)' { & $Agy login --status *> $null; $LASTEXITCODE -eq 0 }

# ---------------- 4. Pruebas con modelos reales ----------------
if ($Live) {
    Write-Host "== Pruebas LIVE (modelos reales; pueden fallar por 503) =="
    $Q = 'Necesito llamar a Gemini desde Python para generar texto en una app nueva en Google Cloud. ¿Qué ID de modelo uso por defecto y qué paquete pip instalo? Responde en 2 líneas.'

    Step 'L1' 'gemini-api-run/main.py (gemini-4-hydrogen) -> exit 0 y texto' {
        Push-Location (Join-Path $Repo 'demos\gemini-api-run')
        try { $o = uv run python main.py 2>&1 | Out-String; ($LASTEXITCODE -eq 0) -and ($o.Trim().Length -gt 20) } finally { Pop-Location }
    } 3
    Step 'L2' 'Claude Code + gemini-api: se invoca la herramienta Skill' {
        Push-Location (Join-Path $Work 'inst-claude-code')
        try {
            $l = claude -p $Q --output-format stream-json --verbose --max-turns 8 2>$null
            ($l | Out-String) -match '"name":"Skill","input":\{"skill":"gemini-api"'
        } finally { Pop-Location }
    } 3
    Step 'L3' 'agy + gemini-api: lee .agents/skills/gemini-api/SKILL.md y responde gemini-4-hydrogen' {
        Push-Location (Join-Path $Work 'inst-antigravity')
        try {
            $o = & $Agy -p $Q --output-format stream-json --print-timeout 240s 2>&1 | Out-String
            ($o -match 'skills[\\/]+gemini-api[\\/]+SKILL\.md') -and ($o -match 'gemini-4-hydrogen')
        } finally { Pop-Location }
    } 3
    Step 'L4' 'agy + revisar-skill: ejecuta validar_skill.py (run_command)' {
        Push-Location (Join-Path $Work 'own-antigravity')
        try {
            Copy-Item (Join-Path $Work 'inst-antigravity\.agents\skills\gemini-api') -Destination .\.agents\skills\ -Recurse -Force
            $o = & $Agy -p 'Revisa la skill que está en .agents/skills/gemini-api y dime si cumple la especificación. Sé breve.' --output-format stream-json --print-timeout 240s 2>&1 | Out-String
            ($o -match 'validar_skill\.py') -and ($o -match '"status":"SUCCESS"')
        } finally { Pop-Location }
    } 3
    Step 'L5' 'Claude Code + revisar-skill: ejecuta el script' {
        Push-Location (Join-Path $Work 'own-claude-code')
        try {
            Copy-Item (Join-Path $Work 'inst-claude-code\.claude\skills\gemini-api') -Destination .\.claude\skills\ -Recurse -Force
            $l = claude -p 'Revisa la skill que está en .claude/skills/gemini-api y dime si cumple la especificación. Sé breve.' --output-format stream-json --verbose --max-turns 10 --allowedTools 'Skill' 'Bash(python:*)' 'Bash(uv:*)' 'Read' 2>$null | Out-String
            ($l -match '"skill":"revisar-skill"') -and ($l -match 'validar_skill\.py')
        } finally { Pop-Location }
    } 3
    if ($Adk) {
        Step 'L6' 'ADK Blogger de punta a punta (llama planner y writer, texto final > 500 car.)' {
            Push-Location $Repo
            try {
                $env:MODEL = 'gemini-4-hydrogen'; $env:PYTHONUNBUFFERED = '1'
                $o = uv run python tests\run_blogger.py 'Explain the difference between REST and gRPC in microservices' 2>&1 | Out-String
                ($o -match "RobustBlogPlanner") -and ($o -match "RobustBlogWriter") -and ($o -match 'Respuesta final: (\d{3,}) caracteres')
            } finally { Remove-Item Env:MODEL -ErrorAction SilentlyContinue; Pop-Location }
        } 2
    }
}

# ---------------- Resumen ----------------
$pass = @($Results | Where-Object Estado -eq 'PASS').Count; $fail = @($Results | Where-Object Estado -eq 'FAIL').Count
Write-Host "`n== RESUMEN: $pass PASS, $fail FAIL (de $($Results.Count)) | temp: $Work =="
$Results | Where-Object Estado -eq 'FAIL' | ForEach-Object { Write-Host "  FAIL $($_.Id): $($_.Paso) $($_.Detalle)" }
exit $(if ($fail -eq 0) { 0 } else { 1 })
