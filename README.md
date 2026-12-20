# k-doc-xsd

K0251 · 结构约束 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取 https://www.w3.org/TR/xmlschema-1/ 中单根匿名 complexType 和 sequence 的子集。检查无命名空间实例的子元素顺序、minOccurs、maxOccurs、unbounded 和 string、integer、boolean、decimal 词法。两份文档共用深度上限，错误标明来源与字节位置。拒绝属性、重复子规则、导入、派生、自定义类型和嵌套复杂类型。

## 架构与安装

根门面 [`doc_xsd.k`](doc_xsd.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_xsd;`：

```sh
k add kense-labs/k-doc-xsd --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_xsd.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三种最小次数、四种最大次数、0–4 个实例和三个整数词法样本，独立检查模式错误、缺项、超量与非法值。端到端另测可选字段、多种类型、空文档、重复属性、错配闭合及重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
