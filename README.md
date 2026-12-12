# k-doc-xsd

K0251 · 结构约束 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取 https://www.w3.org/TR/xmlschema-1/ 中单根匿名 complexType 和 sequence 的子集。检查无命名空间实例的子元素顺序、minOccurs、maxOccurs、unbounded 和 string、integer、boolean、decimal 词法。两份文档共用深度上限，错误标明来源与字节位置。拒绝属性、重复子规则、导入、派生、自定义类型和嵌套复杂类型。

## 使用与验证

在消费项目运行 `k add kense-labs/k-doc-xsd` 和 `k lock`，然后在源码中使用 `import doc_xsd;`。

[实现](doc_xsd.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三种最小次数、四种最大次数、0–4 个实例和三个整数词法样本，独立检查模式错误、缺项、超量与非法值。端到端另测可选字段、多种类型、空文档、重复属性、错配闭合及重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
