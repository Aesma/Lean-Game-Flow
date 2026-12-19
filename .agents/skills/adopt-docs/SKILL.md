---
name: adopt-docs
description: >-
  Adopt Lean-Game-Flow into an existing game repository that already has heavy
  design docs, GDDs, or ADRs (such as projects migrated from ChatGPT-Game-Studios).
  Freezes legacy docs as a read-only reference library, distills a lean ARCHITECTURE
  and ROADMAP, and slices out a 3-5 day playable core kernel.
---

# adopt-docs — 接管已有大量文档的老项目

适用场景：项目已经用旧工作流写了几百 KB 甚至几 MB 的 GDD/ADR/评审记录，但核心玩法代码很少或尚未跑通。

目标：**止血、冻结旧文档、立刻切出几天内能按 F5 玩到的最小核心核**，绝不浪费已有设计资产，也绝不再维护旧文档元数据。

## 执行步骤

1. **快速盘点现状（只读，不做全量通读浪费上下文）**
   只读取最高信息密度的入口文件：
   - `design/gdd/game-concept.md`（或同类概念文档）
   - `design/gdd/systems-index.md`（若有）
   - `docs/technical-preferences.md` 与 `docs/engine-reference/*/VERSION.md`（若有）
   - 扫描 `src/`、`tests/`、`tools/`，确认**已经写好的代码、测试入口与构建命令**，以及哪些核心目录目前为空。
   - 若存在 `PROJECT_MEMORY.md` 或类似长期规则，提取其中的 Git 边界与有效工程红线。

2. **汇报 10 行诊断 + 迁移方案（等用户确认一次）**
   向用户清晰呈现：
   - 现有可用资产（引擎版本、构建/测试脚本、已实现的可用代码）
   - **冻结清单**：声明旧 `design/`、`docs/architecture/`、`production/` 降级为**只读参考库**，今后不再更新 `systems-index`、`tr-registry`、`entities.yaml`、`active.md` 或跑多专科 review
   - **最小化学反应核建议**：从几十个系统里剥离出最能验证核心乐趣的 **3~4 个核心切片（3~5 天可 F5 玩通）**，明确列出先暂缓的外围系统
   - **当前所处里程碑判断**（通常是 `M0` 或 `M1`）与建议模式（`proto` 或 `slice`）

3. **确认后一次性落地极简活文档**
   - 生成/更新 `docs/workflow/GAME_BRIEF.md`（≤60 行）
   - 生成/更新 `docs/workflow/ROADMAP.md`（≤80 行，M0 填满核心核切片，已有外围 UI 记入 M3 复用项）
   - 生成/更新 `docs/workflow/ARCHITECTURE.md`（≤150 行：只提炼真正有效的分层、语言分工、测试命令与关键底层决定，扔掉过度形式化的事务机条款，并在第 7 节注明历史文档只读）
   - 生成/更新 `docs/workflow/NEXT.md`（≤30 行，指向第 1 个核心玩法切片与项目实际验证命令）
   - 若项目已有有效个人规则（如中文规范、错误处理观），同步精炼进 `AGENTS.md` 第 6 节

4. **检查 Git 隔离边界**
   提示用户确认是否已通过 `install.ps1` 或 `.git/info/exclude` 隔离工作流目录，确保不污染游戏提交历史；随后直接询问是否启动第 1 个核心切片。
