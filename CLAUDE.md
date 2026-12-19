# Claude Code 项目入口

本仓库遵循统一规则文档，请直接加载并严格执行：

@AGENTS.md

## Claude Code 补充说明

- 技能位于 `.claude/skills/<name>/SKILL.md`（由 `.agents/skills/` 同步生成，修改技能请改源目录后运行 `tools/workflow/sync-adapters.ps1`）。
- 涉及子目录代码时，同时读取对应目录的 `AGENTS.md`（如 `src/gameplay/AGENTS.md`、`src/core/AGENTS.md`、`src/ui/AGENTS.md`）。
- 需要做独立只读体检时，调用 `audit` 技能并在只读模式下检查，不修改业务文件。
