# JustEnough — Release Notes v0.3.0

## What's New in v0.3.0

> **自适应任务运行层** — 简单任务轻量化快速完成，复杂任务引入结构化推理保证效果。

v0.3.0 是 JustEnough 的战略升级版本，从"轻量 runtime"进化为"自适应任务运行层"。

### 核心升级：借鉴 Superpowers 和 LoongFlow

| 来源 | 学到什么 | 如何应用 |
|------|---------|---------|
| **Superpowers** | 使用简单且效果好 | 零问题启动，命令简洁，只在关键点问用户 |
| **LoongFlow** | PES 思考范式保证复杂任务效果 | Deep 模式引入 Plan-Execute-Summarize 结构化推理 |

### 自适应复杂度模式

根据任务复杂度自动选择工作流程：

| 模式 | 流程 | Token 消耗 | 适用场景 |
|------|------|------------|---------|
| `light` | clarify→execute→done | ⭐ 最低 | Bug 修复、简单改动 |
| `standard` | clarify→plan→execute→verify→done | ⭐⭐ 中 | 大多数开发任务 |
| `deep` | PES Loop（借鉴 LoongFlow） | ⭐⭐⭐ 完整 | 架构重构、跨系统迁移 |

**自动检测**：不再需要用户指定模式，系统根据任务特征自动选择。

### Deep 模式：PES 思考范式

在复杂任务上，JustEnough 现在采用 LoongFlow 的 PES（Plan-Execute-Summarize）思考范式：

```
Plan: 理解任务 + 回顾经验 + 设计方案
Execute: 结构化执行 + 验证中间结果
Summarize: 反思 + 提取经验 + 更新记忆
     ↓
Loop until done
```

这让 JustEnough 在复杂任务上有结构化推理能力，而不是盲目试错。

### 其他改进

- **更新的 README** — 更清晰的定位，更好的快速开始体验
- **更新的 positioning 文档** — 详细说明自适应复杂度设计理念
- **增强的 auto-drive skill** — Deep 模式 PES 指导

## v0.2.0 → v0.3.0 变更

| 功能 | v0.2.0 | v0.3.0 |
|------|--------|--------|
| 复杂度模式 | 手动指定 | 自动检测 |
| Deep 模式 | 5 阶段逐步推进 | PES 思考范式循环 |
| Light 模式 | 无特别优化 | clarify 自动跳过 |
| 文档 | 基础 | 完整定位和设计理念 |

## 从 v0.1 迁移

v0.3.0 完全兼容 v0.1 和 v0.2 的状态文件：
- 旧版 `.just-enough/task_state.json` 自动迁移
- Checkpoint 历史完整保留
- 所有命令行为保持一致

## 已知限制

- Deep 模式的 PES 经验复用需要手动 checkpoint
- State 是本地持久化，无云同步
- Shell 脚本需要 Unix-like 环境

## 致谢

- **Superpowers** — 启发 JustEnough 的简洁设计理念
- **LoongFlow** — 提供 PES 思考范式的理论框架
