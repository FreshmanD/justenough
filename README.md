# JustEnough

> 自适应任务运行层 — 根据任务复杂度自动选择最合适的工作流程，简单任务轻量化快速完成，复杂任务引入结构化推理保证效果。

## 设计哲学

JustEnough 从两个前辈身上学习：
- **Superpowers** 的简洁易用 — 使用简单且效果好
- **LoongFlow** 的结构化推理 — 在复杂任务上保证质量

**核心问题**：Superpowers 没有持久化，上下文压缩后会跑偏；LoongFlow 效果好但使用成本太高。

**解决方案**：JustEnough 是一个自适应系统 — 根据任务难度动态选择策略，简单任务省 token，复杂任务保证效果，所有任务防止上下文丢失。

## 核心特性

| 特性 | 说明 |
|------|------|
| **自适应流程** | 自动检测任务复杂度，选择轻量或深度工作流 |
| **零门槛启动** | `/justenough:init [任务描述]` — 无需回答问题，立即开始 |
| **自动推进** | Stage 自动推进，只在关键决策点问你 |
| **持久化记忆** | Checkpoint + 状态持久，防止上下文丢失后跑偏 |
| **多任务切换** | Stash & restore，随时切换任务不丢进度 |

## 复杂度模式

| 模式 | 流程 | Token 消耗 | 适用场景 |
|------|------|------------|----------|
| **light** | clarify → execute → done | ⭐ 最低 | Bug 修复、简单改动 |
| **standard** | clarify → plan → execute → verify → done | ⭐⭐ 中 | 大多数开发任务 |
| **deep** | PES 思考范式（借鉴 LoongFlow） | ⭐⭐⭐ 完整 | 架构重构、复杂迁移 |

**自动检测**：根据文件数、约束条件、跨模块程度等自动选择模式，无需手动指定。

## 命令

| 命令 | 说明 |
|------|------|
| `/justenough:init [描述]` | 初始化任务 — 零问题，立即开始 |
| `/justenough:next` | 推进到下一个 stage |
| `/justenough:status` | 查看当前状态和进度 |
| `/justenough:checkpoint [摘要]` | 保存检查点 |
| `/justenough:resume` | 从检查点恢复 |
| `/justenough:switch <任务>` | 切换到其他任务 |
| `/justenough:tasks` | 查看所有任务 |

## 快速开始

```bash
# 安装插件
claude plugin add https://github.com/FreshmanD/justenough

# 启动任务（自动检测复杂度）
/justenough:init 重构用户认证模块，支持 OAuth2

# 剩下的交给 auto-drive
# - 简单任务自动完成
# - 复杂任务自动引入深度推理
# - 只在关键决策点问你
```

## Light / Standard / Deep 模式对比

### Light 模式（简单任务）

适合：Bug 修复、小改动、单文件修改

```
用户: /justenough:init 修复登录页 CSS
Auto-drive:
  1. clarify — 用户要求已足够清晰，跳过
  2. execute — 直接执行
  3. done — 自动完成
```

### Standard 模式（大多数任务）

适合：功能开发、多文件改动、测试验证

```
用户: /justenough:init 实现用户画像功能，需要支持导出
Auto-drive:
  1. clarify — 理解需求和边界
  2. plan — 生成方案，用户确认
  3. execute — 执行，关键步骤自动 checkpoint
  4. verify — 验证所有需求满足
  5. done
```

### Deep 模式（复杂任务 — 借鉴 LoongFlow PES）

适合：架构重构、跨系统迁移、需要结构化推理

借鉴 LoongFlow 的 PES（Plan-Execute-Summarize）思考范式：

```
用户: /justenough:init 重构微服务架构，从单体拆分为 5 个服务
Auto-drive (Deep Mode):
  Plan:
    - 理解当前架构和目标架构
    - 回顾类似经验（如果有）
    - 设计分阶段迁移方案
    - 用户确认方案

  Execute:
    - 按计划执行
    - 验证每个中间结果
    - 遇到问题自动调整

  Summarize:
    - 反思成功和失败
    - 提取可复用经验
    - 更新 Checkpoint

  → Loop until done
```

## 与 Superpowers 的区别

| 维度 | Superpowers | JustEnough |
|------|-------------|------------|
| 流程复杂度 | 固定流程，步骤多 | 自适应，简单任务简单做 |
| 上下文丢失 | 上下文压缩后会跑偏 | Checkpoint 持久化，稳定恢复 |
| 使用成本 | 中等 | 简单任务更低 |
| 复杂任务 | 仍需手动推进 | Deep 模式自动深度推理 |

## 与 LoongFlow 的区别

| 维度 | LoongFlow | JustEnough |
|------|-----------|------------|
| 部署方式 | Python 平台部署 | Claude Code 插件 |
| 使用成本 | 高（需要配置） | 低（即装即用） |
| 复杂任务 | ✅ 进化搜索 | ✅ PES 思考范式 |
| 记忆 | 进化树记忆 | Checkpoint + 经验复用 |

## 架构

```
Claude Code Host
    ↓
Auto-Drive Engine (复杂度检测 → 选择模式 → 推进 stage)
    ↓
JustEnough Runtime (.just-enough/ 状态目录)
    ↓
Shell Scripts (文件操作) + Claude JSON ops (状态读写)
```

## License

MIT
