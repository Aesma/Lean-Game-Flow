param(
    [Parameter(Mandatory = $true)]
    [string]$Target,

    [string[]]$Platform = @("all"),

    [switch]$TrackWorkflowInGit,
    [switch]$ForceDocs
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

$TemplateRoot = $PSScriptRoot
if (-not (Test-Path -LiteralPath $Target)) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
}
$Target = (Resolve-Path -LiteralPath $Target).Path

# Parse platform list (supports -Platform all or -Platform codex,antigravity)
$rawPlatforms = @()
foreach ($p in $Platform) {
    $rawPlatforms += ($p -split ',') | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ }
}
$valid = @("all", "codex", "antigravity", "claude", "cursor", "pi")
foreach ($p in $rawPlatforms) {
    if ($p -notin $valid) {
        throw "不支持的平台参数: $p（可选: all, codex, antigravity, claude, cursor, pi）"
    }
}
$useAll         = $rawPlatforms -contains "all"
$useCodex       = $useAll -or ($rawPlatforms -contains "codex")
$useAntigravity = $useAll -or ($rawPlatforms -contains "antigravity")
$useClaude      = $useAll -or ($rawPlatforms -contains "claude")
$useCursor      = $useAll -or ($rawPlatforms -contains "cursor")
$usePi          = $useAll -or ($rawPlatforms -contains "pi")

Write-Host "=== 安装 Lean-Game-Flow ==="
Write-Host "目标目录: $Target"
Write-Host "启用平台: Codex=$useCodex | Antigravity=$useAntigravity | ClaudeCode=$useClaude | Cursor=$useCursor | Pi=$usePi"

function Copy-FileSafe([string]$srcRel, [string]$dstRel, [bool]$overwrite = $true) {
    $src = Join-Path $TemplateRoot $srcRel
    $dst = Join-Path $Target $dstRel
    $dir = Split-Path $dst -Parent
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    if ((Test-Path -LiteralPath $dst) -and (-not $overwrite)) {
        Write-Host "[KEEP ] 保留已有文件: $dstRel"
        return
    }
    Copy-Item -LiteralPath $src -Destination $dst -Force
    Write-Host "[WRITE] $dstRel"
}

function Copy-DirClean([string]$srcRel, [string]$dstRel) {
    $src = Join-Path $TemplateRoot $srcRel
    $dst = Join-Path $Target $dstRel
    if (Test-Path -LiteralPath $dst) {
        Remove-Item -LiteralPath $dst -Recurse -Force
    }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
    Copy-Item -Path (Join-Path $src "*") -Destination $dst -Recurse -Force
    Write-Host "[SYNC ] $dstRel"
}

# 1. Shared core files
Copy-FileSafe "AGENTS.md" "AGENTS.md" $true
Copy-DirClean "tools\workflow" "tools\workflow"

# 2. Directory-scoped rules
Copy-FileSafe "src-rules\src\gameplay\AGENTS.md" "src\gameplay\AGENTS.md" $true
Copy-FileSafe "src-rules\src\core\AGENTS.md" "src\core\AGENTS.md" $true
Copy-FileSafe "src-rules\src\ui\AGENTS.md" "src\ui\AGENTS.md" $true
Copy-FileSafe "src-rules\prototypes\AGENTS.md" "prototypes\AGENTS.md" $true

# 3. Lean living docs (non-destructive by default)
$workflowDocs = @("GAME_BRIEF.md", "ROADMAP.md", "ARCHITECTURE.md", "GODOT_GOTCHAS.md", "NEXT.md")
foreach ($doc in $workflowDocs) {
    Copy-FileSafe "docs\workflow\$doc" "docs\workflow\$doc" $ForceDocs.IsPresent
}

# 4. Platform adapters
if ($useCodex -or $useAntigravity -or $usePi) {
    Copy-DirClean ".agents\skills" ".agents\skills"
}

if ($useAntigravity) {
    Copy-FileSafe ".agents\hooks.json" ".agents\hooks.json" $true
}

if ($useCodex) {
    Copy-FileSafe ".codex\config.toml" ".codex\config.toml" $true
    Copy-FileSafe ".codex\hooks.json" ".codex\hooks.json" $true
}

if ($useClaude) {
    Copy-FileSafe "CLAUDE.md" "CLAUDE.md" $true
    Copy-FileSafe ".claude\settings.json" ".claude\settings.json" $true
    Copy-DirClean ".agents\skills" ".claude\skills"
}

if ($useCursor) {
    Copy-DirClean ".cursor\rules" ".cursor\rules"
    Copy-FileSafe ".cursor\hooks.json" ".cursor\hooks.json" $true
    Copy-DirClean ".agents\skills" ".cursor\skills"
}

if ($usePi) {
    Copy-FileSafe ".pi\extensions\lean-game-flow.ts" ".pi\extensions\lean-game-flow.ts" $true
}

# 5. Optional Git isolation via .git/info/exclude (default ON unless -TrackWorkflowInGit)
$gitDir = Join-Path $Target ".git"
if ((-not $TrackWorkflowInGit) -and (Test-Path -LiteralPath $gitDir)) {
    $infoDir = Join-Path $gitDir "info"
    if (-not (Test-Path -LiteralPath $infoDir)) {
        New-Item -ItemType Directory -Path $infoDir -Force | Out-Null
    }
    $excludeFile = Join-Path $infoDir "exclude"
    $existing = ""
    if (Test-Path -LiteralPath $excludeFile) {
        $existing = Get-Content -LiteralPath $excludeFile -Raw -Encoding UTF8
    }

    $beginMarker = "# Lean-Game-Flow BEGIN"
    $endMarker   = "# Lean-Game-Flow END"
    $block = @"
$beginMarker
.agents/
.codex/
.claude/
.cursor/
.pi/
tools/workflow/
AGENTS.md
CLAUDE.md
src/**/AGENTS.md
prototypes/AGENTS.md
$endMarker
"@
    if ($existing -match '(?s)# Lean-Game-Flow BEGIN.*?# Lean-Game-Flow END') {
        $updated = [regex]::Replace($existing, '(?s)# Lean-Game-Flow BEGIN.*?# Lean-Game-Flow END', $block)
    } else {
        $sep = if ($existing -and -not $existing.EndsWith("`n")) { "`n`n" } elseif ($existing) { "`n" } else { "" }
        $updated = $existing + $sep + $block + "`n"
    }
    [System.IO.File]::WriteAllText($excludeFile, $updated, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[GIT  ] 已更新 .git/info/exclude（隔离工作流框架文件，保留 docs/workflow/ 供项目跟踪）"

    $trackedAgents = (& git -C $Target ls-files "AGENTS.md")
    if ($trackedAgents) {
        Write-Host "[NOTE ] 检测到根 AGENTS.md 已被 Git 跟踪；若希望将其从仓库历史中隔离（保留本地文件），请执行: git rm --cached AGENTS.md"
    }
}

Write-Host "=== 安装完成 ==="
Write-Host "下一步: 在新项目运行 init-game；在已有文档的老项目（如 Zhuo01/Zhuo02）运行 adopt-docs。"
