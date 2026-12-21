# 紧凑协议接口草案

建议导入名为 `codec_thrift`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_struct(src: const u8[:], limit: i64, out: Field[>..]&, offset: i64&) -> i64
write_varint(v: u64, out: u8[>..]&) -> bool
write_zigzag(v: i64, out: u8[>..]&) -> bool
write_field_header(field_id: i64, last_id: i64&, kind: i64, out: u8[>..]&) -> bool
write_bool_field(field_id: i64, last_id: i64&, value: bool, out: u8[>..]&) -> bool
write_i32_field(field_id: i64, last_id: i64&, value: i64, out: u8[>..]&) -> bool
write_binary_field(field_id: i64, last_id: i64&, data: const u8[:], out: u8[>..]&) -> bool
write_struct_stop(out: u8[>..]&) -> bool
thrift_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为紧凑协议构造最小有效模式与二进制片段，调用 decode_struct。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
