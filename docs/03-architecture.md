# JustEnough — 架构文档

## 1. 架构总览

JustEnough 采用**插件 + 本地文件系统**的架构，不依赖外部服务或数据库。

```
┌─────────────────────────────────────────────┐
│              Claude Code 宿主                │
├─────────────────────────────────────────────┤
│  Skills 层（斜杠命令 + 辅助 skill）          │
│  ├─ /just-enough:init                       │
│  ├─ /just-enough:status                     │
│  ├─ /just-enough:checkpoint                 │
│  ├─ /just-enough:resume                     │
│  ├─ using-just-enough                       │
│  ├─ task-triage                             │
│  ├─ rebuild-context                         │
│  └─ verification-memory                     │
├─────────────────────────────────────────────┤
│  Hooks 层                                   │
│  └─ SessionStart: 检查 .just-enough/ 是否存在│
├─────────────────────────────────────────────┤
│  Scripts 层（Shell 脚本操作文件系统）         │
│  ├─ init-runtime.sh                         │
│  ├─ write-checkpoint.sh                     │
│  ├─ read-state.sh                           │
│  ├─ rebuild-context.sh                      │
│  └─ status.sh                               │
├─────────────────────────────────────────────┤
│  Runtime 状态层（.just-enough/ 目录）        │
│  ├─ task_state.json                         │
│  ├─ stage_state.json                        │
│  ├─ checkpoints/                            │
│  ├─ knowledge/                              │
│  ├─ history/                                │
│  └─ artifacts/                              │
└─────────────────────────────────────────────┘
```

## 2. 核心组件

### 2.1 Skills（技能/命令）

采用 `skills/<name>/SKILL.md` 格式，既是 skill 也是斜杠命令。

**4 个核心命令**：
| 命令 | 职责 |
|------|------|
| `/just-enough:init` | 初始化 `.just-enough/` 目录，创建默认状态文件 |
| `/just-enough:status` | 读取当前任务状态并输出概览 |
| `/just-enough:checkpoint` | 基于当前状态生成检查点 |
| `/just-enough:resume` | 从最近检查点恢复上下文 |

**4 个辅助 skill**：
| Skill | 触发条件 | 职责 |
|-------|---------|------|
| `using-just-enough` | 会话启动、用户提到 JustEnough | 引导何时/如何使用 JustEnough |
| `task-triage` | 用户提出新任务 | 判断简单/复杂，复杂任务建议 init |
| `rebuild-context` | resume 时自动触发 | 从状态文件重建上下文摘要 |
| `verification-memory` | 验证阶段、resume 时 | 提醒不丢失验证目标 |

### 2.2 Hooks

MVP 只做保守 hook：

**SessionStart**：检查当前项目目录是否存在 `.just-enough/`，如存在则提示 Claude 可以 resume。

不引入 PreToolUse/PostToolUse hook，避免对正常工作流产生干扰。

### 2.3 Scripts

Shell 脚本负责文件系统操作，Skills 通过 Bash 工具调用：

| 脚本 | 职责 |
|------|------|
| `init-runtime.sh` | 创建 `.just-enough/` 目录结构，初始化模板 |
| `write-checkpoint.sh` | 生成 checkpoint 文件到 `checkpoints/` |
| `read-state.sh` | 读取并格式化输出 task_state 和 stage_state |
| `rebuild-context.sh` | 组合 task/stage/checkpoint 摘要为可注入上下文 |
| `status.sh` | 快速展示状态摘要 |

### 2.4 Runtime Schema

定义三类核心状态对象：

#### TaskState
任务的全局状态，一个任务一份：

| 字段 | 类型 | 说明 |
|------|------|------|
| task_id | string | 唯一标识，格式 `ts-<timestamp>` |
| title | string | 任务标题 |
| mode | string | 任务模式：complex/verification/environment |
| status | string | 任务状态：active/paused/completed/cancelled |
| current_stage | string | 当前阶段：clarify/plan/execute/verify/done |
| goal | string | 任务目标描述 |
| constraints | string[] | 约束条件列表 |
| knowledge_refs | string[] | 引用的知识文件路径 |
| created_at | string | ISO-8601 创建时间 |
| updated_at | string | ISO-8601 更新时间 |

#### StageState
当前阶段的执行状态：

| 字段 | 类型 | 说明 |
|------|------|------|
| stage | string | 当前阶段名 |
| completed | string[] | 已完成步骤 |
| pending | string[] | 待完成步骤 |
| summary | string | 阶段进展摘要 |
| next_action | string | 下一步建议动作 |
| updated_at | string | ISO-8601 更新时间 |

#### Checkpoint
可恢复的检查点：

| 字段 | 类型 | 说明 |
|------|------|------|
| checkpoint_id | string | 唯一标识，格式 `cp-<timestamp>` |
| task_id | string | 关联的任务 ID |
| stage | string | 创建时的阶段 |
| summary | string | 完整进展摘要 |
| next_action | string | 恢复后应执行的下一步 |
| verification_requirements | string[] | 当前验证要求 |
| timestamp | string | ISO-8601 时间戳 |

## 3. 数据流

### 3.1 Init 流程
```
用户执行 /just-enough:init
  → init SKILL.md 指导 Claude 执行
  → Claude 调用 init-runtime.sh
  → 脚本创建 .just-enough/ 目录和默认文件
  → Claude 写入 task_state.json（用户提供的任务信息）
  → Claude 写入 stage_state.json（初始阶段）
```

### 3.2 Checkpoint 流程
```
用户执行 /just-enough:checkpoint
  → checkpoint SKILL.md 指导 Claude 收集当前进展
  → Claude 更新 stage_state.json
  → Claude 调用 write-checkpoint.sh
  → 脚本生成 checkpoints/cp-<timestamp>.json
```

### 3.3 Resume 流程
```
新会话启动 → SessionStart hook 检测到 .just-enough/
  → 提示用户可以 /just-enough:resume
用户执行 /just-enough:resume
  → resume SKILL.md 指导 Claude 调用 read-state.sh
  → Claude 读取 task_state + stage_state + 最新 checkpoint
  → Claude 调用 rebuild-context.sh 获取上下文摘要
  → 输出恢复建议，继续执行
```

### 3.4 Status 流程
```
用户执行 /just-enough:status
  → status SKILL.md 指导 Claude 调用 status.sh
  → 脚本读取并格式化当前状态
  → Claude 输出任务概览
```

## 4. 设计原则

1. **状态在文件，不在对话** — 关键状态必须落到本地 JSON/MD 文件
2. **脚本做 I/O，Skill 做决策** — 文件操作由脚本完成，业务逻辑由 SKILL.md 指导 Claude 完成
3. **可读可调试** — 所有状态文件人类可读、可手工编辑
4. **最小侵入** — 不劫持宿主核心逻辑，只通过标准插件接口增强
5. **保守 hook** — 不引入高频 hook，避免性能影响

## 5. 目录规范

### 插件目录（安装侧）
```
just-enough/                    # 插件根目录
├── .claude-plugin/plugin.json  # 插件清单
├── skills/                     # 技能和命令
├── hooks/                      # 事件钩子
├── scripts/                    # Shell 脚本
├── runtime/                    # Schema 和模板
├── docs/                       # 文档
├── tests/                      # 测试
└── examples/                   # 示例
```

### 运行时目录（用户项目中生成）
```
.just-enough/                   # 运行时根目录（加入 .gitignore）
├── task_state.json             # 当前任务状态
├── stage_state.json            # 当前阶段状态
├── checkpoints/                # 检查点存档
├── knowledge/                  # 知识/规则
├── history/                    # 操作历史
└── artifacts/                  # 产出物清单
```
