---
name: init-game
description: >-
  Initialize a brand-new indie game project with Lean-Game-Flow in ~10 minutes.
  Use when starting from an idea or empty repository to create a 1-page GAME_BRIEF,
  a 5-milestone ROADMAP, an initial ARCHITECTURE skeleton, and the first playable
  core-kernel slice in NEXT.md.
---

# init-game — 新游戏极速起步

目标：在 **10 分钟内** 把想法收敛成“能立刻动手写出最小可玩核”的极简基线，**严禁陷入长篇 GDD 或多阶段文档审批**。

## 执行步骤

1. **一轮聚焦提问（最多 4 个问题，一次性问完）**
   如果用户尚未说明，一次性简洁询问：
   - 一句话核心玩法与独特卖点是什么？
   - 你认为这个游戏**最危险的 1~2 个假设**是什么（如果哪点不好玩，整个游戏就不成立）？
   - 明确**不做什么**（反目标）？
   - 引擎版本与语言分工（默认 Godot 4.x .NET + GDScript/C#）以及当前是否已有 Godot 工程文件？

2. **剥离「最小化学反应核」（3~5 天可玩）**
   - 帮用户砍掉所有外围系统（主菜单、设置、多档存档 UI、本地化、正式美术、长线扩张内容）。
   - 只抽出相互咬合的 **2~4 个核心机制**，拆成 **3 个垂直切片**，确保跑完这 3 个切片就能在引擎里按 F5 体验到核心乐趣。

3. **先给方案摘要，确认后一次性写入**
   将以下内容汇总成简短预览（半屏以内），用户拍板后一次性写入：
   - `docs/workflow/GAME_BRIEF.md`（严格 ≤60 行）
   - `docs/workflow/ROADMAP.md`（填好 M0 的 3 个核心切片与过关标准，其余 M1~M4 保持精简骨架）
   - `docs/workflow/ARCHITECTURE.md`（填入引擎/语言分工与初始分层，留空未决项不瞎编）
   - `docs/workflow/NEXT.md`（设为 `proto` / `M0`，列出第 1 个要落地的切片）

4. **立刻切入开发**
   写入完成后，直接询问用户是否立刻使用 `proto` 技能开始实现第 1 个核心切片。
