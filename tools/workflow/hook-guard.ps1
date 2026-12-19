param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("codex", "antigravity", "claude", "cursor", "pi")]
    [string]$Platform,

    [Parameter(Mandatory = $true)]
    [ValidateSet("SessionStart", "PreToolUse")]
    [string]$Event
)

$ErrorActionPreference = "SilentlyContinue"
[Console]::InputEncoding  = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

function Read-StdinPayload {
    if (-not [Console]::IsInputRedirected) { return $null }
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    $clean = $raw.TrimStart([char]0xFEFF).Trim()
    if (-not $clean) { return $null }
    try {
        return ($clean | ConvertFrom-Json)
    } catch {
        return $null
    }
}

function Resolve-RepoRoot($payload) {
    $candidates = @()
    if ($payload) {
        if ($payload.cwd) { $candidates += [string]$payload.cwd }
        if ($payload.workspacePaths -and $payload.workspacePaths.Count -gt 0) {
            $candidates += [string]$payload.workspacePaths[0]
        }
        if ($payload.workspace_roots -and $payload.workspace_roots.Count -gt 0) {
            $candidates += [string]$payload.workspace_roots[0]
        }
    }
    $candidates += (Get-Location).Path
    $scriptRepo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $candidates += $scriptRepo

    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) {
            $top = (& git -C $c rev-parse --show-toplevel 2>$null)
            if ($LASTEXITCODE -eq 0 -and $top) {
                return ($top.Trim() -replace '/', '\')
            }
        }
    }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath (Join-Path $c "AGENTS.md"))) {
            return $c
        }
    }
    return $scriptRepo
}

function Extract-Command($payload, [string]$plat) {
    if (-not $payload) { return "" }
    switch ($plat) {
        "antigravity" {
            if ($payload.toolCall -and $payload.toolCall.args) {
                if ($payload.toolCall.args.CommandLine) { return [string]$payload.toolCall.args.CommandLine }
                if ($payload.toolCall.args.command) { return [string]$payload.toolCall.args.command }
            }
        }
        "cursor" {
            if ($payload.command) { return [string]$payload.command }
        }
        "pi" {
            if ($payload.command) { return [string]$payload.command }
        }
        default {
            if ($payload.tool_input -and $payload.tool_input.command) {
                return [string]$payload.tool_input.command
            }
            if ($payload.command) { return [string]$payload.command }
        }
    }
    return ""
}

function Emit-SessionStart([string]$plat, [string]$message) {
    switch ($plat) {
        "antigravity" {
            $obj = @{
                injectSteps = @(
                    @{
                        systemMessage = @{
                            systemMessage = $message
                        }
                    }
                )
            }
            Write-Output ($obj | ConvertTo-Json -Depth 6 -Compress)
        }
        "codex" {
            $obj = @{
                hookSpecificOutput = @{
                    hookEventName     = "SessionStart"
                    additionalContext = $message
                }
            }
            Write-Output ($obj | ConvertTo-Json -Depth 6 -Compress)
        }
        "claude" {
            Write-Output $message
        }
        "cursor" {
            Write-Output "{}"
        }
        "pi" {
            Write-Output (@{ context = $message } | ConvertTo-Json -Compress)
        }
    }
    exit 0
}

function Emit-PreToolDecision([string]$plat, [string]$decision, [string]$reason) {
    switch ($plat) {
        "antigravity" {
            if ($decision -eq "deny") {
                Write-Output (@{ decision = "deny"; reason = $reason } | ConvertTo-Json -Compress)
            } elseif ($decision -eq "ask") {
                Write-Output (@{ decision = "force_ask"; reason = $reason } | ConvertTo-Json -Compress)
            } else {
                if ($reason) {
                    Write-Output (@{ decision = "allow"; reason = $reason } | ConvertTo-Json -Compress)
                } else {
                    Write-Output '{"decision":"allow"}'
                }
            }
            exit 0
        }
        "cursor" {
            if ($decision -eq "deny") {
                Write-Output (@{
                    permission    = "deny"
                    user_message  = $reason
                    agent_message = $reason
                } | ConvertTo-Json -Compress)
            } elseif ($decision -eq "ask") {
                Write-Output (@{
                    permission   = "ask"
                    user_message = $reason
                } | ConvertTo-Json -Compress)
            } else {
                Write-Output '{"permission":"allow"}'
            }
            exit 0
        }
        "codex" {
            if ($decision -eq "deny") {
                [Console]::Error.WriteLine("BLOCKED: $reason")
                exit 2
            }
            if ($reason) {
                $obj = @{
                    hookSpecificOutput = @{
                        hookEventName     = "PreToolUse"
                        additionalContext = $reason
                    }
                }
                Write-Output ($obj | ConvertTo-Json -Depth 5 -Compress)
            }
            exit 0
        }
        "claude" {
            if ($decision -eq "deny") {
                [Console]::Error.WriteLine("BLOCKED: $reason")
                exit 2
            }
            if ($reason) {
                Write-Output $reason
            }
            exit 0
        }
        "pi" {
            Write-Output (@{
                decision = $decision
                reason   = $reason
            } | ConvertTo-Json -Compress)
            exit 0
        }
    }
}

function Get-WorkflowMode([string]$repoRoot) {
    $nextPath = Join-Path $repoRoot "docs\workflow\NEXT.md"
    if (Test-Path -LiteralPath $nextPath) {
        $text = Get-Content -LiteralPath $nextPath -Raw -Encoding UTF8
        if ($text -match '(?i)当前模式[^\r\n]*slice') { return "slice" }
        if ($text -match '(?i)当前模式[^\r\n]*proto') { return "proto" }
    }
    return "proto"
}

function Test-WorkflowIsolationEnabled([string]$repoRoot) {
    $excludeFile = Join-Path $repoRoot ".git\info\exclude"
    if (Test-Path -LiteralPath $excludeFile) {
        $txt = Get-Content -LiteralPath $excludeFile -Raw -Encoding UTF8
        if ($txt -match 'Lean-Game-Flow') { return $true }
    }
    return $false
}

$payload  = Read-StdinPayload
$repoRoot = Resolve-RepoRoot $payload

# ======================== SessionStart ========================
if ($Event -eq "SessionStart") {
    $branch = (& git -C $repoRoot rev-parse --abbrev-ref HEAD 2>$null)
    if ($LASTEXITCODE -ne 0 -or -not $branch) { $branch = "(非 Git 目录)" } else { $branch = $branch.Trim() }

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("=== Lean-Game-Flow 会话上下文 ===")
    $lines.Add("分支: $branch")

    $nextPath = Join-Path $repoRoot "docs\workflow\NEXT.md"
    if (Test-Path -LiteralPath $nextPath) {
        $nextLines = Get-Content -LiteralPath $nextPath -Encoding UTF8 | Select-Object -First 32
        $lines.Add("--- docs/workflow/NEXT.md ---")
        foreach ($l in $nextLines) { $lines.Add($l) }
    } else {
        $lines.Add("提示: 尚未初始化 docs/workflow/NEXT.md（新项目用 init-game，老项目用 adopt-docs）。")
    }
    $lines.Add("红线提醒: 遵循 AGENTS.md；代码起手干净、范围克制；未经用户明确同意不执行 git commit / git push。")

    Emit-SessionStart -plat $Platform -message ($lines -join "`n")
}

# ======================== PreToolUse ========================
$cmd = Extract-Command $payload $Platform
if ([string]::IsNullOrWhiteSpace($cmd)) {
    Emit-PreToolDecision -plat $Platform -decision "allow" -reason ""
}

# 1. Hard deny: destructive Git & repo-wipe commands
if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\bpush\b[^\r\n;|&]*(\s--force\b|\s-f\b)') {
    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "禁止强制推送（git push --force / -f），请改用常规推送或由用户手动处理。"
}

if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\breset\b[^\r\n;|&]*--hard\b') {
    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "禁止直接执行 git reset --hard，防止丢失未提交改动；如需回滚请先获用户明确确认并由用户处理。"
}

if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\bclean\b[^\r\n;|&]*\s-[a-z]*f') {
    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "禁止执行 git clean -f 批量删除未跟踪文件。"
}

if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\badd\b[^\r\n;|&]*(\s-f\b|\s--force\b)[^\r\n;|&]*(\.agents|\.codex|\.claude|\.cursor|\.pi|tools[\\/]workflow|AGENTS\.md|CLAUDE\.md)') {
    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "禁止使用 git add -f 强制暂存被隔离的工作流框架路径。"
}

# Prevent wiping entire core folders (src, assets, design) while allowing single-file deletes like src/gameplay/foo.gd
if ($cmd -match '(?i)\b(Remove-Item|ri|rm|rmdir|rd)\b[^\r\n;|&]*(-Recurse|-rf|-r\b|/s\b)' -and
    $cmd -match '(?i)(?:^|[\s"''=])(?:\.[\\/])?(src|assets|design)[\\/]?($|[\s"'';|&])') {
    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "拦截了疑似整目录删除核心文件夹（src/assets/design）的危险命令。"
}

# 2. Git commit validation & manual confirmation gate
if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\bcommit\b' -and $cmd -notmatch '(?i)(--help|--dry-run)') {
    $stagedRaw = (& git -C $repoRoot diff --cached --name-only 2>$null)
    $staged = @()
    if ($LASTEXITCODE -eq 0 -and $stagedRaw) {
        $staged = @($stagedRaw | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    }

    $warnings = New-Object System.Collections.Generic.List[string]

    # 2a. Workflow boundary isolation check
    if ((Test-WorkflowIsolationEnabled $repoRoot) -and $staged.Count -gt 0) {
        $leaked = @()
        foreach ($f in $staged) {
            $norm = $f -replace '\\', '/'
            if ($norm -match '^(\.agents/|\.codex/|\.claude/|\.cursor/|\.pi/|tools/workflow/|AGENTS\.md$|CLAUDE\.md$|src/(.+/)?AGENTS\.md$|prototypes/AGENTS\.md$)') {
                $leaked += $norm
            }
        }
        if ($leaked.Count -gt 0) {
            $msg = "暂存区包含被隔离的工作流框架路径，请先 unstage 再提交: $($leaked -join ', ')"
            Emit-PreToolDecision -plat $Platform -decision "deny" -reason $msg
        }
    }

    # 2b. Validate staged JSON files
    foreach ($f in $staged) {
        if ($f -match '(?i)\.json$') {
            $full = Join-Path $repoRoot ($f -replace '/', '\')
            if (Test-Path -LiteralPath $full) {
                try {
                    $null = (Get-Content -LiteralPath $full -Raw -Encoding UTF8 | ConvertFrom-Json)
                } catch {
                    Emit-PreToolDecision -plat $Platform -decision "deny" -reason "暂存的 JSON 文件语法无效: $f — $($_.Exception.Message)"
                }
            }
        }
    }

    # 2c. In slice mode, warn on gameplay->UI coupling or obvious magic gameplay numbers
    $mode = Get-WorkflowMode $repoRoot
    if ($mode -eq "slice") {
        foreach ($f in $staged) {
            $norm = $f -replace '\\', '/'
            if ($norm -match '(?i)^src/gameplay/.*\.(gd|cs)$') {
                $full = Join-Path $repoRoot ($f -replace '/', '\')
                if (Test-Path -LiteralPath $full) {
                    $content = Get-Content -LiteralPath $full -Raw -Encoding UTF8
                    if ($content -match '(?i)res://src/ui/|using\s+[^\r\n;]*\.Ui\b') {
                        $warnings.Add("分层警告: $norm 疑似直接引用 UI 层，请改用信号/事件解耦。")
                    }
                    if ($content -match '(?im)\b(base_damage|max_health|max_hp|move_speed|attack_cooldown)\s*[:=]\s*[0-9]+') {
                        $warnings.Add("数据化提醒: $norm 疑似存在硬编码核心玩法数值，建议检查是否应放入配置表。")
                    }
                }
            }
        }
    }

    $note = "git commit 校验通过（暂存 $($staged.Count) 个文件，当前模式: $mode）。"
    if ($warnings.Count -gt 0) {
        $note += " 注意: " + ($warnings -join " | ")
    }
    $note += " 请确认用户已明确同意本次提交。"
    Emit-PreToolDecision -plat $Platform -decision "ask" -reason $note
}

# 3. Git push manual confirmation gate
if ($cmd -match '(?i)\bgit\b[^\r\n;|&]*\bpush\b' -and $cmd -notmatch '(?i)--help') {
    Emit-PreToolDecision -plat $Platform -decision "ask" -reason "git push 会推送到远端仓库，请确认用户已明确同意本次推送。"
}

Emit-PreToolDecision -plat $Platform -decision "allow" -reason ""
