<#
.SYNOPSIS
    Синхронизирует обвязку d1pex-harness (правила, скиллы, хуки) для Codex, Antigravity и Claude Code.
.PARAMETER Mode
    Link (по умолчанию) - создает NTFS Junction напрямую на каталог репозитория (единый источник правды).
    Copy - копирует файлы (для переноса на другую машину).
.PARAMETER DryRun
    Только показать планируемые действия без изменения файлов.
#>
[CmdletBinding()]
param(
    [ValidateSet("Link", "Copy")]
    [string]$Mode = "Link",
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$LayoutPath = Join-Path $RepoRoot "harness-layout.json"
$Layout = Get-Content -Raw -Encoding UTF8 $LayoutPath | ConvertFrom-Json

function Resolve-UserPath([string]$PathStr) {
    if ($PathStr.StartsWith("~/")) {
        return Join-Path $HOME ($PathStr.Substring(2).Replace("/", "\"))
    }
    return $PathStr.Replace("/", "\")
}

function Remove-DirOrJunction([string]$TargetPath) {
    if (-not (Test-Path -LiteralPath $TargetPath)) { return }
    $item = Get-Item -LiteralPath $TargetPath -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        if ($DryRun) { Write-Host "[DRY] rmdir junction: $TargetPath"; return }
        cmd /c "rmdir `"$TargetPath`"" | Out-Null
    } else {
        if ($DryRun) { Write-Host "[DRY] remove dir: $TargetPath"; return }
        Remove-Item -LiteralPath $TargetPath -Recurse -Force
    }
}

function Sync-Directory([string]$SourcePath, [string]$TargetPath, [switch]$ForceCopy) {
    if (-not (Test-Path -LiteralPath $SourcePath)) {
        Write-Warning "Источник не найден: $SourcePath"
        return
    }
    $parent = Split-Path $TargetPath -Parent
    if (-not (Test-Path -LiteralPath $parent) -and -not $DryRun) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    if ($Mode -eq "Link" -and -not $ForceCopy) {
        if (Test-Path -LiteralPath $TargetPath) {
            $item = Get-Item -LiteralPath $TargetPath -Force
            if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -and ($item.Target -eq $SourcePath)) {
                return
            }
            Remove-DirOrJunction $TargetPath
        }
        if ($DryRun) {
            Write-Host "[DRY] junction: $TargetPath -> $SourcePath"
        } else {
            New-Item -ItemType Junction -Path $TargetPath -Target $SourcePath | Out-Null
            Write-Host "[LINK] $TargetPath -> $SourcePath"
        }
    } else {
        if (Test-Path -LiteralPath $TargetPath) {
            Remove-DirOrJunction $TargetPath
        }
        if ($DryRun) {
            Write-Host "[DRY] copy: $SourcePath -> $TargetPath"
        } else {
            Copy-Item -LiteralPath $SourcePath -Destination $TargetPath -Recurse -Force
            Write-Host "[COPY] $TargetPath"
        }
    }
}

function Write-Utf8NoBom([string]$PathStr, [string]$Content) {
    if ($DryRun) {
        Write-Host "[DRY] write file: $PathStr ($($Content.Length) chars)"
        return
    }
    $parent = Split-Path $PathStr -Parent
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $enc = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($PathStr, $Content, $enc)
}

Write-Host "=== d1pex-harness sync (Mode=$Mode, DryRun=$DryRun) ==="

# 1. Сборка и раскладка правил (core.md + дельта агента; локальный rules/local-infra.md идет только в deployPath)
$coreContent = (Get-Content -Raw -Encoding UTF8 (Join-Path $RepoRoot $Layout.rules.core)).TrimEnd()
$localInfraPath = Join-Path $RepoRoot "rules\local-infra.md"
$localInfraContent = if (Test-Path -LiteralPath $localInfraPath) { (Get-Content -Raw -Encoding UTF8 $localInfraPath).TrimEnd() } else { "" }
foreach ($prop in $Layout.rules.targets.PSObject.Properties) {
    $agent = $prop.Name
    $cfg = $prop.Value
    $deltaContent = (Get-Content -Raw -Encoding UTF8 (Join-Path $RepoRoot $cfg.delta)).TrimEnd()
    $combinedRepo = ($coreContent + "`n`n" + $deltaContent + "`n") -replace "`r`n", "`n"
    $repoOut = Join-Path $RepoRoot $cfg.repoOutput
    Write-Utf8NoBom $repoOut $combinedRepo

    $deployOut = Resolve-UserPath $cfg.deployPath
    $deployBody = if ($localInfraContent) { $combinedRepo.TrimEnd() + "`n`n" + $localInfraContent + "`n" } else { $combinedRepo }
    $combinedDeploy = ($cfg.frontmatter + $deployBody) -replace "`r`n", "`n"
    Write-Utf8NoBom $deployOut $combinedDeploy
    Write-Host "[RULE] $agent -> $repoOut & $deployOut ($([System.Text.Encoding]::UTF8.GetByteCount($combinedDeploy)) B)"
}

# 2. Очистка устаревших и перенесенных скиллов
$agentsSkillsDir = Resolve-UserPath "~/.agents/skills"
$codexSkillsDir  = Resolve-UserPath "~/.codex/skills"
$claudeSkillsDir = Resolve-UserPath "~/.claude/skills"
$agySkillsDir    = Resolve-UserPath "~/.gemini/config/plugins/d1pex-harness/skills"

foreach ($name in $Layout.cleanupFromAgentsSkills) {
    $p = Join-Path $agentsSkillsDir $name
    if (Test-Path -LiteralPath $p) {
        Write-Host "[CLEAN] removing $p"
        Remove-DirOrJunction $p
    }
}
foreach ($name in $Layout.cleanupFromClaudeSkills) {
    $p = Join-Path $claudeSkillsDir $name
    if (Test-Path -LiteralPath $p) {
        Write-Host "[CLEAN] removing $p"
        Remove-DirOrJunction $p
    }
}
if ($Layout.PSObject.Properties["cleanupFromCodexSkills"]) {
    foreach ($name in $Layout.cleanupFromCodexSkills) {
        $p = Join-Path $codexSkillsDir $name
        if (Test-Path -LiteralPath $p) {
            Write-Host "[CLEAN] removing $p"
            Remove-DirOrJunction $p
        }
    }
}

# 3. Раскладка скиллов по слоям
$repoSkillsRoot = Join-Path $RepoRoot "skills"

foreach ($s in $Layout.skills.shared) {
    $src = Join-Path $repoSkillsRoot $s
    # Antigravity на Windows не индексирует NTFS Junction в ~/.agents/skills, поэтому туда всегда копируем обычные папки
    Sync-Directory $src (Join-Path $agentsSkillsDir $s) -ForceCopy
    Sync-Directory $src (Join-Path $claudeSkillsDir $s)
}
foreach ($s in $Layout.skills.codexOnly) {
    $src = Join-Path $repoSkillsRoot $s
    Sync-Directory $src (Join-Path $codexSkillsDir $s)
}
foreach ($s in $Layout.skills.claudeExtra) {
    $src = Join-Path $repoSkillsRoot $s
    Sync-Directory $src (Join-Path $claudeSkillsDir $s)
}

# 4. Хуки
$hooksSrc = Join-Path $RepoRoot $Layout.hooks.source
foreach ($t in $Layout.hooks.targets) {
    Sync-Directory $hooksSrc (Resolve-UserPath $t)
}

# 4.5. Внешние наборы скиллов (например, ui-ux-pro-max -> Codex и Claude)
if ($Layout.PSObject.Properties["externalSkillPacks"]) {
    foreach ($pack in $Layout.externalSkillPacks) {
        $packSrc = Resolve-UserPath $pack.source
        if (-not (Test-Path -LiteralPath $packSrc)) {
            Write-Warning "Внешний набор '$($pack.name)' не найден: $packSrc (пропущен)"
            continue
        }
        $packSkills = Get-ChildItem -LiteralPath $packSrc -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md") }
        foreach ($ps in $packSkills) {
            foreach ($t in $pack.targets) {
                $dstDir = Resolve-UserPath $t
                Sync-Directory $ps.FullName (Join-Path $dstDir $ps.Name)
            }
        }
    }
}

# 5. Автопроверка конфликтов и дублей
Write-Host "`n=== Проверка дублей и нераспределенных скиллов ==="
$allDeclared = @($Layout.skills.shared) + @($Layout.skills.codexOnly) + @($Layout.skills.claudeExtra) | Select-Object -Unique
$inRepo = Get-ChildItem $repoSkillsRoot -Directory | Select-Object -ExpandProperty Name
$undeclared = $inRepo | Where-Object { $allDeclared -notcontains $_ }
if ($undeclared) {
    Write-Warning "Скиллы в репо, не указанные в harness-layout.json: $($undeclared -join ', ')"
}

function Get-SkillNames([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir)) { return @() }
    return Get-ChildItem -LiteralPath $Dir -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md") } |
        Select-Object -ExpandProperty Name
}

$sAgents = @(Get-SkillNames $agentsSkillsDir)
$sCodex  = @(Get-SkillNames $codexSkillsDir)
$sAgy    = @(Get-SkillNames $agySkillsDir)

$dupAgy   = @($sAgents | Where-Object { $sAgy -contains $_ })
$dupCodex = @($sAgents | Where-Object { $sCodex -contains $_ })

Write-Host "Shared (~/.agents/skills): $($sAgents.Count)"
Write-Host "Codex-only (~/.codex/skills): $($sCodex.Count)"
Write-Host "AGY-only (d1pex-harness/skills): $($sAgy.Count)"
Write-Host "Дубли AGY (agents vs plugin): $($dupAgy.Count) $($dupAgy -join ', ')"
Write-Host "Дубли Codex (agents vs codex): $($dupCodex.Count) $($dupCodex -join ', ')"

if ($dupAgy.Count -gt 0 -or $dupCodex.Count -gt 0) {
    Write-Error "Обнаружены дубли скиллов!"
    exit 1
}
Write-Host "OK: дублей нет."
