---
name: round-table
description: 圆桌会议 Skill - 多维度外部检索与综合评估报告生成。支持：主agent澄清问题 + 5个subagent并行检索 + 圆桌讨论汇总 + 输出 Go/No-Go 评估报告。
disable-model-invocation: true
argument-hint: "<topic>"
allowed-tools: null
---

# 圆桌会议 Skill：/round-table

## 概述

/round-table 是一个结构化评估 Skill，通过 5 个专业 subagent 并行外部检索，从技术、市场、竞争、风险、交付 5 个维度收集证据，最终生成综合评估报告（Go/No-Go）。

## 输出产物

所有输出写入 `./round-table/<timestamp>-<slug>/` 目录：
- `brief.json` - 评估主题摘要（含 assumptions）
- `sources.json` - 所有 subagent 的证据来源汇总
- `claims.json` - 结构化 claims（含 counter_evidence）
- `report.md` - 最终评估报告

## 证据门槛 v1.1

### Gate 1: Evidence Threshold

- **通过**：每条结论 >= 2 独立来源 → 标记为 `Evidence`
- **不通过**：< 2 个来源 → 标记为 `Hypothesis`

### Gate 2: Counterpoint Required

- 每个 claims 组必须包含至少 1 条 `counter_evidence`（反证/对立观点）
- 如果无反证，需明确说明"未找到反证"或"该领域无明显对立观点"

### 标注规则

| 标注 | 含义 | 要求 |
|------|------|------|
| `Evidence` | 有充分证据 | >= 2 独立来源 |
| `Hypothesis` | 假设/推断 | < 2 来源，需验证 |
| `Counter-evidence` | 反证/对立 | 每组至少 1 条 |

## Step0: Preflight Check

在启动圆桌会议前，必须执行以下预检：

### 预检项目

#### 1. Subagent 可用性检查

检查以下 5 个 subagent 是否存在：

| Agent | 位置 | 状态 |
|-------|------|------|
| `rt-tech` | `C:\Users\hcai\.claude\agents\rt-tech.md` | 检查是否存在 |
| `rt-market` | `C:\Users\hcai\.claude\agents\rt-market.md` | 检查是否存在 |
| `rt-competition` | `C:\Users\hcai\.claude\agents\rt-competition.md` | 检查是否存在 |
| `rt-risk` | `C:\Users\hcai\.claude\agents\rt-risk.md` | 检查是否存在 |
| `rt-delivery` | `C:\Users\hcai\.claude\agents\rt-delivery.md` | 检查是否存在 |

**诊断输出**：
```
[Preflight] Checking subagents...
  ✓ rt-tech: found
  ✓ rt-market: found
  ✓ rt-competition: found
  ✓ rt-risk: found
  ✓ rt-delivery: found
```

**修复指引**：如果缺少 subagent，需要创建 `C:\Users\hcai\.claude\agents\rt-*.md` 文件，参考其他 round-table subagent 的结构。

#### 2. Schema 文件检查

验证 `evidence_card_schema.json` 可解析：

- 位置：`C:\Users\hcai\.claude\skills\round-table\references\evidence_card_schema.json`

**诊断输出**：
```
[Preflight] Checking schema...
  ✓ evidence_card_schema.json: valid JSON
```

**修复指引**：如果 schema 无效，使用 JSON 格式验证工具修复 JSON 语法错误。

#### 3. 输出目录检查

验证 `./round-table/` 目录可创建：

**诊断输出**：
```
[Preflight] Checking output directory...
  ✓ ./round-table/: writable
```

**修复指引**：如果目录不可写，检查工作目录的写权限。

### search_status 机制

预检结果决定 `search_status`：

| 状态 | 条件 | 行动 |
|------|------|------|
| `healthy` | 所有检查通过 | 继续执行圆桌会议 |
| `degraded` | 任何检查失败 | 显示失败原因 + 修复指引，询问用户是否继续 |

**degraded 状态输出示例**：
```
[Preflight] FAILED
  ✗ rt-tech: NOT FOUND - 创建 C:\Users\hcai\.claude\agents\rt-tech.md
  ✗ rt-market: found
  ✓ rt-competition: found
  ✓ rt-risk: found
  ✓ rt-delivery: found
  ✓ evidence_card_schema.json: valid JSON
  ✓ ./round-table/: writable

search_status: degraded
reason: missing subagent(s)

修复指引：
1. 创建缺失的 subagent 文件
2. 参考 C:\Users\hcai\.claude\agents\ 目录下其他 agent 的结构
3. 重新运行 /round-table

是否继续执行？(y/N)
```

## 流程步骤 v1.1

### Step 1: 主题澄清（主 Agent）

收到用户 `/round-table <topic>` 后：

1. **解析主题**：提取核心问题、领域、目标
2. **澄清问题**（如有需要，最多 3 个）：
   - 业务背景/使用场景？
   - 目标用户/受众？
   - 成功标准/约束条件？
3. **构建 Brief**：写入 `brief.json`

如果信息不足，明确假设并继续，记录在 `brief.json` 的 `assumptions` 字段。

### Step 2: 并行检索（5 个 Subagent）

启动 5 个 subagent 并行执行检索：

| Agent | 职责 | 检索重点 |
|-------|------|----------|
| `rt-tech` | 技术可行性 | 技术原理、算法、论文、SOTA 方法、数据集 |
| `rt-market` | 市场/需求 | 市场规模、用户痛点、现有解决方案、趋势 |
| `rt-competition` | 竞争格局 | 竞品分析、市场份额、差异化机会 |
| `rt-risk` | 风险评估 | 技术风险、商业风险、合规风险、实施风险 |
| `rt-delivery` | 交付能力 | 资源需求、时间线、团队能力、依赖项 |

**Subagent 调用方式**：

首先尝试显式委派 rt-* agents：

```
Use the rt-tech subagent to research technical feasibility...
Use the rt-market subagent to analyze market demand...
Use the rt-competition subagent to analyze competitive landscape...
Use the rt-risk subagent to assess risk factors...
Use the rt-delivery subagent to evaluate delivery capabilities...
```

**委派示例**：
```
Use the rt-tech subagent to research technical feasibility for: {topic}
Context from brief: {brief_json}
Focus on: 技术原理、算法、论文、SOTA 方法、数据集
```

**Fallback 机制**（如果 rt-* agents 不可用）：

1. **优先方案**：使用 MCP Web Search 直接检索
   - 调用 `mcp__MiniMax__web_search` 工具
   - 为每个维度执行独立搜索查询
   - 手动整理搜索结果为 claims 格式

2. **备选方案**：使用通用 agent 委派
   - 委派给 explore agent：`Use the explore subagent to research...`
   - 或委派给 general-purpose agent：`Use the general-purpose subagent to analyze...`
   - 提供完整的检索要求作为 prompt 的一部分

3. **降级方案**：使用内置知识
   - 如果所有外部检索都失败，标注 "degraded" 状态
   - 明确标注哪些结论是基于假设而非外部验证

**检索结果处理**：
- 每个 subagent 必须返回符合 `evidence_card_schema.json` 的 JSON
- 如果使用 fallback，主 agent 需要手动将结果转换为标准格式

### Step 3: 证据收集与汇总

每个 subagent 必须返回符合 `evidence_card_schema.json` 的 JSON 输出。

**统一数据契约**：
```json
{
  "dimension": "tech|market|competition|risk|delivery",
  "topic": "<评估主题>",
  "findings": [
    {
      "type": "fact|claim|benchmark|example",
      "content": "发现内容",
      "source": {
        "title": "来源标题",
        "url": "来源链接",
        "date": "YYYY-MM-DD"
      },
      "confidence": "high|medium|low",
      "relevance": 1-5
    }
  ],
  "summary": "维度摘要（100字内）",
  "gaps": ["未解决的疑问"]
}
```

### Step 4: 圆桌讨论与报告生成

1. **汇总所有证据**：合并 5 个维度的 `findings`
2. **评分**：使用 `rubric.md` 的评分维度
3. **生成报告**：按照 `report_template.md` 模板生成 `report.md`

### Step 5: 落盘输出

产物落盘到 `./round-table/<timestamp>-<slug>/`：
```
round-table/
└── 20260202-091530-ppo-irrigation/
    ├── brief.json
    ├── sources.json
    └── report.md
```

## 失败降级规则

如果外部检索失败，按照以下优先级降级：

1. **MCP 搜索失败**：使用内置知识 + 明确标注"网络不可用"
2. **单个 subagent 失败**：其他 4 个 subagent 继续，报告中标注"XX 维度数据缺失"
3. **全部 subagent 失败**：基于假设生成 degraded 报告，标注"缺乏外部验证"

**降级输出样例**：
```json
{
  "status": "degraded",
  "reason": "MCP search unavailable",
  "assumptions": ["假设1", "假设2"],
  "report": "（降级报告内容）"
}
```

## Subagent 调度指令

### 显式委派格式

**调用 rt-tech**：
```
Use the rt-tech subagent to research technical feasibility for:
- Topic: {topic}
- Context: {brief_json}
- Focus: 技术原理、算法、论文、SOTA 方法、数据集
```

**调用 rt-market**：
```
Use the rt-market subagent to analyze market demand for:
- Topic: {topic}
- Context: {brief_json}
- Focus: 市场规模、用户痛点、趋势分析
```

**调用 rt-competition**：
```
Use the rt-competition subagent to analyze competitive landscape for:
- Topic: {topic}
- Context: {brief_json}
- Focus: 竞品分析、市场份额、差异化机会
```

**调用 rt-risk**：
```
Use the rt-risk subagent to assess risk factors for:
- Topic: {topic}
- Context: {brief_json}
- Focus: 技术风险、商业风险、合规风险
```

**调用 rt-delivery**：
```
Use the rt-delivery subagent to evaluate delivery capabilities for:
- Topic: {topic}
- Context: {brief_json}
- Focus: 资源需求、时间线、团队能力
```

## 评分维度（Rubric）

使用以下维度评分（1-5 分）：

| 维度 | 说明 | 权重 |
|------|------|------|
| Desirability | 需求/吸引力 | 20% |
| Feasibility | 技术可行性 | 20% |
| Viability | 商业可行性 | 20% |
| Risk | 风险控制 | 15% |
| Differentiation | 差异化 | 15% |
| Cost | 成本/资源 | 10% |

## 报告必含内容 v1.1

`report.md` 必须包含：
1. **执行摘要**（50字内）
2. **Go/No-Go 决策**（明确结论，含决策理由）
3. **Scorecard（评分矩阵）**：6 维度评分 + 加权总分
4. **Assumptions（假设日志）**：记录所有假设及置信度
5. **Claims + Counter-evidence**：结构化 claims，含反证
6. **推荐方案**（如果有）
7. **风险列表**（Top 5，含严重性/可能性评级）
8. **下一步实验建议**（3-5 条，优先级排序）
9. **证据来源**（引用 sources.json）

### claims.json 结构
```json
{
  "claims": [
    {
      "id": "C1",
      "dimension": "tech",
      "statement": "结论陈述",
      "type": "Evidence|Hypothesis",
      "evidence": [
        {"source": "...", "relevance": 5}
      ],
      "counter_evidence": [
        {"source": "...", "relevance": 3}
      ],
      "confidence": "high|medium|low"
    }
  ]
}
```

## 触发方式

```
/round-table <topic>
```

示例：
- `/round-table 用PPO+ILR做农业灌溉策略评估`
- `/round-table 智能客服大模型落地`

## 文件依赖

- `references/rubric.md` - 评分维度详细说明（含 Evidence Gate 规则）
- `references/report_template.md` - 报告结构模板
- `references/evidence_card_schema.json` - subagent 输出 JSON Schema
- `references/assumption_log_template.md` - 假设日志模板 v1.1
- `references/decision_matrix_template.md` - 决策矩阵模板
- `examples.md` - 调用示例

## Subagent 位置

- `C:\Users\hcai\.claude\agents\rt-tech.md`
- `C:\Users\hcai\.claude\agents\rt-market.md`
- `C:\Users\hcai\.claude\agents\rt-competition.md`
- `C:\Users\hcai\.claude\agents\rt-risk.md`
- `C:\Users\hcai\.claude\agents\rt-delivery.md`
