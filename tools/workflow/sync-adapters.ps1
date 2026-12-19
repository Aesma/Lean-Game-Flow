param(
    [string]$RepoRoot = ""
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

if (-not $RepoRoot) {
    $RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
}

$sourceSkills = Join-Path $RepoRoot ".agents\skills"
if (-not (Test-Path -LiteralPath $sourceSkills)) {
    Write-Error "未找到技能源目录: $sourceSkills"
    exit 1
}

$targets = @(
    (Join-Path $RepoRoot ".claude\skills"),
    (Join-Path $RepoRoot ".cursor\skills")
)

foreach ($dst in $targets) {
    if (Test-Path -LiteralPath $dst) {
        Remove-Item -LiteralPath $dst -Recurse -Force
    }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
    Copy-Item -Path (Join-Path $sourceSkills "*") -Destination $dst -Recurse -Force
    Write-Host "[SYNC] 已同步 .agents/skills -> $dst"
}

Write-Host "[DONE] Claude Code 与 Cursor 技能镜像同步完成。"
