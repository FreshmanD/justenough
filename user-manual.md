JustEnough v0.2 使用说明

  快速开始

  /justenough:init 重构认证模块

  一条命令完成初始化，不再追问。自动检测复杂度模式，立即开始工作。

  核心概念

  三种模式（自动检测）

  ┌──────────┬──────────────────────┬──────────────────────────┬──────────────────────────────┐
  │   模式   │       适用场景       │         阶段流程         │           典型任务           │
  ├──────────┼──────────────────────┼──────────────────────────┼──────────────────────────────┤
  │ light    │ 改个变量、修个 typo  │ clarify→execute→done     │ "Fix the typo in README"     │
  ├──────────┼──────────────────────┼──────────────────────────┼──────────────────────────────┤
  │ standard │ 常规开发任务         │ 全部5阶段                │ "重构认证模块"               │
  ├──────────┼──────────────────────┼──────────────────────────┼──────────────────────────────┤
  │ deep     │ 架构重构、跨模块迁移 │ 全部5阶段 + 严格验证门禁 │ "将 REST API 迁移到 GraphQL" │
  └──────────┴──────────────────────┴──────────────────────────┴──────────────────────────────┘

  五个阶段

  clarify → plan → execute → verify → done

  light 模式跳过 plan 和 verify，直达执行。

  命令一览

  ┌────────────────────────────────────┬──────────────────┬─────────────────────────────────────┐
  │                命令                │       用途       │               何时用                │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:init [描述]            │ 初始化任务       │ 开始新任务                          │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:next                   │ 推进到下一阶段   │ 当前阶段工作完成时                  │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:checkpoint [摘要]      │ 手动保存检查点   │ 想手动存点时（auto-drive 会自动存） │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:status                 │ 查看当前状态     │ 想了解进度时                        │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:resume                 │ 恢复上下文并继续 │ 新会话或上下文丢失后                │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:switch <任务ID/关键词> │ 切换到另一个任务 │ 需要处理其他任务时                  │
  ├────────────────────────────────────┼──────────────────┼─────────────────────────────────────┤
  │ /justenough:tasks                  │ 列出所有任务     │ 查看活跃和暂存的任务                │
  └────────────────────────────────────┴──────────────────┴─────────────────────────────────────┘

  典型工作流

  1. 单任务全流程

  你: 重构认证模块，要支持 OAuth2，现有测试都得过

  Claude: JustEnough initialized!
    Task: 重构认证模块
    Mode: standard | Stage: clarify
    Starting clarification...
    [自动开始澄清需求、识别约束...]

  你: /justenough:next
  Claude: clarify → plan
    [自动 checkpoint，自动开始规划...]

  你: /justenough:next
  Claude: plan → execute
    [自动 checkpoint，自动开始执行...]

  你: /justenough:next
  Claude: execute → verify
    [逐项验证...]
    [验证失败时自动询问用户决策]

  你: /justenough:next
  Claude: Task completed!

  2. 多任务切换

  你: /justenough:init 修复登录页面的 CSS bug

  Claude: [自动 stash 当前任务，init 新任务]
    Task A 已暂存，新任务 B 已启动

  ... 任务 B 完成 ...

  Claude: Task completed!
    Stashed tasks: ts-xxx — 重构认证模块 (stage: execute)
    Use /justenough:switch ts-xxx to resume.

  你: /justenough:switch ts-xxx

  Claude: [恢复任务 A，继续 execute 阶段]

  3. 跨会话恢复

  新会话启动时，hook 自动注入上下文：

  JustEnough: Active task — 重构认证模块
    Mode: standard | Stage: execute | Next: 实现认证中间件
    AUTO-DRIVE: Proceed with the next action unless the user has a different request.

  Claude 会直接继续工作。如需完整上下文重建，用 /justenough:resume。

  4. 简单任务（light 模式）

  你: /justenough:init 给 README 加个安装说明

  Claude: Mode: light | Stage: clarify
    [快速澄清后自动进入 execute]
    [完成后直接 done，无需 verify]

  Auto-Drive 行为

  auto-drive 在任务运行期间始终激活，自动：

  - 推进阶段：当前阶段工作完成 → 自动进入下一阶段
  - 保存检查点：阶段切换、重要步骤完成时自动 checkpoint
  - 只在关键点询问：

  ┌──────────────────┬──────────────────┐
  │       场景       │       行为       │
  ├──────────────────┼──────────────────┤
  │ 目标不明确       │ 停下来问你       │
  ├──────────────────┼──────────────────┤
  │ 多方案有重大取舍 │ 停下来问你       │
  ├──────────────────┼──────────────────┤
  │ 发现意外复杂度   │ 停下来问你       │
  ├──────────────────┼──────────────────┤
  │ 验证失败         │ 停下来问你       │
  ├──────────────────┼──────────────────┤
  │ 其他所有情况     │ 自动驱动，不打断 │
  └──────────────────┴──────────────────┘

  文件结构

  .just-enough/
    state.json          # 统一状态文件（唯一真相源）
    checkpoints/        # 检查点历史
    knowledge/
      rules.md          # 约束和验证要求（人可读）
    stash/              # 暂存的任务
      ts-20260420030015/
        state.json
        checkpoints/
        knowledge/

  验证要求

  验证要求存在于两个位置，自动同步：

  1. state.json 的 verification 数组 — 结构化：[{requirement, status}]
  2. knowledge/rules.md — Markdown 清单

  进入 verify 阶段时，auto-drive 会逐项检查。全部通过才能标记 done。

  从 v0.1 迁移

  如果项目中有旧的 .just-enough/ 目录（含 task_state.json 但无 state.json）：

  - 运行 /justenough:resume 自动迁移
  - mode 映射：complex→standard, verification→deep, environment→standard
  - 旧文件保留，新操作使用 state.json