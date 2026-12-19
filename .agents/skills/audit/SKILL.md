---
name: audit
description: >-
  On-demand independent read-only code and architecture audit. Use when the user
  wants a skeptical second pair of eyes before a milestone, after a large refactor,
  or when a subsystem feels fragile. Checks real bugs, dependency violations, Godot
  pitfalls, state-machine issues, and perf hotspots while strictly banning pedantic
  or unreachable-edge-case nitpicking.
---

# audit — 按需独立挑刺审计（只读，绝不吹毛求疵）

适用时机：**仅在用户主动调用或 `milestone` 封板时运行**，绝不挡在日常小改动前面。
如果当前 AI 工具支持只读子代理（Subagent），优先派生一个**无历史对话包袱的只读视角**执行，只传入待审路径与 `docs/workflow/ARCHITECTURE.md`。

## 严格只读边界

- 本技能**不修改任何源码或文档**，只输出高信号体检报告。

## 只查这 5 类真问题

1. **分层与状态归属越界**
   - `src/gameplay/` 是否直接引用了 `src/ui/` 节点？
   - `src/ui/` 是否绕过业务入口直接篡改权威状态？
   - `src/core/` 是否反向依赖了具体玩法？
   - 同一份权威业务状态是否在两个系统里各存了一份导致分裂？
2. **Godot 4.x (.NET) 真实雷区**（对照 `docs/workflow/GODOT_GOTCHAS.md`）
   - 暂停期间信号或 UI 回调是否会意外写入业务状态？
   - 后台线程 / C# `Task` 是否直接触碰了 SceneTree？
   - 是否直接修改了 `ResourceLoader.load()` 返回的共享静态 `.tres`？
   - 导出包路径假设风险（例如依赖扫描目录而非清单加载 `.tres`）？
   - 信号连接后节点销毁或重复绑定是否存在泄漏/重复触发？
3. **核心状态机与存档隐患**
   - 是否存在真实游玩路径可达的死锁、非法状态跳转或回滚残留？
   - 新增的有状态字段是否漏接入统一存档，或读档后引用断链？
4. **性能与热点风险**
   - `_process` / `_physics_process` 中是否有高频临时集合/字符串分配、每帧查找节点或高频跨语言 `Call()`？
   - 是否存在随实体数量增长的隐性 $O(N^2)$ 扫描？
5. **代码熵增与过度设计**
   - 是否出现了无调用者的死代码、重复造轮子、或为“假想未来”堆砌的多余抽象层？

## 硬禁令（严禁用来刷存在感）

- **禁止**把“只能通过刻意破坏环境才能构造的不可达边界”列为阻塞项。
- **禁止**要求为逻辑错误伪造“错误情况下的正确兜底结果”。
- **禁止**以“缺少注释 / 缺少文档更新 / 样式审美偏好”作为问题项。

## 输出格式（必须简短直白）

```markdown
## 审计结论：[健康 / 建议顺手修 / 发现真隐患]
审查范围：[路径或模块]

### 必须修（真 Bug / 越界 / 崩溃 / 存档坏损）
- `文件:行号` — [一句话说清具体问题与真实触发路径] → [最小修复建议]

### 建议顺手清理（性能隐患 / 死代码 / 明显过度抽象）
- `文件:行号` — [一句话说明]

### 未发现问题的维度
- [简要列出已核查且干净的项]
```
