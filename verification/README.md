# 有限域契约验证

- 实现提交 `0c25b486731514575796a34cff8383253ac4f60c`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按外层到根因逐行输出错误码、消息和可选位置，转义反斜杠、ASCII 控制字符和 DEL，总字节预算含已有输出。失败不追加。未做终端折行、Unicode 控制符处理或路径脱敏。
- [独立判据及枚举](model.k) 生成 150 个观察值，期望为真的有 90 个，为假的有 60 个。
- 输入边界为5 类消息、3 类位置、两种嵌套深度及预算相对正确输出差 -2 至 2 字节，检查逐字节文本、预算和输入隔离。端到端另测三层错误、自环、位置缺失和独立重放。
- 契约文件 SHA-256 为 `fde276abfdc67ab9ba46c4ea186efcc939272df8d6b81cc6957def80449a44ac`。

## 结果

```text
states: 299 generated, 150 distinct, 0 left on queue, depth 2
actions (times enabled): Done=149 Evaluate=149
VERDICT: PASS
states: 301 generated, 151 distinct, 0 left on queue, depth 2
actions (times enabled): Done=150 Evaluate=150
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `bytes.len > limit - out.len` 改为 `bytes.len >= limit - out.len` 后，第 2 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
