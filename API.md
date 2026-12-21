# 结构约束接口草案

建议导入名为 `doc_xsd`。以下为讨论用伪签名，未承诺 K ABI。

```text
validate_tree(src, xsd, limit, in_schema, off) -> i64
validate_schema(xsd, limit, off) -> i64
is_valid(src, xsd, limit) -> bool
is_valid_simple_value(value, type_name) -> bool
schema_root_name(xsd, limit, out, off) -> i64
schema_element_count(xsd, limit, count_out, off) -> i64
xsd_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档内容与解析选项，首个夹具使用「为结构约束构造最小有效文档内容与解析选项，调用 validate_tree。对照组覆盖多层节点、空文档和转义字符」 |
| 成功 | 返回节点树或转换结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法闭合或重复键必须可定位 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
