# JustEnough — 定位文档

## 1. 产品定位

> JustEnough 是一个以 Claude Code 插件形式交付的轻量 runtime。

它不是普通 skill 集合，而是一个"最小持久化任务运行层"，用于增强复杂任务、长任务、验证任务的稳定性与可恢复性。

## 2. 在生态系统中的位置

```
宿主 Agent（Claude Code）
    ↓
规则层 / Skill 层 / Workflow 层（CLAUDE.md, .claude/rules/, Superpowers 等）
    ↓
JustEnough Runtime Layer  ← 我们在这里
    ↓
本地状态 / checkpoint / context rebuild / verification memory
```

JustEnough 不替代规则层，而是**在其之下增加"状态层"**。

## 3. 目标用户场景

### 场景 1：复杂研发任务
用户提出一个复杂功能，任务需要经过澄清 → 计划 → 执行 → 验证 → 中断恢复。JustEnough 把状态存下来，下次可继续。

### 场景 2：验证任务
用户前期已明确测试策略、成功标准、约束条件。后续执行或恢复时，Claude 不应忘记这些规则。JustEnough 通过 verification memory 确保关键验证要求不丢失。

### 场景 3：跨会话开发
用户今天开一个会话做一半，明天新开会话继续。JustEnough 帮助 Claude 重新进入正确状态。

## 4. 差异化定位

| 维度 | 普通 Skill | JustEnough | 重型框架 |
|------|-----------|------------|---------|
| 安装方式 | 插件安装 | 插件安装 | 平台部署 |
| 状态持久化 | 无/弱 | JSON 文件 | 数据库 |
| 上下文重建 | 无 | 从文件重建 | 完整上下文管理 |
| Checkpoint | 无 | 有 | 有 |
| Resume | 无 | 有 | 有 |
| 学习成本 | 低 | 低 | 高 |
| 适用复杂度 | 中 | 中高 | 高 |

## 5. "JustEnough"的含义

这个名字强调设计哲学：

- **只做关键缺口** — 不把整个 agent 系统重做一遍
- **只保留真正有用的能力** — task state, stage state, checkpoint, resume, verification memory
- **控制复杂度** — 不引入云同步、向量数据库、仪表盘等

> 只做刚刚足够支撑复杂任务稳定性的那部分。

## 6. MVP 定位

v0.1 的定位不是成为完整产品，而是证明一个命题：

> **在 Claude Code 插件体系内，可以做出一个"比普通 skill 更像 runtime"的轻量能力层。**
