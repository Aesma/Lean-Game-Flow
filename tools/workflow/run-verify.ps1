param(
    [switch]$Fast,
    [string]$RepoRoot = ""
)

$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

if (-not $RepoRoot) {
    $top = (& git rev-parse --show-toplevel 2>$null)
    if ($LASTEXITCODE -eq 0 -and $top) {
        $RepoRoot = ($top.Trim() -replace '/', '\')
    } else {
        $RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    }
}

Write-Host "=== Lean-Game-Flow 统一验证 ($RepoRoot) ==="
$failed = $false

# 1. JSON 数据文件语法校验
$jsonRoots = @("assets\data", "data") | ForEach-Object { Join-Path $RepoRoot $_ } | Where-Object { Test-Path -LiteralPath $_ }
$jsonFiles = @()
foreach ($jr in $jsonRoots) {
    $jsonFiles += Get-ChildItem -LiteralPath $jr -Recurse -File -Filter "*.json" -ErrorAction SilentlyContinue
}
if ($jsonFiles.Count -gt 0) {
    $badJson = 0
    foreach ($jf in $jsonFiles) {
        try {
            $null = (Get-Content -LiteralPath $jf.FullName -Raw -Encoding UTF8 | ConvertFrom-Json)
        } catch {
            Write-Host "[FAIL] 无效 JSON: $($jf.FullName) — $($_.Exception.Message)"
            $badJson++
            $failed = $true
        }
    }
    if ($badJson -eq 0) {
        Write-Host "[PASS] JSON 校验通过 ($($jsonFiles.Count) 个文件)"
    }
} else {
    Write-Host "[SKIP] 未发现 assets/data 或 data 下的 JSON 文件"
}

# 2. C# / .NET 编译检查（若存在 .sln 或 .csproj）
$slnOrProj = Get-ChildItem -LiteralPath $RepoRoot -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in ".sln", ".csproj" } | Select-Object -First 1
if ($slnOrProj) {
    $dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($dotnet) {
        Write-Host "[RUN ] dotnet build $($slnOrProj.Name) ..."
        & dotnet build $slnOrProj.FullName --nologo -v minimal
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[FAIL] dotnet build 失败"
            $failed = $true
        } else {
            Write-Host "[PASS] dotnet build 通过"
        }
    } else {
        Write-Host "[WARN] 检测到 $($slnOrProj.Name) 但未找到 dotnet 命令，已跳过编译"
    }
} else {
    Write-Host "[SKIP] 未检测到根级 .sln / .csproj"
}

# 3. 项目自定义内容表校验脚本（M2+ 扩展点）
$contentValidator = Join-Path $RepoRoot "tools\validate-content.ps1"
if (Test-Path -LiteralPath $contentValidator) {
    Write-Host "[RUN ] tools/validate-content.ps1 ..."
    & powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $contentValidator
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] 内容表校验失败"
        $failed = $true
    } else {
        Write-Host "[PASS] 内容表校验通过"
    }
}

# 4. 自动化测试入口（-Fast 时跳过）
if ($Fast) {
    Write-Host "[SKIP] -Fast 模式已跳过测试套件"
} else {
    $projectTestRunner = Join-Path $RepoRoot "tools\run-tests.ps1"
    if (Test-Path -LiteralPath $projectTestRunner) {
        Write-Host "[RUN ] tools/run-tests.ps1 ..."
        $pwshCmd = Get-Command pwsh -ErrorAction SilentlyContinue
        if ($pwshCmd) {
            & pwsh -NoProfile -File $projectTestRunner
        } else {
            & powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $projectTestRunner
        }
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[FAIL] 项目测试未通过"
            $failed = $true
        } else {
            Write-Host "[PASS] 项目测试全部通过"
        }
    } else {
        $testProj = Get-ChildItem -LiteralPath (Join-Path $RepoRoot "tests") -Recurse -File -Filter "*.csproj" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($testProj -and (Get-Command dotnet -ErrorAction SilentlyContinue)) {
            Write-Host "[RUN ] dotnet test $($testProj.Name) ..."
            & dotnet test $testProj.FullName --nologo
            if ($LASTEXITCODE -ne 0) {
                Write-Host "[FAIL] dotnet test 未通过"
                $failed = $true
            } else {
                Write-Host "[PASS] dotnet test 通过"
            }
        } else {
            Write-Host "[SKIP] 未配置 tools/run-tests.ps1 或 tests/*.csproj（建议 M1 转正时补齐）"
        }
    }
}

if ($failed) {
    Write-Host "=== 验证结果: FAIL ==="
    exit 1
}

Write-Host "=== 验证结果: PASS ==="
exit 0
