# 基础表达式读取接口草案

建议导入名为 `config_hcl`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_blocks(doc, src, max_depth) -> i64
lookup_attr(doc, blk, key) -> const u8[:]
has_attr(doc, blk, key) -> bool
lookup_attr_or(doc, blk, key, fallback) -> const u8[:]
count_block_attrs(doc, blk) -> i64
hcl_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为基础表达式读取构造最小有效配置层与字段声明，调用 parse_blocks。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
