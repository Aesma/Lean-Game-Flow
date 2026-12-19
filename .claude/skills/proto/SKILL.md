---
name: proto
description: >-
  Core-kernel exploration mode (M0). Use when rapidly building or iterating on the
  minimal playable gameplay loop to validate whether the game is actually fun.
  Writes clean, evolvable code from line 1 while strictly limiting scope to core
  mechanics and forbidding premature outer-shell work.
---

# proto — 探索模式（干净代码 + 极窄范围，极速验好玩）

核心信条：**代码照样写得干净合理（验证通过后无缝转正，零推倒重写），真正压缩的是“功能范围”和“流程仪式”。**

## 严守的 4 条边界

1. **代码起手就干净**：核心逻辑与 Godot 节点分离、单一状态归属、数值集中在轻量配置对象/`.tres` 中、命名规范。不做脏乱的面条代码，但**也绝不做过早抽象**（只有 1 个具体机制时直接写实，不抽通用框架）。
2. **范围极度克制（禁做清单）**：在 `proto` 模式下，**主动拒绝**顺手制作：
   - 主菜单、设置页、多档存档 UI、多语言本地化、无障碍分级；
   - 精美 UI 动效、完整美术包装、音效管线、扩展内容池。
   - 表现一律用**占位色块、简洁 Godot 原生控件与 Debug 飘字/状态栏**，只要信息清晰能看懂因果即可。
3. **仪式极简**：
   - 小调手感、改数值、调规则：**直接修改并告知如何在 Godot 按 F5 体验**，不写 Plan。
   - 新增核心切片（≥3 个文件或新状态结构）：先给 **≤12 行极简结构预告**（建哪几个文件、核心状态放哪），确认后一次性写完，不逐文件打断。
   - 规则尚在剧烈试错期，**不强求补齐单元测试覆盖率**，但必须保证无语法/编译报错且 F5 可直接运行。
4. **以实机玩感驱动迭代**：每完成一轮，直接给出一句清晰的“按 F5 怎么测、重点感受什么”，等待用户试玩后的具体手感/规则反馈。

## 执行流程

1. 读取 `docs/workflow/NEXT.md`（确认当前切片）与相关现有代码；若涉及老项目规则不确定，只按需查阅对应 GDD 片段（不回写文档）。
2. 在 `src/gameplay/` / `src/core/` 直接按合理分层落代码（若纯做一次性数值沙盘模拟，则放在 `prototypes/`）。
3. 若项目含 C# 或配置校验，运行 `tools/workflow/run-verify.ps1 -Fast` 确认编译与 JSON 无错。
4. 简明回报：改了哪些文件、F5 怎么试玩验证核心假设；提醒用户试玩后可直接给体验反馈继续快改，或确认 M0 过关后调用 `milestone` 转正进入 `M1`。
