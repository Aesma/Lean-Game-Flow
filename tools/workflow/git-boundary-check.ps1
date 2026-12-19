param(
    [string]$RepoRoot = "",
    [switch]$Strict
)

$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

if (-not $RepoRoot) {
    $top = (& git rev-parse --show-toplevel 2>$null)
    if ($LASTEXITCODE -eq 0 -and $top) {
        $RepoRoot = ($top.Trim() -replace '/', '\')
    } else {
        Write-Host "[SKIP] 当前目录不是 Git 仓库"
        exit 0
    }
}

$excludeFile = Join-Path $RepoRoot ".git\info\exclude"
$isolationOn = $Strict.IsPresent
if (-not $isolationOn -and (Test-Path -LiteralPath $excludeFile)) {
    $txt = Get-Content -LiteralPath $excludeFile -Raw -Encoding UTF8
    if ($txt -match 'Lean-Game-Flow') { $isolationOn = $true }
}

if (-not $isolationOn) {
    Write-Host "[INFO] 当前仓库未启用工作流框架隔离（工作流文件允许随仓库跟踪）。"
    exit 0
}

$workflowRegex = '^(\.agents/|\.codex/|\.claude/|\.cursor/|tools/workflow/|AGENTS\.md$|CLAUDE\.md$|src/(.+/)?AGENTS\.md$|prototypes/AGENTS\.md$|\.legacy-cgs-backup-)'

$stagedRaw = (& git -C $RepoRoot diff --cached --name-only 2>$null)
$stagedLeaks = @()
foreach ($f in @($stagedRaw)) {
    if ($f) {
        $norm = $f -replace '\\', '/'
        if ($norm -match $workflowRegex) { $stagedLeaks += $norm }
    }
}

if ($stagedLeaks.Count -gt 0) {
    Write-Host "[FAIL] 暂存区检测到被隔离的工作流路径（请 git reset HEAD <路径> 移出）:"
    foreach ($l in $stagedLeaks) { Write-Host "  - $l" }
    exit 1
}

Write-Host "[PASS] Git 交付边界干净，未发现工作流框架路径混入暂存区。"
exit 0
