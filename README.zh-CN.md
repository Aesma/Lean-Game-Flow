<p align="right">
  <a href="./README.md">English</a> | <b>简体中文</b>
</p>

# Lean-Game-Flow

> **用“薄护栏”替代“厚官僚”——面向独立游戏开发者（尤其适合有工程经验的客户端程序）的轻量化、五端通用 AI 游戏开发工作流。**

默认适配 **Godot 4.x（GDScript + C#）** 与 Windows PowerShell，也易于直接迁移到 Unity / Unreal。一套核心资产原生支持 **Codex、Antigravity、Claude Code、Cursor、Pi** 五个主流 AI 编程环境，零重复维护。

---

## 为什么做 Lean-Game-Flow？

许多 AI 游戏开发工作流容易落入两个极端：

- **重型官僚流**（数十个虚拟角色、几十个 Skill、强门禁瀑布流）：还没写出第一行核心玩法代码，就先产出几 MB 的 GDD、ADR、TR 注册表与反复重跑的评审报告，维护流程和同步文档的耗时远超做游戏本身。
- **纯 Vibe Coding**：几小时能做出吸引眼球的 Demo，但缺少架构边界、数据驱动和存档契约，一旦系统耦合超过 5 个，很快撞上“Demo 悬崖”，改 A 坏 B 最终烂尾。

**Lean-Game-Flow** 取的是**高杠杆中间解**：

1. **代码起手就干净，范围起手极克制**：AI 写干净解耦代码和写面条代码耗时几乎无差，不再搞“先糊脏原型再推倒重写”。探索期压缩的是**功能范围与外围壳子**（先不做主菜单、设置、多档存档 UI、本地化），核心玩法成立后**原代码无缝长成正式版**。
2. **薄护栏替代厚审批**：0 个常驻角色扮演总监，用 **1 份 `<120` 行总规则 + 4 个目录红线 + 黄金样板（Golden Example）+ 确定性校验脚本** 把产出牢牢锁在预期内。
3. **代码与可运行版本是唯一真理源**：历史 GDD / ADR 一律降级为**只读参考库**，不再反向同步多份状态索引；会话状态板 `NEXT.md` 强制覆盖更新且不超过 30 行。
4. **只做实际游玩可达路径**：逻辑错误直接返回或断言失败，不为不可达边界堆砌防御兜底，审计只查真 Bug、越界依赖、状态机与性能雷点。
5. **从 Demo 稳步长成可上架完整游戏**：用 1 页 `ROADMAP.md`（M0→M4 五大关）+ 整款游戏只按 4 次的 `milestone` 换挡检查 + 切片 Plan 中的「数据化 / 存档」必答项，把单点开发串成可发布成品。

---

## 五端原生支持（单源零重复）

| 平台 | 规则入口 | 技能目录 | 生命周期护栏 | 共用校验内核 |
|---|---|---|---|---|
| **Codex** | `AGENTS.md` + 子目录 `AGENTS.md` | `.agents/skills/`（`$skill`） | `.codex/hooks.json` + `config.toml` | `tools/workflow/hook-guard.ps1` |
| **Antigravity** | `AGENTS.md` + 子目录 `AGENTS.md` | `.agents/skills/` | `.agents/hooks.json` | `tools/workflow/hook-guard.ps1` |
| **Claude Code** | `CLAUDE.md`（`@AGENTS.md`） | `.claude/skills/`（自动镜像） | `.claude/settings.json` | `tools/workflow/hook-guard.ps1` |
| **Cursor** | `AGENTS.md` + `.cursor/rules/*.mdc` | `.cursor/skills/`（自动镜像） | `.cursor/hooks.json` | `tools/workflow/hook-guard.ps1` |
| **Pi (`pi-coding-agent`)** | `AGENTS.md` | `.agents/skills/`（原生发现） | `.pi/extensions/lean-game-flow.ts` | `tools/workflow/hook-guard.ps1` |

> **统一校验内核**采用纯 Windows PowerShell 编写，无需 Git Bash 或 `jq`：
> - **危险命令硬拦截**：阻止 `git push --force / -f`、`git reset --hard`、`git clean -f`、整目录删除 `src/assets/design`、以及 `git add -f` 强行暂存被隔离的工作流文件。
> - **提交前硬校验**：拦截暂存区中的无效 JSON、拦截被隔离框架路径泄露；在 `slice` 模式下对 `src/gameplay/` 的 UI 越界引用和疑似硬编码核心数值给出提醒。
> - **人工确认边界**：在 Antigravity / Cursor / Pi 上对 `git commit` 与 `git push` 触发交互式确认门禁（`force_ask` / `ask` / `ctx.ui.confirm`），并在 Codex / Claude Code 上配合总规则严格执行“未经同意不提交/推送”。
> - **轻量会话恢复**：启动时自动注入当前分支与 ≤30 行的 `docs/workflow/NEXT.md`。

---

## 核心工作流：7 个 Skill + 5 份极简活文档

### 7 个核心技能（唯一可编辑源：`.agents/skills/`）

| 技能 | 使用时机 | 做什么 |
|---|---|---|
| `init-game` | 从零开新游戏 | 10 分钟立 1 页 `GAME_BRIEF` + `ROADMAP` + 最小可玩核切片 |
| `adopt-docs` | 接管已有大量文档的老项目 | 冻结旧 `design/` 与 `docs/architecture/` 为只读参考库，抽精炼架构并切出 3~5 天可玩核 |
| `proto` | `M0` 核心核探索 | 用干净代码极速做出最小化学反应核，严禁抢跑外围壳子 |
| `slice` | `M1`~`M4` 正式开发 | 小改动直接落地；中大改动先给 **≤20 行 Plan**（含数据化与存档影响），拍板后一次性写完并跑验证 |
| `milestone` | 跨大关换挡（全周期仅用 4 次） | `M0→M1` 补齐样板/统一存档/单测；`M1→M2` 建内容数据校验与无头数值模拟；`M2→M3` 接外围产品与盲测；`M3→M4` 导出包封板 |
| `audit` | 按需手动体检 | 独立只读挑刺（越界依赖、Godot 坑、状态机、热路径分配、死代码），严禁拿不可达边界卡进度 |
| `wrap` | 收工与交付 | 跑 `run-verify.ps1`、覆盖更新 ≤30 行 `NEXT.md`、检查 Git 边界、征得同意后提交推送 |

### 5 关推进路线（`docs/workflow/ROADMAP.md`）

```text
M0 核心核验证 (proto, 3~7天)
   └─► milestone: 清理试错废渣 + 标定黄金样板 + 接入统一存档与首批单测（零推倒重写）
M1 骨架定桩与单局闭环 (slice, 2~4周)
   └─► milestone: 核心内容完全数据化 (.tres/JSON) + 内容表校验脚本 + 无头数值模拟
M2 系统补全与内容量产 (slice, 1~3个月)
   └─► milestone: 接入主菜单/设置/存档UI/前10分钟引导/本地化 + 陌生人盲测清单
M3 产品化与外部盲测 (slice, 2~6周)
   └─► milestone: 全量 audit + 脱离编辑器的真实导出包实机冒烟
M4 封板与发布 (slice + audit, 1~2周)
```

---

## 快速开始

### 1. 克隆本模板仓库

```powershell
git clone https://github.com/Aesma/Lean-Game-Flow.git
```

### 2. 一键安装到你的游戏项目

```powershell
# 场景 A：安装到全新游戏项目（启用全部五端；默认自动写入 .git/info/exclude 隔离框架文件）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform all

# 场景 B：从旧工作流（如 ChatGPT-Game-Studios）切换
# 推荐从 Git 重新 clone 一份干净的游戏仓库，再直接运行 install.ps1（零旧框架残留）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGameClean" -Platform all

# 场景 C：只安装指定平台（可选值：all / codex / antigravity / claude / cursor / pi，逗号分隔）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform codex,antigravity,pi

# 场景 D：如果你希望把工作流文件本身也提交进目标仓库（不写 .git/info/exclude）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform all -TrackWorkflowInGit
```

> `install.ps1` 默认**不会覆盖**目标仓库里已有的 `docs/workflow/*.md`（如需强制重置模板，可加 `-ForceDocs`）。若目标仓库历史上已把旧 `AGENTS.md` 提交进 Git 跟踪，安装器会自动提醒你用 `git rm --cached AGENTS.md` 取消跟踪。

### 3. 在任意 AI 工具中开始第一步

- **全新项目**：运行 `init-game`（Codex 用 `$init-game`，Claude Code / Cursor 用 `/init-game`，Antigravity / Pi 直接点名 `init-game`）。
- **已有大量文档的老项目**：运行 `adopt-docs`，冻结旧文档并立刻切出最小可玩核。
- **日常开发**：`M0` 期间用 `proto`，`M1` 之后用 `slice`，按需用 `audit`，收工提交用 `wrap`。

---

## 仓库目录结构

```text
Lean-Game-Flow/
├── AGENTS.md                        # 五端统一总规则（<120 行）
├── CLAUDE.md                        # Claude Code 入口（@AGENTS.md）
├── README.md                        # 英文主 README
├── README.zh-CN.md                  # 简体中文 README
├── install.ps1                      # 五端一键部署脚本
├── .agents/
│   ├── hooks.json                   # Antigravity Hook 配置
│   └── skills/                      # 7 个核心 Skill 的唯一可编辑源（SSOT）
├── .codex/
│   ├── config.toml                  # Codex 精简运行配置
│   └── hooks.json                   # Codex Hook 配置
├── .claude/
│   ├── settings.json                # Claude Code Hook 配置
│   └── skills/                      # 由 .agents/skills/ 镜像生成
├── .cursor/
│   ├── hooks.json                   # Cursor beforeShellExecution Hook
│   ├── rules/*.mdc                  # Cursor 总规则与 Godot 目录规则
│   └── skills/                      # 由 .agents/skills/ 镜像生成
├── .pi/
│   └── extensions/lean-game-flow.ts # 零依赖 Pi 扩展（before_agent_start + tool_call）
├── docs/workflow/                   # 5 份极简活文档模板
│   ├── GAME_BRIEF.md
│   ├── ROADMAP.md
│   ├── ARCHITECTURE.md
│   ├── GODOT_GOTCHAS.md
│   └── NEXT.md
├── src-rules/                       # 4 份目录级 AGENTS.md（gameplay / core / ui / prototypes）
└── tools/workflow/
    ├── hook-guard.ps1               # 五端共用 Hook 校验内核
    ├── run-verify.ps1               # 统一验证入口（JSON / dotnet build / 自定义内容校验 / 测试）
    ├── git-boundary-check.ps1       # 检查 Git 暂存区是否混入被隔离框架路径
    └── sync-adapters.ps1            # 将 .agents/skills/ 一键镜像到 .claude/ 与 .cursor/
```

---

## 定制与维护

- **给 AI 追加新红线**：每当 AI 做出一次让你皱眉的预期外行为，直接往 `AGENTS.md` 第 6 节追加 1 行具体禁令，不要堆砌新流程。
- **修改 Skill**：只编辑 `.agents/skills/<name>/SKILL.md`，改完运行一次同步脚本即可更新 Claude Code 与 Cursor 镜像：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\tools\workflow\sync-adapters.ps1"
```

- **扩展验证逻辑**：进入 `M1`/`M2` 后，只需在游戏项目里新增 `tools/run-tests.ps1`（如 GdUnit4 入口）或 `tools/validate-content.ps1`（内容表断链/范围检查），`tools/workflow/run-verify.ps1` 会自动发现并执行。
