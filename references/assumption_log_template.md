# Assumption Log Template

## 概述

Assumption Log 用于记录评估过程中的假设、推断和未经验证的观点，确保决策的透明度。

## 模板结构

```json
{
  "assumption_log": {
    "version": "1.1",
    "topic": "<评估主题>",
    "generated_at": "YYYY-MM-DDTHH:MM:SSZ",
    "assumptions": [
      {
        "id": "A1",
        "category": "technical|market|risk|delivery",
        "statement": "假设内容",
        "confidence": "high|medium|low",
        "evidence_required": ["需要的证据1", "需要的证据2"],
        "validated": true|false,
        "validation_notes": "验证说明"
      }
    ],
    "inferences": [
      {
        "id": "I1",
        "statement": "推断内容",
        "based_on": ["假设ID或来源"],
        "confidence": "high|medium|low"
      }
    ],
    "open_questions": [
      {
        "id": "Q1",
        "question": "未解决问题",
        "priority": "high|medium|low",
        "impact": "对决策的影响"
      }
    ]
  }
}
```

## 字段说明

| 字段 | 类型 | 说明 |
|------|------|------|
| id | string | 唯一标识符 (A1, A2, ...) |
| category | string | 假设类别 |
| statement | string | 假设内容 |
| confidence | string | 置信度 |
| evidence_required | array | 需要哪些证据来验证 |
| validated | boolean | 是否已验证 |
| validation_notes | string | 验证说明 |

## 使用规则

1. **每条假设必须标记置信度**：high/medium/low
2. **低置信度假设需要明确标注**：需要哪些证据来验证
3. **所有 open_questions 必须有优先级**
4. **决策时优先考虑已验证的假设**

## 示例

```json
{
  "assumption_log": {
    "version": "1.1",
    "topic": "用PPO+ILR做农业灌溉策略评估",
    "assumptions": [
      {
        "id": "A1",
        "category": "technical",
        "statement": "PPO 算法适用于农业灌溉控制任务",
        "confidence": "high",
        "evidence_required": [],
        "validated": true,
        "validation_notes": "多篇论文证实 PPO 在连续控制任务中的有效性"
      },
      {
        "id": "A2",
        "category": "market",
        "statement": "智慧农业市场规模年增长 15%",
        "confidence": "medium",
        "evidence_required": ["最新市场报告数据", "第三方验证"],
        "validated": false,
        "validation_notes": "需要 2024-2025 年最新数据验证"
      }
    ],
    "open_questions": [
      {
        "id": "Q1",
        "question": "ILR 在农业场景的具体效果如何？",
        "priority": "high",
        "impact": "影响技术选型决策"
      }
    ]
  }
}
```

## 决策规则

- **高置信度假设**：可直接用于决策
- **中置信度假设**：需要交叉验证
- **低置信度假设**：标记为 Hypothesis，在报告中明确标注
