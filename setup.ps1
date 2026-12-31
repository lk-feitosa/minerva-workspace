# =======================================================
#   🐍 MINERVA ECOSYSTEM - POWERSHELL SETUP
# =======================================================
param(
    [switch]$SkipSkills,
    [switch]$SkipTools
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ParentDir = Split-Path -Parent $ScriptDir
$SkillsDir = Join-Path $ScriptDir "skills"
$ManifestPath = Join-Path $ScriptDir "skills-manifest.json"
$MinervaHome = Join-Path $HOME ".minerva"

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "  🐍 MINERVA ECOSYSTEM - SETUP GLOBAL (~/.minerva)" -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "[*] Repositorio: $ScriptDir" -ForegroundColor Gray
Write-Host ""

function Normalize-PathString([string]$p) {
    if ([string]::IsNullOrWhiteSpace($p)) { return "" }
    return $p.TrimEnd('\', '/').ToLowerInvariant()
}

function Migrate-LegacySkills {
    param([string]$LegacySkillsDir)

    if (-not (Test-Path $LegacySkillsDir)) { return }
    $item = Get-Item $LegacySkillsDir -Force
    $isReparse = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
    if ($isReparse) {
        $target = Normalize-PathString ($item.Target | Select-Object -First 1)
        if ($target -eq (Normalize-PathString $SkillsDir)) { return }
    }

    if ((Normalize-PathString $LegacySkillsDir) -eq (Normalize-PathString $SkillsDir)) { return }

    if ($isReparse) {
        [System.IO.Directory]::Delete($LegacySkillsDir)
        return
    }

    Write-Host "    [~] Vasculhando skills existentes em $LegacySkillsDir..." -ForegroundColor Yellow
    if (-not (Test-Path $SkillsDir)) { New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null }

    foreach ($entry in (Get-ChildItem -Path $LegacySkillsDir -Directory -Force)) {
        $dest = Join-Path $SkillsDir $entry.Name
        if (-not (Test-Path $dest)) {
            Move-Item -Path $entry.FullName -Destination $dest -Force
            Write-Host "        [+] Migrada para .minerva/skills/: $($entry.Name)" -ForegroundColor Green
        } else {
            Remove-Item -Path $entry.FullName -Recurse -Force
            Write-Host "        [-] Duplicata ignorada/removida: $($entry.Name)" -ForegroundColor DarkGray
        }
    }

    $remaining = Get-ChildItem -Path $LegacySkillsDir -Force
    if ($remaining.Count -eq 0) {
        Remove-Item -Path $LegacySkillsDir -Force
    } else {
        $stamp = Get-Date -Format "yyyyMMddHHmmss"
        $backup = "$LegacySkillsDir.backup.$stamp"
        Move-Item -Path $LegacySkillsDir -Destination $backup -Force
        Write-Host "    [!] Arquivos extras preservados em: $backup" -ForegroundColor Yellow
    }
}

function Ensure-Junction {
    param([string]$LinkPath, [string]$TargetPath)
    if ((Normalize-PathString $LinkPath) -eq (Normalize-PathString $TargetPath)) {
        Write-Host "    [=] Raiz canonica ja configurada: $LinkPath" -ForegroundColor DarkGreen
        return
    }
    $parent = Split-Path -Parent $LinkPath
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }

    if (Test-Path $LinkPath) {
        $item = Get-Item $LinkPath -Force
        $isReparse = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
        $currentTarget = Normalize-PathString ($item.Target | Select-Object -First 1)
        if ($isReparse -and $currentTarget -eq (Normalize-PathString $TargetPath)) {
            Write-Host "    [=] Junction ativa: $LinkPath -> $TargetPath" -ForegroundColor DarkGreen
            return
        }
        if ($isReparse) {
            [System.IO.Directory]::Delete($LinkPath)
        } else {
            Write-Host "    [!] $LinkPath existe como pasta real. Pulando substituicao." -ForegroundColor Yellow
            return
        }
    }

    cmd /c mklink /J "$LinkPath" "$TargetPath" | Out-Null
    Write-Host "    [+] Junction criada: $LinkPath -> $TargetPath" -ForegroundColor Green
}

function Ensure-SkillEntryLinks {
    param([string]$DirPath, [string]$SourceSkillsDir)
    if (-not (Test-Path $DirPath)) { New-Item -ItemType Directory -Path $DirPath -Force | Out-Null }
    $dirItem = Get-Item $DirPath -Force
    $isReparse = [bool]($dirItem.Attributes -band [IO.FileAttributes]::ReparsePoint)
    if ($isReparse) {
        $resolved = Normalize-PathString ($dirItem.Target | Select-Object -First 1)
        if ($resolved -eq (Normalize-PathString $SourceSkillsDir)) { return }
    }
    $created = 0
    $failed = 0
    $preservedReal = 0
    $repaired = 0
    $existingEntries = @{}
    foreach ($entry in (Get-ChildItem -LiteralPath $DirPath -Force -ErrorAction SilentlyContinue)) {
        $existingEntries[$entry.Name] = $entry
    }
    foreach ($skill in (Get-ChildItem -Path $SourceSkillsDir -Directory -Force)) {
        $link = Join-Path $DirPath $skill.Name
        $entry = $existingEntries[$skill.Name]
        if ($null -ne $entry) {
            if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                if (Test-Path -LiteralPath $entry.FullName) { continue }  # link valido
                # Link quebrado: remove o reparse point e recria abaixo.
                cmd /c rmdir "$($entry.FullName)" | Out-Null
                if (Test-Path -LiteralPath $entry.FullName) {
                    $failed++
                    continue
                }
                $repaired++
            } else {
                $preservedReal++
                continue
            }
        }
        cmd /c mklink /J "$link" "$($skill.FullName)" | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $created++
        } else {
            $failed++
        }
    }
    if ($created -gt 0) {
        Write-Host "    [+] $created skills vinculadas em $DirPath (Antigravity/Gemini)" -ForegroundColor Green
    }
    if ($repaired -gt 0) {
        Write-Host "    [~] $repaired links quebrados recriados em $DirPath" -ForegroundColor Yellow
    }
    if ($failed -gt 0) {
        Write-Host "    [!] $failed links falharam em $DirPath (rode o setup novamente como usuario normal, sem restricao de junction)" -ForegroundColor Yellow
    }
    if ($preservedReal -gt 0) {
        Write-Host "    [i] $preservedReal pastas reais preservadas em $DirPath (nao sao links para ~/.minerva/skills)" -ForegroundColor DarkGray
    }
}

Write-Host "[1/6] Migrando layout antigo (.agents -> .minerva) e skills existentes..." -ForegroundColor Cyan
$LegacyAgentsRoot = Join-Path $HOME ".agents"
if (Test-Path $LegacyAgentsRoot) {
    $legacyItem = Get-Item $LegacyAgentsRoot -Force
    $legacyIsReparse = [bool]($legacyItem.Attributes -band [IO.FileAttributes]::ReparsePoint)
    if ($legacyIsReparse) {
        [System.IO.Directory]::Delete($LegacyAgentsRoot)
        Write-Host "    [~] Removido link legado ~/.agents (substituido por ~/.minerva)" -ForegroundColor Yellow
    } else {
        Migrate-LegacySkills (Join-Path $LegacyAgentsRoot "skills")
    }
}

$SkillTargets = @(
    (Join-Path $HOME ".codex\skills"),
    (Join-Path $HOME ".claude\skills"),
    (Join-Path $HOME ".gemini\config\skills"),
    (Join-Path $HOME ".agents\skills")
)
foreach ($st in $SkillTargets) { Migrate-LegacySkills $st }

Write-Host ""
Write-Host "[2/6] Criando raiz ~/.minerva e conectando CLIs sem duplicacao..." -ForegroundColor Cyan
Ensure-Junction $MinervaHome $ScriptDir
foreach ($st in $SkillTargets) { Ensure-Junction $st $SkillsDir }
# Antigravity/Gemini tambem leem estes diretorios; vincula skill por skill para nao esconder skills de terceiros ja presentes.
$AntigravitySkillDirs = @(
    (Join-Path $HOME ".gemini\skills"),
    (Join-Path $HOME ".gemini\antigravity\skills"),
    (Join-Path $HOME ".gemini\antigravity-cli\skills")
)
foreach ($ad in $AntigravitySkillDirs) { Ensure-SkillEntryLinks $ad $SkillsDir }

Write-Host ""
Write-Host "[3/6] Verificando ferramentas no PATH..." -ForegroundColor Cyan
$HasNode = [bool](Get-Command node -ErrorAction SilentlyContinue)
$HasGit = [bool](Get-Command git -ErrorAction SilentlyContinue)
$HasPython = [bool](Get-Command python -ErrorAction SilentlyContinue) -or [bool](Get-Command py -ErrorAction SilentlyContinue) -or [bool](Get-Command python3 -ErrorAction SilentlyContinue)
$HasRtk = [bool](Get-Command rtk -ErrorAction SilentlyContinue)
$HasGraphify = [bool](Get-Command graphify -ErrorAction SilentlyContinue)
if ($HasNode) { Write-Host "    [+] Node.js detectado" -ForegroundColor Green } else { Write-Host "    [-] Node.js nao encontrado (necessario para npx skills / context-mode)" -ForegroundColor Yellow }
if ($HasPython) { Write-Host "    [+] Python detectado" -ForegroundColor Green } else { Write-Host "    [-] Python nao encontrado (necessario para /minerva e, no --full, para painel-agents / kanban-agents)" -ForegroundColor Yellow }
if ($HasGit) { Write-Host "    [+] Git detectado" -ForegroundColor Green } else { Write-Host "    [-] Git nao encontrado" -ForegroundColor Yellow }
if ($HasRtk) { Write-Host "    [+] rtk detectado (hook local por projeto habilitado)" -ForegroundColor Green } else { Write-Host "    [i] Opcional: instale rtk (github.com/rtk-ai/rtk/releases)" -ForegroundColor DarkGray }
if ($HasGraphify) { Write-Host "    [+] graphify detectado (grafo AST por projeto habilitado)" -ForegroundColor Green } else { Write-Host "    [i] Opcional: uv tool install graphifyy" -ForegroundColor DarkGray }

$McpConfigPath = Join-Path $ScriptDir "mcp_config.json"
if (Test-Path $McpConfigPath) {
    Write-Host ""
    Write-Host "[4/6] Sincronizando MCPs globais nos CLIs sem duplicar..." -ForegroundColor Cyan
    $baseMcp = (Get-Content $McpConfigPath -Raw | ConvertFrom-Json).mcpServers
    $mcpTargets = @(
        (Join-Path $HOME ".gemini\mcp_config.json"),
        (Join-Path $HOME ".claude.json")
    )
    foreach ($t in $mcpTargets) {
        if (-not (Test-Path $t) -and (-not $t.EndsWith("mcp_config.json"))) { continue }
        $tParent = Split-Path -Parent $t
        if (-not (Test-Path $tParent)) { New-Item -ItemType Directory -Path $tParent -Force | Out-Null }
        $doc = if (Test-Path $t) {
            try { Get-Content $t -Raw | ConvertFrom-Json } catch { $null }
        } else {
            [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
        }
        if ($null -eq $doc) { continue }
        if (-not $doc.PSObject.Properties["mcpServers"]) {
            $doc | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue ([pscustomobject]@{})
        }
        $added = 0
        foreach ($prop in $baseMcp.PSObject.Properties) {
            if (-not $doc.mcpServers.PSObject.Properties[$prop.Name]) {
                $doc.mcpServers | Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value
                $added++
            }
        }
        foreach ($obsolete in @("kan", "magicpath")) {
            if ($doc.mcpServers.PSObject.Properties[$obsolete]) {
                $doc.mcpServers.PSObject.Properties.Remove($obsolete)
            }
        }
        $jsonOut = $doc | ConvertTo-Json -Depth 10
        [System.IO.File]::WriteAllText($t, $jsonOut + "`n", [System.Text.UTF8Encoding]::new($false))
        Write-Host "    [+] $t (+$added novos, duplicatas ignoradas)" -ForegroundColor Green
    }
}

if (-not $SkipSkills -and $HasNode -and (Test-Path $ManifestPath)) {
    Write-Host ""
    Write-Host "[5/6] Instalando todas as skills do projeto via skills.sh..." -ForegroundColor Cyan
    $manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
    foreach ($pkg in $manifest.packages) {
        $skillArgs = @($pkg.skills)
        Write-Host "    -> $($pkg.repo) ($($skillArgs -join ', '))" -ForegroundColor Gray
        try {
            & npx -y skills add $pkg.repo -s @skillArgs -g -y
            if ($LASTEXITCODE -ne 0) {
                Write-Host "    [!] Aviso: retorno $LASTEXITCODE ao instalar $($pkg.repo)" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "    [!] Aviso: falha ao instalar $($pkg.repo) ($($_.Exception.Message))" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host ""
    Write-Host "[5/6] Instalacao de skills pulada (-SkipSkills ou Node ausente)." -ForegroundColor Yellow
}

if (-not $SkipTools -and $HasGit -and (Test-Path $ManifestPath)) {
    Write-Host ""
    Write-Host "[6/6] Verificando repositorios companheiros (painel-agents & kanban-agents)..." -ForegroundColor Cyan
    $manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
    $toolsFallbackDir = Join-Path $ScriptDir "tools"
    foreach ($tool in $manifest.companion_repos) {
        $siblingPath = Join-Path $ParentDir $tool.name
        $localToolPath = Join-Path $toolsFallbackDir $tool.name
        $envOverride = if ($tool.name -eq "painel-agents") { $env:MINERVA_PAINEL_DIR } elseif ($tool.name -eq "kanban-agents") { $env:MINERVA_KANBAN_DIR } else { $null }
        if ($envOverride -and (Test-Path $envOverride)) {
            Write-Host "    [+] $($tool.name) encontrado via env em $envOverride" -ForegroundColor Green
        } elseif ($env:MINERVA_TOOLS_DIR -and (Test-Path (Join-Path $env:MINERVA_TOOLS_DIR $tool.name))) {
            Write-Host "    [+] $($tool.name) encontrado via MINERVA_TOOLS_DIR" -ForegroundColor Green
        } elseif (Test-Path $siblingPath) {
            Write-Host "    [+] $($tool.name) encontrado em $siblingPath" -ForegroundColor Green
        } elseif (Test-Path $localToolPath) {
            Write-Host "    [+] $($tool.name) encontrado em $localToolPath" -ForegroundColor Green
        } else {
            if (-not (Test-Path $toolsFallbackDir)) { New-Item -ItemType Directory -Path $toolsFallbackDir -Force | Out-Null }
            Write-Host "    -> Clonando $($tool.url) em $localToolPath..." -ForegroundColor Gray
            git clone $tool.url $localToolPath
        }
    }
}

# Re-vincula apos instalar o catalogo em [5/6]: skills novas tambem entram nos diretorios do Antigravity/Gemini.
Write-Host ""
Write-Host "[links] Atualizando links de skills do Antigravity/Gemini..."
foreach ($ad in $AntigravitySkillDirs) { Ensure-SkillEntryLinks $ad $SkillsDir }
Write-Host "    [i] Se instalar mais skills depois (npx skills add), rode /minerva-setup de novo para vincula-las."

Write-Host ""
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "  🎉 SETUP CONCLUIDO! Mapa de Enderecos Salvos no PC:" -ForegroundColor Green
Write-Host "  • Raiz Global Minerva : $MinervaHome" -ForegroundColor White
Write-Host "  • Skills Unificadas   : $MinervaHome\skills" -ForegroundColor White
Write-Host "  • MCPs Globais Base   : $MinervaHome\mcp_config.json" -ForegroundColor White
Write-Host "  • Painel de Agentes   : $MinervaHome\tools\painel-agents (http://localhost:3333)" -ForegroundColor White
Write-Host "  • Kanban Minimalista  : $MinervaHome\tools\kanban-agents (http://localhost:3334)" -ForegroundColor White
Write-Host "  -> Ao abrir um projeto: 1º Selecione a Persona Minerva | 2º Rode /minerva" -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan
