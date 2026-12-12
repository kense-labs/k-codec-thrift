# 有限域契约验证

- 实现提交 `4d7b3d40e90addf684b22e873493873275c4a985`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为解码 Apache Thrift Compact Protocol 的单个结构。按顺序返回顶层字段 ID、类型、整数或布尔值和载荷范围。递归跳过并检查列表、集合、映射和嵌套结构，深度 1–128。二进制、浮点和 UUID 保留原始字节。未处理 RPC 信封、模式约束或容器元素投影。
- [独立判据及枚举](model.k) 生成 240 个观察值，期望为真的有 60 个，为假的有 180 个。
- 输入边界为十五种字段编号差、四种列表声明数量及四种实际数量，核对字段 ID、类型、结束位置和失败不追加。另测 Python thrift 0.25.0 固定向量和逐前缀短读、空记录、显式 ID、映射嵌套、非法布尔、溢出和重放。
- 契约文件 SHA-256 为 `f0a6e12f341aac02cddb11fe16d4f73913e6f60dfd9c5698f48ad010e8e8e8e4`。

## 结果

```text
states: 479 generated, 240 distinct, 0 left on queue, depth 2
actions (times enabled): Done=239 Evaluate=239
VERDICT: PASS
states: 481 generated, 241 distinct, 0 left on queue, depth 2
actions (times enabled): Done=240 Evaluate=240
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `last += delta` 改为 `last += delta + 1` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
