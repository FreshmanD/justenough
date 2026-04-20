# JustEnough — 定位文档

## 1. 产品愿景

> **自适应任务运行层** — 简单任务轻量化快速完成，复杂任务引入结构化推理保证效果。

JustEnough 从两个前辈身上学习：
- **Superpowers** 的简洁易用 — 使用简单且效果好
- **LoongFlow** 的结构化推理 — 在复杂任务上保证质量

**解决的核心问题**：
1. Superpowers 没有持久化，上下文压缩后会跑偏
2. LoongFlow 效果好但使用成本太高

## 2. 设计哲学

### 自适应复杂度

不同的任务需要不同的工作流程：

| 任务类型 | 工作流程 | Token 消耗 | 代表场景 |
|---------|---------|-----------|---------|
| 简单任务 | clarify → execute → done | 最低 | Bug 修复、单文件修改 |
| 标准任务 | clarify → plan → execute → verify → done | 中等 | 功能开发、测试验证 |
| 复杂任务 | PES 思考范式（Plan-Execute-Summarize 循环） | 完整 | 架构重构、跨系统迁移 |

**自动检测**：不需要用户指定模式，系统根据任务特征自动选择。

### 借鉴 LoongFlow PES

在 Deep 模式下，JustEnough 引入 LoongFlow 的 PES（Plan-Execute-Summarize）思考范式：

```
Plan: 理解任务 + 回顾经验 + 设计方案
Execute: 结构化执行 + 验证中间结果
Summarize: 反思 + 提取经验 + 更新记忆
     ↓
Loop until done
```

这让 JustEnough 在复杂任务上有结构化推理能力，而不是盲目试错。

## 3. 在生态系统中的位置

```
宿主 Agent（Claude Code）
    ↓
规则层 / Skill 层 / Workflow 层（CLAUDE.md, Superpowers 等）
    ↓
JustEnough Runtime Layer  ← 我们在这里
    ↓
状态持久 / Checkpoint / Context Rebuild / 复杂度自适应
```

JustEnough 不替代规则层，而是**在其之下增加"状态层"**。

## 4. 目标用户场景

### 场景 1：简单任务（Light 模式）

用户提出一个简单修复，系统自动选择最简流程：

```
用户: /justenough:init 修复登录页按钮样式
Auto-drive:
  - 检测为 light 模式
  - clarify 已足够清晰，跳过
  - 直接 execute
  - 自动 done
```

### 场景 2：标准任务（Standard 模式）

大多数开发任务，自动选择 5 阶段流程：

```
用户: /justenough:init 实现用户导出功能
Auto-drive:
  - 检测为 standard 模式
  - clarify → plan → execute → verify → done
  - plan 阶段需要用户确认方案
  - 关键步骤自动 checkpoint
```

### 场景 3：复杂任务（Deep 模式）

架构重构等复杂任务，引入 PES 结构化推理：

```
用户: /justenough:init 从单体重构为微服务
Auto-drive:
  - 检测为 deep 模式
  - 启用 PES 范式：
    - Plan: 分析架构、设计分阶段方案
    - Execute: 按计划执行、验证中间结果
    - Summarize: 反思、提取经验、更新记忆
  - Loop 直到 done
  - 全程保持用户知情
```

## 5. 差异化定位

| 维度 | Superpowers | JustEnough | LoongFlow |
|------|-------------|------------|-----------|
| 安装方式 | 插件 | 插件 | Python 包 |
| 复杂度自适应 | ❌ 固定流程 | ✅ 自动检测 | ✅ |
| 持久化记忆 | ❌ 无 | ✅ Checkpoint | ✅ 进化记忆 |
| 上下文丢失 | ❌ 会跑偏 | ✅ 稳定恢复 | ✅ |
| 使用成本 | 中 | 低 | 高 |
| 结构化推理 | ❌ | ✅ Deep 模式 | ✅ PES |
| 适用场景 | 中 | 中-高 | 高 |

## 6. 核心原则

1. **零门槛启动** — 不问问题，自动检测，即刻开始
2. **只问关键问题** — 只在真正需要用户决策时打扰
3. **防止上下文丢失** — Checkpoint + 自动恢复
4. **自适应复杂度** — 简单任务简单做，复杂任务认真做
5. **保持轻量** — 不引入重依赖，不做平台部署
