# Godot 4.x (.NET) 高频踩坑备忘（GODOT_GOTCHAS）

> 只保留真实会写出 Bug 的引擎硬坑，按需增补，控制在 1 页内。

## 1. 暂停（Pause）与信号
- `get_tree().paused = true` **不会阻止信号触发**，也挡不住 `PROCESS_MODE_ALWAYS` 节点或 UI 按钮发起的业务回调。
- 凡暂停期间禁止修改业务状态的入口，必须在业务命令层显式检查暂停状态，不能只靠停 `_process`。

## 2. 多线程与 SceneTree 安全
- 活跃场景树（`Node` 添加/删除/修改属性/发射触发场景改动的信号）**不是线程安全的**。
- 后台线程 / C# `Task` 只做纯数据计算，回写节点或场景状态必须通过 `CallDeferred` / 主线程队列收口。

## 3. C# 与 GDScript 互操作
- 跨语言传参尽量使用 Variant 原生类型（基础值、`StringName`、`Array`、`Dictionary`、`GodotObject` / `Resource`），避免隐式转换失败。
- 热循环内禁止频繁 `Call()` 跨语言来回跳；应一次传批量数据由 C# 算完返回快照。
- 纯 C# 核心逻辑类尽量不依赖 `Godot.Node`，可直接用 `dotnet test` 毫秒级跑完测试与无头批量模拟。

## 4. Resource 共享缓存与深拷贝
- `ResourceLoader.load()` 默认返回**共享实例**。运行时需要修改的实体状态绝对不能直接改加载出来的静态 `.tres` 资源；静态配置只读，运行时实例用独立数据对象或显式 `duplicate(true)`。

## 5. Control 焦点与鼠标拦截
- UI 覆盖层节点若 `mouse_filter` 保持默认的 `MOUSE_FILTER_STOP`，会悄悄吞掉下层地图点击；纯装饰容器统一设 `MOUSE_FILTER_IGNORE`。
- 有文本输入框（`LineEdit` / `TextEdit`）获得焦点时，全局快捷键监听（`_unhandled_input` vs `_input`）注意用 `_unhandled_input` 处理玩法快捷键，避免打字误触发暂停/技能。

## 6. 2D 物理与导航
- `NavigationServer2D` 地图同步发生在物理帧边界，同帧刚修改导航网格立刻查询路径可能拿到旧数据。
- 帧率无关移动/计时一律基于 `delta` 或固定逻辑步长，禁止依赖渲染帧数累加。

## 7. 导出包差异（编辑器能跑 ≠ 导出包能跑）
- Windows 导出包中对 `res://` 路径大小写、未显式引用的动态加载资源、以及目录遍历（`DirAccess` 扫描 `.tres` 时导出后可能变成 `.tres.remap`）极易踩坑。
- 动态配置表建议用显式清单（Catalog / Manifest）引用，或实测导出包加载逻辑，进入 M4 必须实机测 `.exe`。
