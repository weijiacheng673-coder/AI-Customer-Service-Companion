# Coze 情景陪练工作流 · 内容草案

参照 `卡片挂失`（`card_loss_handling`，文件见 `Chatflow-card_loss_handling-draft-7012/workflow/card_loss_handling-draft.yaml`）已经在 Coze 上线的结构，为其余 5 条业务线整理了同样格式的题目内容，供在 Coze 工作流编辑器里手动搭建。

## 结构约定（照抄卡片挂失那份即可）

```
start(USER_INPUT)
  └─ 选择器：USER_INPUT == "练习" ？
       ├─ true  → 练习1(固定问题) → 练习1-评分(LLM，按踩点打分) → 练习2 → 练习2-评分 → 练习3 → ... → end
       └─ false → 通关1-润色(LLM，从5条候选客户说法里随机挑1句原样输出)
                    → 问答1(展示润色后的问题) → 通关1-评分(LLM，踩点+应变能力评分) → 通关2-润色 → ... → end
```

- **练习模式**固定问题原文；**通关模式**从 5 句候选客户说法里随机抽 1 句（增加口语变体，不改变考察点）。
- 每题的"踩点标准"练习模式和通关模式一致；通关模式额外加"应变能力"评分（安抚情绪/给出明确指引/主动询问必要信息，各 10 分，满分 30），公式跟卡片挂失那份完全一样：
  ```
  踩点得分 = 命中踩点数 / 踩点总数 × 70
  应变得分 = 应变能力评分（0-30）
  总分 = 踩点得分 + 应变得分
  ```
- end 节点按卡片挂失的格式汇总 4 轮的 `score_p_*`/`feedback_p_*`（练习）和 `score_a_*`/`feedback_a_*`（通关）。
- 每条业务线下面的"参考答案"直接摘自知识库里已有的【标准话术】，不是我编的，可以直接用；踩点标准是我从对应的【RAG知识点】提炼的，建议你过一遍。

## 搭完之后要做的事

1. 在 Coze 里把对应工作流发布，拿到新的 `workflow_id`。
2. 后端注册：`POST /api/v1/admin/coze-workflows`，body 参照卡片挂失那条：
   ```json
   {
     "business_line": "密码管理",
     "workflow_id": "<发布后的新ID>",
     "bot_id": "7665622580547846184",
     "mode_param_key": "USER_INPUT",
     "practice_mode_value": "练习",
     "tongguan_mode_value": "通关",
     "enabled": true
   }
   ```
3. 管理后台"配置大厅"里把对应 4 道题的题目节点（question_text / reference_answer / key_points）录入 `PracticeNodeQuestion`（内容就是下面几份文档里的"练习N"那栏），保证本地打分对得上。

## 业务线清单

- [密码管理.md](./密码管理.md)
- [账户冻结.md](./账户冻结.md)
- [信息更新.md](./信息更新.md)
- [营销活动.md](./营销活动.md)
- [信用卡营销.md](./信用卡营销.md)（外呼场景，结构略有调整，见文件内说明）
