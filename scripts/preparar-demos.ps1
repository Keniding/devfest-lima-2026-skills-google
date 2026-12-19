<#
Regenera las carpetas de demo del taller (instala skills reales con la CLI `skills`).
Uso: pwsh scripts\preparar-demos.ps1
Crea en demos\:
  claude       Claude Code + gemini-api + revisar-skill (preguntas y comandos /)
  ab-control   Claude Code, SIN skills (control del A/B)
  ab-gemini-api Claude Code + gemini-api (google/skills)
  own-skill    Claude Code + revisar-skill (ruta local)
  agy-control  Antigravity, SIN skills
  agy          Antigravity + gemini-api + revisar-skill
#>
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Demos = Join-Path $Repo 'demos'
$Own = Join-Path $Repo 'skills'

function Nueva([string]$n) { $d = Join-Path $Demos $n; New-Item -ItemType Directory -Force $d | Out-Null; $d }
function Instalar([string]$dir, [string]$src, [string]$skill, [string]$agente) {
    Push-Location $dir
    try {
        npx --yes skills add $src -s $skill -a $agente -y *> $null
        if ($LASTEXITCODE -ne 0) { throw "Falló: skills add $src -s $skill -a $agente" }
        Write-Host "  OK  $(Split-Path -Leaf $dir): $skill ($agente)"
    } finally { Pop-Location }
}

$claude = Nueva 'claude'
Instalar $claude 'google/skills' 'gemini-api' 'claude-code'
Instalar $claude $Own 'revisar-skill' 'claude-code'
Nueva 'ab-control' | Out-Null
Nueva 'agy-control' | Out-Null
Instalar (Nueva 'ab-gemini-api') 'google/skills' 'gemini-api' 'claude-code'
Instalar (Nueva 'own-skill') $Own 'revisar-skill' 'claude-code'
$agy = Nueva 'agy'
Instalar $agy 'google/skills' 'gemini-api' 'antigravity'
Instalar $agy $Own 'revisar-skill' 'antigravity'
Write-Host "Listo. Demos en $Demos"
