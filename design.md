下面给你一份**可直接交给 Claude Code 执行的 SOP**。目标很明确：

> **让 Claude Code 作为主执行者，独立完成 JustEnough 插件的设计、开发、验证、打包与交付。**

我会把它写成偏执行手册的形式，而不是讨论文档。

---

# JustEnough 插件开发行动指南 SOP（给 Claude Code）

## 0. 任务定义

### 0.1 目标
开发一个名为 **JustEnough** 的 Claude Code 插件。

### 0.2 产品目标
JustEnough 不是普通 skill 集合，而是一个**插件式交付的轻量 runtime**，目标是：

- 保持插件安装简单
- 提供比普通 skill 更强的复杂任务稳定性
- 支持最小持久化状态
- 支持上下文重建
- 支持长任务恢复（resume）
- 支持知识/规则的最小重注入
- 优先服务复杂研发任务、长任务、验证任务、环境任务

### 0.3 MVP 边界
第一版只做 MVP，不做大而全平台。

**MVP 必须实现：**
1. 插件基础结构可安装、可加载
2. 有最小 runtime 状态目录
3. 能创建/读取任务状态
4. 能记录当前阶段
5. 能生成 checkpoint
6. 能在新会话/中断后恢复任务
7. 能做最小上下文重建
8. 能加载最小规则/知识包
9. 有至少 1 个主命令 + 1 个恢复命令
10. 有基础验证与示例项目演示

**MVP 不做：**
- 云同步
- 多用户协作
- 向量数据库
- 复杂 UI 面板
- 完整插件市场发布流程自动化
- 全套商店生态

---

# 1. Claude Code 的工作原则

你（Claude Code）在执行本项目时，必须遵循以下原则：

## 1.1 先规划，后修改
任何编码前，先完成：
- 项目结构设计
- MVP 范围确认
- 文件级实施计划

## 1.2 小步提交
每次只完成一个小目标：
- 建目录
- 写清单
- 写一个命令
- 写一个脚本
- 写一个测试
- 验证通过后再继续

## 1.3 始终保留可运行状态
不要一次性生成大量未验证代码。每完成一块就验证：
- 结构是否符合 Claude Code 插件规范
- 命令是否能被识别
- 状态文件是否能生成
- 恢复流程是否可跑通

## 1.4 所有关键结论落盘
不要把关键设计只留在对话里。必须写入文档或状态文件。

## 1.5 以可交付为目标
不是做研究原型，而是做一个：
- 可安装
- 可理解
- 可演示
- 可继续迭代  
的插件工程。

---

# 2. 项目交付物清单

Claude Code 必须产出以下内容。

## 2.1 文档
在 `docs/` 下至少产出：

1. `docs/01-direction.md`
2. `docs/02-positioning.md`
3. `docs/03-architecture.md`
4. `docs/04-mvp-plan.md`
5. `docs/05-dev-log.md`
6. `docs/06-test-plan.md`
7. `docs/07-release-notes.md`

## 2.2 插件工程
产出一个符合 Claude Code 插件规范的目录：

```text
just-enough/
├── .claude-plugin/
│   └── plugin.json
├── commands/
├── skills/
├── agents/              # 可选，MVP 可留空
├── hooks/
├── scripts/
├── runtime/
├── templates/
├── examples/
├── tests/
├── docs/
└── README.md
```

## 2.3 MVP 功能
至少提供以下能力：

- `/just-enough:init`
- `/just-enough:resume`
- `/just-enough:status`
- `/just-enough:checkpoint`

可选加分：
- `/just-enough:close`
- `/just-enough:rebuild-context`

---

# 3. 建议目录结构

Claude Code 应按以下结构初始化项目：

```text
just-enough/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   ├── init.md
│   ├── resume.md
│   ├── status.md
│   └── checkpoint.md
├── skills/
│   ├── using-just-enough/
│   │   └── SKILL.md
│   ├── task-triage/
│   │   └── SKILL.md
│   ├── rebuild-context/
│   │   └── SKILL.md
│   └── verification-memory/
│       └── SKILL.md
├── hooks/
│   └── hooks.json
├── scripts/
│   ├── init-runtime.sh
│   ├── write-checkpoint.sh
│   ├── read-state.sh
│   ├── rebuild-context.sh
│   └── status.sh
├── runtime/
│   ├── schema/
│   │   ├── task-state.json
│   │   ├── stage-state.json
│   │   └── checkpoint.json
│   └── templates/
│       ├── task-state.template.json
│       ├── stage-state.template.json
│       └── checkpoint.template.json
├── examples/
│   └── demo-project/
├── tests/
│   ├── smoke-test.md
│   └── resume-scenario.md
├── docs/
└── README.md
```

---

# 4. 开发阶段 SOP

---

## 阶段 A：项目初始化

### A.1 创建项目目录
创建 `just-enough/` 根目录，并建立标准插件目录结构。

### A.2 编写插件清单
创建 `.claude-plugin/plugin.json`，至少包含：
- name
- description
- version
- author

建议名：
- `just-enough`

### A.3 编写 README
README 必须说明：
- 插件目标
- MVP 范围
- 安装方式
- 命令说明
- runtime 目录作用
- 使用示例

### A.4 编写方向文档
先完成以下三份初稿：
- `docs/01-direction.md`
- `docs/02-positioning.md`
- `docs/03-architecture.md`

**完成标准：**
文档存在，结构清晰，能解释为什么 JustEnough 不等于普通 skill。

---

## 阶段 B：定义 MVP 与状态模型

### B.1 明确状态目录
在项目中定义运行时目录规范。

建议项目运行时目录：
```text
.just-enough/
├── task_state.json
├── stage_state.json
├── checkpoints/
├── knowledge/
├── history/
└── artifacts/
```

### B.2 定义核心状态对象
至少定义三类 JSON 结构：

#### 1）TaskState
字段至少包括：
- task_id
- title
- mode
- status
- current_stage
- goal
- constraints
- knowledge_refs
- created_at
- updated_at

#### 2）StageState
字段至少包括：
- stage
- completed
- pending
- summary
- next_action

#### 3）Checkpoint
字段至少包括：
- checkpoint_id
- task_id
- stage
- summary
- next_action
- timestamp

### B.3 写 schema 与模板
把上述对象模板写入：
- `runtime/schema/`
- `runtime/templates/`

### B.4 编写 `docs/04-mvp-plan.md`
包括：
- 必做功能
- 不做功能
- 实施阶段
- 风险点

---

## 阶段 C：实现基础命令

### C.1 实现 `/just-enough:init`
目标：
- 初始化 `.just-enough/`
- 生成默认状态文件
- 写入第一份 task state
- 写入第一份 stage state

命令说明中要明确：
- 什么时候用
- 输入什么
- 输出什么
- 对项目目录做什么修改

### C.2 实现 `/just-enough:status`
目标：
- 读取 `.just-enough/` 下状态
- 输出当前任务概览
- 输出当前阶段
- 输出最近 checkpoint

### C.3 实现 `/just-enough:checkpoint`
目标：
- 基于当前状态写一个新的 checkpoint
- 记录 summary 和 next_action

### C.4 实现 `/just-enough:resume`
目标：
- 读取最近 checkpoint
- 重建最小上下文
- 输出“继续执行建议”

---

## 阶段 D：实现最小技能层

### D.1 `using-just-enough`
作用：
- 告诉 Claude 何时应该进入 JustEnough 模式
- 强调复杂任务应优先做状态化执行

### D.2 `task-triage`
作用：
- 判断当前请求是简单任务还是复杂任务
- 简单任务可直接处理
- 复杂任务建议先 init

### D.3 `rebuild-context`
作用：
- 从 `.just-enough/` 状态文件与 checkpoint 中重建上下文摘要

### D.4 `verification-memory`
作用：
- 记录当前任务的验证要求
- 在 resume 时提醒不要丢失验证目标

---

## 阶段 E：实现 Hook 与脚本

### E.1 Hook 策略
MVP 只做非常保守的 hook：
- SessionStart 或等价入口：提醒检查是否存在 `.just-enough/`
- 可选 PostToolUse：在关键写入后建议生成 checkpoint

### E.2 脚本实现
建议脚本职责：

#### `init-runtime.sh`
- 创建 `.just-enough/`
- 初始化模板

#### `write-checkpoint.sh`
- 写 checkpoint

#### `read-state.sh`
- 读取状态并格式化输出

#### `rebuild-context.sh`
- 组合 task/stage/checkpoint 摘要

#### `status.sh`
- 快速展示状态摘要

---

## 阶段 F：测试与验证

### F.1 编写测试场景
至少写两个测试文档：

#### `tests/smoke-test.md`
验证：
- 插件能被识别
- 命令能调用
- `.just-enough/` 能创建
- 状态文件结构正确

#### `tests/resume-scenario.md`
验证：
- 初始化任务
- 写 checkpoint
- 模拟中断
- resume 成功输出合理上下文

### F.2 手动验证清单
Claude Code 必须逐项验证：

1. 插件目录是否符合规范
2. `plugin.json` 是否可识别
3. commands 是否可用
4. skills 是否能被发现
5. hooks 是否不报错
6. init 后目录是否正确生成
7. status 是否能读到状态
8. checkpoint 是否生成
9. resume 是否能恢复
10. README 是否足够让别人安装使用

### F.3 记录验证结果
全部验证记录写入：
- `docs/06-test-plan.md`
- `docs/05-dev-log.md`

---

## 阶段 G：打磨交付

### G.1 完善 README
README 必须达到“别人拿到就能试”的水平。

必须包含：
- 什么是 JustEnough
- 解决什么问题
- 目录结构
- 命令列表
- 使用流程
- 示例
- 已知限制

### G.2 写发布说明
在 `docs/07-release-notes.md` 说明：
- v0.1.0 做了什么
- 已知限制
- 下一步计划

### G.3 准备演示项目
在 `examples/demo-project/` 中准备一个简单示例：
- 模拟复杂任务
- init
- checkpoint
- resume
- status

---

# 5. Claude Code 的具体执行顺序

以下顺序必须遵守。

## 第一步：只做规划，不写代码
输出：
1. 项目结构提案
2. 文件清单
3. MVP 范围
4. 状态对象草案

**确认后再进入编码。**

---

## 第二步：先搭骨架
创建：
- 目录结构
- `plugin.json`
- README
- docs 目录下 4 份基础文档

---

## 第三步：先做最小可运行链路
优先实现：
1. `/just-enough:init`
2. `/just-enough:status`
3. `/just-enough:checkpoint`
4. `/just-enough:resume`

做到：
- 能初始化
- 能保存
- 能查看
- 能恢复

---

## 第四步：再补 skill 与 hook
在最小链路跑通之后，再补：
- `using-just-enough`
- `task-triage`
- `rebuild-context`
- `verification-memory`
- 保守 hook

---

## 第五步：测试与自审
逐项测试，并生成：
- 测试结果
- 风险清单
- 后续迭代建议

---

# 6. Claude Code 的输出格式要求

在执行过程中，Claude Code 每一轮输出必须遵循：

## 6.1 先说当前阶段
例如：
- 当前处于：阶段 B / 定义状态模型

## 6.2 再说本轮要做什么
例如：
- 本轮将完成 task_state 模板、stage_state 模板、checkpoint 模板

## 6.3 再执行
进行文件创建/修改

## 6.4 最后汇报结果
包括：
- 新增文件
- 修改文件
- 验证情况
- 下轮计划

---
