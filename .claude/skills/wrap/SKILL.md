---
name: wrap
description: >-
  End-of-session wrap-up and Git handoff workflow. Runs project verification,
  overwrites docs/workflow/NEXT.md within the 30-line cap, checks Git staging
  boundaries so workflow files do not leak into game commits, and asks explicit
  user approval before committing or pushing.
---

# wrap — 收尾验证、交接与 Git 授权交付

目标：确保每次收工时**代码可跑、交接信息不膨胀、Git 历史干净、提交推送严格经过人工确认**。

## 执行步骤

1. **运行项目验证**
   - 执行 `powershell -NoProfile -ExecutionPolicy Bypass -File tools/workflow/run-verify.ps1`（或 `NEXT.md` 记录的验证命令）。
   - 若验证失败或存在未完成破坏性改动，**立刻停止交付流程**，如实汇报失败原因，绝不提议提交坏代码。

2. **覆盖更新 `docs/workflow/NEXT.md`（强制 ≤30 行）**
   - **覆盖重写，严禁追加历史日志**。更新：
     - 当前模式（`proto` / `slice`）与当前里程碑（`M0`~`M4`）
     - 当前分支名
     - 正在做的切片 / 最近一次已实测可运行的基线
     - 接下来 1~3 个切片
     - 当前未决问题（最多 3 条）
   - 若本轮完成了 `ROADMAP.md` 中某一项切片，顺手勾选对应 `[x]`。

3. **检查 Git 状态与框架隔离边界**
   - 执行只读检查：`git status --short`、`git diff --stat`。
   - 执行 `powershell -NoProfile -ExecutionPolicy Bypass -File tools/workflow/git-boundary-check.ps1`，确认没有工作流框架目录或临时垃圾文件混入待提交交付物。

4. **向用户汇报并请求明确授权（不得跳过）**
   简洁输出：
   - 本轮完成摘要（3~5 行）
   - 验证实际结果
   - 建议的 Commit 信息（简体中文或 `feat:/fix:` 简明格式）与拟暂存文件摘要
   - **明确询问**：“是否同意我暂存上述游戏交付物、执行提交，以及是否同时推送到远端？”

5. **获明确同意后执行并核验**
   - 仅暂存真实游戏交付物（若检测到框架路径在暂存区，先移除再提交，绝不用 `git add -f` 绕过排除规则）。
   - 执行 `git commit`（及用户同意时的 `git push`），并核验命令退出码与远端状态。
   - 完成后用 1~2 句话明确提示 `NEXT.md` 中的下一个切片，询问是否继续。
