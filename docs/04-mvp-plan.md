# JustEnough — MVP 计划

## 1. MVP 目标

证明一个命题：**在 Claude Code 插件体系内，可以做出一个"比普通 skill 更像 runtime"的轻量能力层。**

## 2. MVP 功能范围

### 2.1 必做功能

| # | 功能 | 说明 | 阶段 |
|---|------|------|------|
| 1 | 插件基础结构 | `.claude-plugin/plugin.json` + 目录规范 | A |
| 2 | 运行时目录 | `.just-enough/` 创建与管理 | A |
| 3 | TaskState | 任务全局状态对象 | B |
| 4 | StageState | 阶段执行状态对象 | B |
| 5 | Checkpoint | 可恢复检查点对象 | B |
| 6 | `/just-enough:init` | 初始化任务和运行时目录 | C |
| 7 | `/just-enough:status` | 查看当前任务状态概览 | C |
| 8 | `/just-enough:checkpoint` | 生成检查点 | C |
| 9 | `/just-enough:resume` | 从检查点恢复上下文 | C |
| 10 | `using-just-enough` skill | 入门引导 | D |
| 11 | `task-triage` skill | 任务分诊 | D |
| 12 | `rebuild-context` skill | 上下文重建 | D |
| 13 | `verification-memory` skill | 验证记忆 | D |
| 14 | SessionStart hook | 提醒检查 `.just-enough/` | E |
| 15 | Shell 脚本 | 5 个文件操作脚本 | E |
| 16 | Schema + 模板 | 状态对象的 JSON Schema 和模板 | B |
| 17 | README | 安装使用说明 | F |
| 18 | 测试 | 冒烟测试 + resume 场景测试 | F |
| 19 | 发布说明 | v0.1.0 release notes | G |

### 2.2 不做功能

| 不做 | 原因 |
|------|------|
| 云同步 | 超出 MVP 范围，增加部署复杂度 |
| 向量检索 | 不必要，JSON + 文本即可 |
| 团队协作 | 不是 MVP 目标用户场景 |
| Dashboard/可视化面板 | 过度设计 |
| 多 Agent 编排 | 超出单任务运行时定位 |
| 插件市场发布自动化 | 发布流程可手动完成 |
| 通用框架化抽象 | 避免 YAGNI |

## 3. 实施阶段

### 阶段 A：项目初始化（已完成）
- 创建目录结构
- 编写 plugin.json
- 编写 README 初稿
- 编写方向/定位/架构文档

### 阶段 B：定义状态模型
- 定义 TaskState / StageState / Checkpoint 的 JSON Schema
- 创建状态模板文件
- 编写 MVP 计划文档

### 阶段 C：实现核心命令
- `/just-enough:init` — 初始化运行时目录和任务状态
- `/just-enough:status` — 读取并展示状态
- `/just-enough:checkpoint` — 生成检查点
- `/just-enough:resume` — 从检查点恢复

**验证标准**：init → checkpoint → status → resume 链路可跑通。

### 阶段 D：实现辅助 Skill
- `using-just-enough` — 引导何时使用
- `task-triage` — 判断任务复杂度
- `rebuild-context` — 重建上下文摘要
- `verification-memory` — 验证规则记忆

### 阶段 E：实现 Hook 与脚本
- SessionStart hook：检测 `.just-enough/` 并提示
- 5 个 Shell 脚本：init-runtime / write-checkpoint / read-state / rebuild-context / status

### 阶段 F：测试与验证
- 冒烟测试：插件可识别、命令可调用、目录可创建、状态结构正确
- Resume 场景测试：init → checkpoint → 中断 → resume 成功
- 手动验证清单：逐项确认

### 阶段 G：打磨交付
- 完善 README
- 编写发布说明
- 准备示例项目
- 记录开发日志和测试结果

## 4. 风险点

| 风险 | 影响 | 缓解措施 |
|------|------|---------|
| SKILL.md 指导力不足导致 Claude 不按流程执行 | 用户无法正确使用 | 写具体步骤和示例，减少模糊空间 |
| Shell 脚本跨平台兼容性问题 | Windows 用户无法使用 | 使用 POSIX 兼容语法，提供 run-hook.cmd |
| 状态文件损坏或格式错误 | 功能失效 | Schema 校验，手工可编辑修复 |
| Hook 执行超时 | 影响会话启动 | 脚本保持轻量，设置合理 timeout |
| 过度设计倾向 | MVP 膨胀 | 严格按 MVP 清单执行，超出部分标注"后续" |

## 5. 验证清单

MVP 完成的标准是以下全部通过：

- [ ] 插件目录符合 Claude Code 插件规范
- [ ] `plugin.json` 可被 Claude Code 识别
- [ ] Skills 可被发现和触发
- [ ] Hook 不报错
- [ ] `/just-enough:init` 能创建 `.just-enough/` 目录
- [ ] `/just-enough:status` 能读取并展示状态
- [ ] `/just-enough:checkpoint` 能生成检查点文件
- [ ] `/just-enough:resume` 能从检查点恢复上下文
- [ ] README 足够让别人安装试用
