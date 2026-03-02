# Decision Matrix Template

## 概述

Decision Matrix 用于系统化评估方案/决策的多个维度，提供清晰的评分和对比框架。

## 模板结构

```json
{
  "decision_matrix": {
    "version": "1.1",
    "topic": "<评估主题>",
    "options": [
      {
        "id": "OPT1",
        "name": "方案名称",
        "description": "方案描述"
      }
    ],
    "criteria": [
      {
        "id": "C1",
        "name": "Desirability",
        "weight": 0.20,
        "description": "需求/吸引力"
      }
    ],
    "evaluations": [
      {
        "option_id": "OPT1",
        "criteria_id": "C1",
        "score": 4,
        "justification": "评分理由",
        "evidence": ["相关证据"]
      }
    ],
    "results": {
      "total_scores": {
        "OPT1": 3.5
      },
      "ranking": ["OPT1", "OPT2"],
      "recommendation": "推荐方案"
    }
  }
}
```

## 评分标准

| 分数 | 含义 | 描述 |
|------|------|------|
| 5 | 优秀 | 显著优势，高度确定 |
| 4 | 良好 | 有优势，基本确定 |
| 3 | 中等 | 持平，不确定 |
| 2 | 较差 | 存在劣势 |
| 1 | 差 | 重大劣势或风险 |

## 决策阈值

| 总分区间 | 决策 |
|---------|------|
| 4.0-5.0 | Go - 强烈推荐 |
| 3.0-3.9 | Go with Conditions - 有条件通过 |
| 2.0-2.9 | Conditional No - 需改进 |
| 1.0-1.9 | No Go - 不推荐 |

## 评分维度详细说明

### 1. Desirability（需求/吸引力）- 20%

目标用户/市场对该解决方案的真实需求程度

### 2. Feasibility（技术可行性）- 20%

当前技术能力能否实现该解决方案

### 3. Viability（商业可行性）- 20%

该解决方案能否产生可持续的商业价值

### 4. Risk（风险控制）- 15%

项目面临的风险及可控程度

### 5. Differentiation（差异化）- 15%

相比竞品的独特优势和进入壁垒

### 6. Cost（成本/资源）- 10%

实现所需资源和成本投入

## 使用规则

1. **每项评分必须有证据支持**
2. **权重总和必须为 100%**
3. **评分必须基于事实，不能主观臆断**
4. **低分项必须有明确理由**

## 示例

```json
{
  "decision_matrix": {
    "version": "1.1",
    "topic": "用PPO+ILR做农业灌溉策略评估",
    "options": [
      {
        "id": "OPT1",
        "name": "PPO + ILR 方案",
        "description": "使用 PPO 算法配合增量学习率"
      },
      {
        "id": "OPT2",
        "name": "传统规则方案",
        "description": "基于专家规则的灌溉策略"
      }
    ],
    "criteria": [
      {"id": "C1", "name": "Desirability", "weight": 0.20, "description": "需求/吸引力"},
      {"id": "C2", "name": "Feasibility", "weight": 0.20, "description": "技术可行性"},
      {"id": "C3", "name": "Viability", "weight": 0.20, "description": "商业可行性"},
      {"id": "C4", "name": "Risk", "weight": 0.15, "description": "风险控制"},
      {"id": "C5", "name": "Differentiation", "weight": 0.15, "description": "差异化"},
      {"id": "C6", "name": "Cost", "weight": 0.10, "description": "成本/资源"}
    ],
    "evaluations": [
      {
        "option_id": "OPT1",
        "criteria_id": "C1",
        "score": 4,
        "justification": "智慧农业市场需求强烈，灌溉节水是核心需求",
        "evidence": ["MarketsandMarkets 报告", "FAO 水资源统计"]
      }
    ],
    "results": {
      "total_scores": {
        "OPT1": 3.25,
        "OPT2": 2.80
      },
      "ranking": ["OPT1", "OPT2"],
      "recommendation": "OPT1 - PPO+ILR 方案"
    }
  }
}
```
