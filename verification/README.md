# 有限域契约验证

- 实现提交 `6128bb9edafb29f7a809ea0a133f4c94997f7483`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为读取 https://www.w3.org/TR/xmlschema-1/ 中单根匿名 complexType 和 sequence 的子集。检查无命名空间实例的子元素顺序、minOccurs、maxOccurs、unbounded 和 string、integer、boolean、decimal 词法。两份文档共用深度上限，错误标明来源与字节位置。拒绝属性、重复子规则、导入、派生、自定义类型和嵌套复杂类型。
- [独立判据及枚举](model.k) 生成 182 个观察值，期望为真的有 44 个，为假的有 138 个。
- 输入边界为三种最小次数、四种最大次数、0–4 个实例和三个整数词法样本，独立检查模式错误、缺项、超量与非法值。端到端另测可选字段、多种类型、空文档、重复属性、错配闭合及重放。
- 契约文件 SHA-256 为 `95ef86684f199b29ba1b22bf60809442af5bfc3484282aa116f639542854e539`。

## 结果

```text
states: 363 generated, 182 distinct, 0 left on queue, depth 2
actions (times enabled): Done=181 Evaluate=181
VERDICT: PASS
states: 365 generated, 183 distinct, 0 left on queue, depth 2
actions (times enabled): Done=182 Evaluate=182
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `seen < r.max` 改为 `seen <= r.max` 后，第 3 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
