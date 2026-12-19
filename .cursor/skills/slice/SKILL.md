---
name: slice
description: >-
  Production vertical-slice development mode (M1-M4). Use for implementing features,
  systems, content pipelines, or fixes with high control and high throughput:
  small tweaks execute directly; structural changes align via a concise <=20-line
  plan (including data-driven config and save-state impact), then implement and
  self-verify in one continuous pass.
---

# slice — 生产模式（垂直切片开发主力引擎）

目标：**用 30 秒前期对齐锁死架构边界，换取 AI 端到端一次写完并自测的高速度。**

## 1. 任务分级（不搞一刀切）

- **轻量改动**（调数值/手感、修明确小 Bug、单文件局部修改、不改跨模块接口）：
  - 直接读相关代码 → 实施修改 → 跑验证 → 精简汇报。**跳过 Plan。**
- **标准切片**（新系统、跨模块交互、改核心数据结构、新增持久化字段、或触及 ≥3 个文件）：
  - 必须先执行下方第 2 步的 **≤20 行 Plan 对齐**。

## 2. ≤20 行 Plan 对齐（标准切片必做）

先读 `docs/workflow/NEXT.md`、`docs/workflow/ARCHITECTURE.md`（重点看**状态归属表**和**黄金样板**）以及目标区域代码，然后输出**不超过 20 行**的紧致方案，等待用户拍板：

```markdown
### 切片计划：[切片名]
- **改动/新增文件**：[精确路径列表 + 1 句职责]
- **核心结构与接口**：[数据结构/信号/方法签名，明确归属哪一层]
- **参照样板**：[仿照的黄金样板文件路径]
- **数据化**：[新增数值/内容放哪张 `.tres`/JSON 表；若无写“无”]
- **存档影响**：[是否新增持久化字段及挂接位置；若无写“无”]
- **明确不改**：[防止顺手扩 scope 的边界]
- **验证方式**：[将运行的编译/GdUnit4测试命令 + Godot F5 实机验收点]
```

> 严禁把 Plan 写成几百行大文档；严禁在用户确认前修改业务代码。

## 3. 一次性闭环落地与自测

用户确认 Plan 后（如微调按微调意见执行），**连续完成全部边界内改动，不再逐文件弹窗询问**：
1. 严格遵守根目录及子目录 `AGENTS.md` 红线（逻辑/UI 分离、只做实际游玩可达路径、不做多余防御兜底、不做过度抽象）。
2. 若本切片包含核心计算/状态转换/存档改动，同步编写或更新对应的精简自动化测试（GdUnit4 / `dotnet test`）。
3. 运行 `tools/workflow/run-verify.ps1`（或指定测试命令）直到通过；若遇报错自行排查修复后再交付。若发现必须突破原 Plan 边界，立即暂停说明再继续。

## 4. 交付给用户把关

以极简格式回报（方便你 2 分钟扫 `git diff` + F5 实机验）：
- **变更文件清单**（附一句话说明）
- **实测验证结果**（实际跑过的命令与 PASS/FAIL，绝不虚报）
- **F5 实机验收点**（2~3 条具体可观察操作）
- **若改了核心状态归属或新增样板**：提示是否顺手更新 `docs/workflow/ARCHITECTURE.md` 对应 1 行。
